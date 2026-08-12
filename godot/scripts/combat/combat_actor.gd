class_name CombatActor
extends CharacterBody2D

## Contrato mínimo de combate para entidades físicas.
##
## Estados visuais e decisões de IA continuam no ator concreto. Vida, dano,
## invulnerabilidade e knockback vivem aqui para que cada inimigo não invente
## regras ligeiramente diferentes de derrota.

signal health_changed(current: int, maximum: int)
signal damage_received(amount: int, direction: float)
signal died
signal guard_broken
signal memory_marked
signal memory_repeated(amount: int)

const CombatHitResultScript := preload("res://godot/scripts/combat/combat_hit_result.gd")
const MEMORY_DELIVERY_GRACE := 1.2
const MEMORY_RETRY_INTERVAL := 0.05

@export var maximum_health := 1
@export var posture_capacity := 4.0

var health := 1
var is_defeated := false
var invulnerability_remaining := 0.0
var posture := 0.0
var echo_stagger_remaining := 0.0
var memory_mark_remaining := 0.0
var memory_repeat_damage := 0
var memory_source_direction := 0.0
var memory_delivery_grace_remaining := 0.0
var memory_retry_remaining := 0.0

func initialize_combat(initial_health: int = -1) -> void:
	health = initial_health if initial_health >= 0 else maximum_health
	health = clampi(health, 0, maximum_health)
	is_defeated = health == 0
	health_changed.emit(health, maximum_health)

func advance_combat(delta: float) -> void:
	invulnerability_remaining = maxf(0.0, invulnerability_remaining - delta)
	echo_stagger_remaining = maxf(0.0, echo_stagger_remaining - delta)
	if echo_stagger_remaining <= 0.0:
		posture = maxf(0.0, posture - 0.75 * delta)
	if memory_repeat_damage <= 0:
		return
	if memory_mark_remaining > 0.0:
		memory_mark_remaining = maxf(0.0, memory_mark_remaining - delta)
		if memory_mark_remaining > 0.0:
			return
	if is_defeated:
		_clear_memory_repeat()
		return
	# A marca pode vencer durante i-frame, stagger invulnerável ou transição de
	# fase. Esses estados recusam dano legitimamente, mas não podem consumir a
	# habilidade nem publicar feedback falso. A entrega tenta novamente por uma
	# janela limitada; alvos permanentemente inválidos não conservam estado para
	# sempre nem recebem chamadas a cada frame.
	memory_delivery_grace_remaining = maxf(0.0, memory_delivery_grace_remaining - delta)
	memory_retry_remaining = maxf(0.0, memory_retry_remaining - delta)
	if memory_retry_remaining > 0.0:
		return
	var repeated_damage := memory_repeat_damage
	if take_hit(memory_source_direction, repeated_damage):
		_clear_memory_repeat()
		memory_repeated.emit(repeated_damage)
		return
	if memory_delivery_grace_remaining <= 0.0:
		_clear_memory_repeat()
		return
	memory_retry_remaining = MEMORY_RETRY_INTERVAL

func receive_damage(amount: int, source_direction: float, knockback: float = 0.0, invulnerability: float = 0.0) -> bool:
	if amount <= 0 or is_defeated or invulnerability_remaining > 0.0:
		return false
	health = max(0, health - amount)
	velocity.x = source_direction * knockback
	invulnerability_remaining = maxf(0.0, invulnerability)
	damage_received.emit(amount, source_direction)
	health_changed.emit(health, maximum_health)
	if health == 0:
		is_defeated = true
		died.emit()
	return true

func take_hit(source_direction: float, damage: int) -> bool:
	return receive_damage(damage, source_direction)

func resolve_combat_hit(request: CombatHitRequest) -> CombatHitResult:
	return CombatHitResultScript.hit(request.damage) if take_hit(request.direction, request.damage) else CombatHitResultScript.ignored()

func apply_order_pressure(amount: float, source_direction: float) -> bool:
	if is_defeated or amount <= 0.0:
		return false
	posture += amount
	_spawn_echo_status(Color(0.96, 0.69, 0.24), false)
	if posture < posture_capacity:
		return false
	posture = 0.0
	echo_stagger_remaining = 0.68
	velocity.x = source_direction * 145.0
	guard_broken.emit()
	return true

func apply_memory_mark(repeat_damage: int, source_direction: float, delay: float = 0.72) -> bool:
	if is_defeated or repeat_damage <= 0:
		return false
	memory_repeat_damage = maxi(memory_repeat_damage, repeat_damage)
	memory_source_direction = source_direction
	memory_mark_remaining = maxf(0.12, delay)
	memory_delivery_grace_remaining = MEMORY_DELIVERY_GRACE
	memory_retry_remaining = 0.0
	_spawn_echo_status(Color(0.66, 0.49, 0.94), true)
	memory_marked.emit()
	return true

func _clear_memory_repeat() -> void:
	memory_mark_remaining = 0.0
	memory_repeat_damage = 0
	memory_delivery_grace_remaining = 0.0
	memory_retry_remaining = 0.0

func is_echo_staggered() -> bool:
	return echo_stagger_remaining > 0.0

func begin_defeat_dissolve(
	primary: CanvasItem,
	final_color: Color,
	duration: float,
	delay: float = 0.0,
	secondary_visuals: Array = []
) -> Tween:
	## Centraliza o encerramento visual para que corpo, sombra e remoção usem o
	## mesmo relógio. A física concreta deve estar estável antes desta chamada.
	var dissolve := create_tween()
	if delay > 0.0:
		dissolve.tween_interval(delay)
	dissolve.tween_property(primary, "modulate", final_color, duration)
	for visual in secondary_visuals:
		if is_instance_valid(visual) and visual is CanvasItem:
			dissolve.parallel().tween_property(visual, "modulate:a", 0.0, duration)
	dissolve.tween_callback(queue_free)
	return dissolve

func _spawn_echo_status(color: Color, is_memory: bool) -> void:
	if not is_inside_tree() or DisplayServer.get_name() == "headless":
		return
	var mark := Node2D.new()
	mark.position = Vector2(0.0, -62.0)
	mark.z_index = 8
	add_child(mark)
	var ring := Line2D.new()
	ring.width = 2.0
	ring.default_color = color
	ring.closed = true
	var points := PackedVector2Array()
	var point_count := 4 if is_memory else 6
	for index in range(point_count + 1):
		var angle := TAU * float(index) / float(point_count)
		points.append(Vector2.from_angle(angle) * (9.0 if is_memory else 11.0))
	ring.points = points
	mark.add_child(ring)
	var tween := mark.create_tween().set_parallel(true)
	tween.tween_property(mark, "position:y", mark.position.y - 7.0, 0.42)
	tween.tween_property(mark, "modulate:a", 0.0, 0.42).set_delay(0.18)
	tween.chain().tween_callback(mark.queue_free)
