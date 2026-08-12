extends SceneTree

## Teste nativo mínimo dos contratos que não podem regredir durante a
## reconstrução. Retorna código diferente de zero para uso local/CI.

class DummyTarget extends CharacterBody2D:
	var hits := 0
	var last_damage := 0
	var accepts_hits := true

	func take_hit(_direction: float, damage: int) -> bool:
		if not accepts_hits:
			return false
		hits += 1
		last_damage = damage
		return true

class DefensiveTarget extends CharacterBody2D:
	var last_request: CombatHitRequest

	func resolve_combat_hit(request: CombatHitRequest) -> CombatHitResult:
		last_request = request
		return CombatHitResult.parried()

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _run() -> void:
	_test_attack_timeline()
	_test_combat_actor()
	_test_echo_status_contract()
	await _test_physical_hitbox()
	if failures.is_empty():
		print("PASS combat_contract_test: timeline, actor e hitbox física")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL combat_contract_test: %s" % failure)
	quit(1)

func _test_attack_timeline() -> void:
	var timeline := AttackTimeline.new(0.10, 0.20, 0.30)
	_expect(timeline.current_phase() == &"startup", "timeline não identifica startup")
	var before_active := timeline.advance(0.05)
	_expect(not before_active.active_started, "timeline ativou durante startup")
	_expect(is_equal_approx(timeline.phase_progress(), 0.5), "progresso de startup não é normalizado")
	var active_start := timeline.advance(0.06)
	_expect(active_start.active_started, "timeline não emitiu início da janela ativa")
	_expect(timeline.current_phase() == &"active", "timeline não identifica janela ativa")
	var active_end := timeline.advance(0.20)
	_expect(active_end.active_ended, "timeline não encerrou a janela ativa")
	_expect(timeline.current_phase() == &"recovery", "timeline não identifica recovery")
	var finished := timeline.advance(0.30)
	_expect(finished.finished, "timeline não encerrou após recovery")
	_expect(timeline.current_phase() == &"complete" and is_equal_approx(timeline.phase_progress(), 1.0), "timeline não consolida fase completa")
	var after_finished := timeline.advance(1.0)
	_expect(
		not after_finished.active_started and not after_finished.active_ended and not after_finished.finished,
		"timeline republicou eventos depois de concluída"
	)

	var immediate := AttackTimeline.new(0.0, 0.10, 0.0)
	var immediate_start := immediate.advance(0.01)
	_expect(
		immediate_start.active_started and immediate.current_phase() == &"active",
		"timeline com startup zero perdeu o evento ativo inicial"
	)
	var immediate_end := immediate.advance(0.10)
	_expect(
		immediate_end.active_ended and immediate_end.finished and immediate.completed,
		"timeline imediata não encerrou active/complete uma única vez"
	)

func _test_combat_actor() -> void:
	var actor := CombatActor.new()
	actor.maximum_health = 5
	actor.initialize_combat()
	_expect(actor.health == 5, "CombatActor não inicializou vida máxima")
	_expect(actor.receive_damage(2, 1.0, 20.0, 0.20), "primeiro dano foi rejeitado")
	_expect(actor.health == 3, "dano não reduziu vida corretamente")
	_expect(not actor.receive_damage(1, 1.0), "invulnerabilidade não bloqueou dano")
	actor.advance_combat(0.21)
	_expect(actor.receive_damage(3, -1.0), "dano letal foi rejeitado")
	_expect(actor.is_defeated and actor.health == 0, "morte não consolidou o estado")
	actor.free()

func _test_echo_status_contract() -> void:
	var actor := CombatActor.new()
	actor.maximum_health = 8
	actor.posture_capacity = 4.0
	actor.initialize_combat()
	_expect(not actor.apply_order_pressure(2.0, 1.0), "Ordem rompeu guarda cedo demais")
	_expect(actor.apply_order_pressure(2.0, 1.0), "Ordem não rompeu a postura acumulada")
	_expect(actor.is_echo_staggered(), "quebra de Ordem não abriu janela de punição")
	actor.advance_combat(0.70)
	_expect(not actor.is_echo_staggered(), "stagger de Ordem não encerrou")
	_expect(actor.apply_memory_mark(2, -1.0, 0.20), "Memória não marcou alvo válido")
	actor.advance_combat(0.21)
	_expect(actor.health == 6, "Memória não repetiu o impacto após o atraso")
	actor.free()

	var guarded_actor := CombatActor.new()
	guarded_actor.maximum_health = 8
	guarded_actor.initialize_combat()
	var repeated_events: Array[int] = []
	guarded_actor.memory_repeated.connect(func(amount: int): repeated_events.append(amount))
	_expect(guarded_actor.receive_damage(1, 1.0, 0.0, 0.5), "preparação de i-frame para Memória falhou")
	_expect(guarded_actor.apply_memory_mark(2, -1.0, 0.20), "Memória não marcou alvo temporariamente protegido")
	guarded_actor.advance_combat(0.21)
	_expect(
		guarded_actor.health == 7
		and guarded_actor.memory_repeat_damage == 2
		and repeated_events.is_empty(),
		"Memória consumiu dano ou publicou repetição falsa durante i-frame"
	)
	guarded_actor.advance_combat(0.30)
	_expect(
		guarded_actor.health == 5
		and guarded_actor.memory_repeat_damage == 0
		and repeated_events == [2],
		"Memória não entregou uma única repetição após o i-frame"
	)
	guarded_actor.free()

	var unavailable_actor := CombatActor.new()
	unavailable_actor.maximum_health = 8
	unavailable_actor.initialize_combat()
	var unavailable_events: Array[int] = []
	unavailable_actor.memory_repeated.connect(func(amount: int): unavailable_events.append(amount))
	_expect(unavailable_actor.receive_damage(1, 1.0, 0.0, 5.0), "preparação de proteção longa para Memória falhou")
	_expect(unavailable_actor.apply_memory_mark(2, -1.0, 0.12), "Memória não marcou alvo protegido por longo período")
	unavailable_actor.advance_combat(0.13)
	unavailable_actor.advance_combat(unavailable_actor.MEMORY_DELIVERY_GRACE + 0.01)
	_expect(
		unavailable_actor.health == 7
		and unavailable_actor.memory_repeat_damage == 0
		and unavailable_events.is_empty(),
		"Memória mantém estado infinito ou publica dano quando a entrega expira"
	)
	unavailable_actor.free()

func _test_physical_hitbox() -> void:
	var stage := Node2D.new()
	get_root().add_child(stage)

	var source := Node2D.new()
	stage.add_child(source)

	var hitbox := CombatHitbox.new()
	hitbox.target_group = "enemies"
	hitbox.collision_layer = 0
	hitbox.collision_mask = 1
	var hit_shape := CollisionShape2D.new()
	var hit_rectangle := RectangleShape2D.new()
	hit_rectangle.size = Vector2(48.0, 48.0)
	hit_shape.shape = hit_rectangle
	hitbox.add_child(hit_shape)
	stage.add_child(hitbox)
	var connected_events: Array[int] = []
	var resolved_events: Array[StringName] = []
	hitbox.connected.connect(func(_target: Node2D, damage: int): connected_events.append(damage))
	hitbox.resolved.connect(func(_target: Node2D, result: CombatHitResult): resolved_events.append(result.outcome))

	var target := DummyTarget.new()
	target.add_to_group("enemies")
	target.collision_layer = 1
	target.collision_mask = 0
	var target_shape := CollisionShape2D.new()
	var target_rectangle := RectangleShape2D.new()
	target_rectangle.size = Vector2(24.0, 40.0)
	target_shape.shape = target_rectangle
	target.add_child(target_shape)
	stage.add_child(target)

	await physics_frame
	hitbox.begin_strike(source, 3, 1.0, 0.20, Vector2.ZERO)
	await physics_frame
	await physics_frame
	await physics_frame
	_expect(target.hits == 1, "uma janela física acertou o mesmo alvo mais de uma vez ou nenhuma")
	_expect(target.last_damage == 3, "hitbox não entregou o dano configurado")
	_expect(connected_events.size() == 1, "contato aceito não publicou feedback")
	_expect(resolved_events == [&"hit"], "contato com dano não publicou resolução tipada")

	target.accepts_hits = false
	hitbox.begin_strike(source, 3, 1.0, 0.08, Vector2.ZERO)
	await physics_frame
	await physics_frame
	_expect(target.hits == 1 and connected_events.size() == 1, "dano recusado ainda publica impacto falso")
	_expect(resolved_events.back() == &"ignored", "i-frame não resolve como contato ignorado")

	target.queue_free()
	await physics_frame
	var defender := DefensiveTarget.new()
	defender.add_to_group("enemies")
	defender.collision_layer = 1
	defender.collision_mask = 0
	var defender_shape := CollisionShape2D.new()
	var defender_rectangle := RectangleShape2D.new()
	defender_rectangle.size = Vector2(24.0, 40.0)
	defender_shape.shape = defender_rectangle
	defender.add_child(defender_shape)
	stage.add_child(defender)
	await physics_frame
	hitbox.begin_strike(source, 7, -1.0, 0.08, Vector2.ZERO, &"future_parry_probe", PackedStringArray(["melee", "heavy"]))
	await physics_frame
	await physics_frame
	_expect(resolved_events.back() == &"parried", "defesa futura não distingue parry de dano recusado")
	_expect(connected_events.size() == 1, "parry sem dano publicou hit-stop de acerto")
	_expect(defender.last_request != null and defender.last_request.attack_id == &"future_parry_probe", "identidade do ataque não chegou à defesa")
	_expect(defender.last_request.has_tag("heavy") and defender.last_request.direction == -1.0, "tags/direção do ataque foram perdidas")

	# Interrupções de stagger, morte e troca de sala precisam cancelar também o
	# relógio interno; desligar apenas a Area2D deixava consultas físicas órfãs.
	hitbox.begin_strike(source, 7, 1.0, 1.0, Vector2.ZERO, &"cancel_probe")
	hitbox.cancel_strike()
	await physics_frame
	_expect(not hitbox.monitoring and hitbox._remaining == 0.0, "cancelamento mantém uma janela física órfã")

	stage.queue_free()
	await process_frame
