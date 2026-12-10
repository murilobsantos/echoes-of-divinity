extends SceneTree

const OracleScene := preload("res://godot/scenes/actors/blind_oracle.tscn")
const HarpyScene := preload("res://godot/scenes/actors/marble_harpy.tscn")
const BearerScene := preload("res://godot/scenes/actors/stele_bearer.tscn")
const HopliteScene := preload("res://godot/scenes/actors/hoplite.tscn")
const SentinelScene := preload("res://godot/scenes/actors/marble_sentinel.tscn")

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _run() -> void:
	var stage := Node2D.new()
	get_root().add_child(stage)
	var oracle = OracleScene.instantiate()
	var harpy = HarpyScene.instantiate()
	var bearer = BearerScene.instantiate()
	var hoplite = HopliteScene.instantiate()
	var sentinel = SentinelScene.instantiate()
	stage.add_child(oracle)
	stage.add_child(harpy)
	stage.add_child(bearer)
	stage.add_child(hoplite)
	stage.add_child(sentinel)
	await process_frame
	_test_common_contract(oracle, "Oráculo Cego")
	_test_common_contract(harpy, "Harpia de Mármore")
	_test_common_contract(bearer, "Portador de Estela")
	_expect(oracle.has_signal("attack_telegraphed"), "Oráculo não anuncia previsão")
	_expect(harpy.has_signal("dive_telegraphed"), "Harpia não anuncia mergulho")
	_expect(bearer.has_signal("slam_telegraphed"), "Portador não anuncia esmagamento")
	_expect(sentinel.has_signal("attack_executed") and sentinel.has_signal("attack_connected"), "Sentinela não separa execução de contato")
	var sentinel_executions: Array[String] = []
	var sentinel_contacts: Array[int] = []
	sentinel.attack_executed.connect(func(): sentinel_executions.append("fist"))
	sentinel.attack_connected.connect(func(_target: Node2D, damage: int): sentinel_contacts.append(damage))
	var sentinel_target := CharacterBody2D.new()
	stage.add_child(sentinel_target)
	sentinel.player = sentinel_target
	sentinel_target.global_position = sentinel.global_position + Vector2(-60.0, 0.0)
	sentinel.state = "idle"
	sentinel._physics_process(0.01)
	var committed_sentinel_facing: float = sentinel.facing
	sentinel_target.global_position = sentinel.global_position + Vector2(60.0, 0.0)
	sentinel.state_elapsed = 0.65
	sentinel.attack_announced = true
	sentinel.attack_struck = false
	sentinel._physics_process(0.02)
	_expect(
		sentinel_executions == ["fist"]
		and sentinel_contacts.is_empty()
		and sentinel.facing == committed_sentinel_facing
		and sentinel.attack_hitbox._direction == committed_sentinel_facing
		and sentinel.attack_hitbox.position.x < 0.0,
		"soco da Sentinela rastreia durante o tell ou ainda publica contato falso"
	)
	sentinel.attack_hitbox.connected.emit(sentinel_target, 4)
	_expect(sentinel_contacts == [4], "contato aceito da Sentinela não é publicado uma única vez")
	sentinel.attack_hitbox.cancel_strike()
	sentinel.state = "idle"

	var hoplite_target := CharacterBody2D.new()
	stage.add_child(hoplite_target)
	hoplite.player = hoplite_target
	hoplite_target.global_position = hoplite.global_position + Vector2(-60.0, 0.0)
	hoplite.state = "idle"
	hoplite._physics_process(0.01)
	var committed_hoplite_facing: float = hoplite.facing
	hoplite_target.global_position = hoplite.global_position + Vector2(60.0, 0.0)
	hoplite.state_elapsed = 0.37
	hoplite.attack_struck = false
	hoplite._physics_process(0.02)
	_expect(
		hoplite.facing == committed_hoplite_facing
		and hoplite.attack_hitbox._direction == committed_hoplite_facing
		and hoplite.attack_hitbox.position.x < 0.0,
		"lança do Hoplita rastreia o jogador durante a preparação"
	)
	hoplite.attack_hitbox.cancel_strike()
	hoplite.state = "idle"
	hoplite_target.queue_free()
	# A arte de marcha só é honesta se a IA realmente publica o estado, e a
	# gravidade precisa continuar mesmo antes de um alvo ser adquirido.
	var bearer_target := Node2D.new()
	stage.add_child(bearer_target)
	bearer_target.global_position = bearer.global_position + Vector2(220.0, 0.0)
	bearer.player = bearer_target
	bearer.state = "guard"
	bearer._physics_process(0.01)
	_expect(bearer.state == "walk", "Portador se move fisicamente sem publicar a animação walk")
	bearer_target.global_position = bearer.global_position + Vector2(500.0, 0.0)
	bearer._physics_process(0.01)
	_expect(bearer.state == "guard", "Portador distante conserva pose de marcha parado")
	bearer.player = null
	bearer.velocity = Vector2.ZERO
	var bearer_y_before_fall: float = bearer.position.y
	bearer._physics_process(0.05)
	_expect(bearer.velocity.y > 0.0 and bearer.position.y > bearer_y_before_fall, "Portador sem alvo ignora gravidade e pode permanecer no ar")
	for grounded_case in [
		[hoplite, "Hoplita", 700.0],
		[sentinel, "Sentinela", 1000.0],
	]:
		var grounded_enemy: CharacterBody2D = grounded_case[0]
		grounded_enemy.player = null
		grounded_enemy.state = "idle"
		# Isola o corpo e limpa o estado de piso herdado da sobreposição inicial
		# entre fixtures do laboratório antes de medir a queda sem alvo.
		grounded_enemy.global_position = Vector2(float(grounded_case[2]), -200.0)
		grounded_enemy.velocity = Vector2.ZERO
		grounded_enemy.move_and_slide()
		var position_before_fall: Vector2 = grounded_enemy.position
		grounded_enemy._physics_process(0.05)
		_expect(
			grounded_enemy.velocity.y > 0.0 and grounded_enemy.position.y > position_before_fall.y,
			"%s sem alvo ignora gravidade e pode permanecer no ar" % grounded_case[1]
		)
	var initial_health: int = bearer.health
	bearer.facing = -1.0
	bearer._update_facing_visuals()
	_expect(bearer.tell.position.x < 0.0, "Estela anuncia à direita enquanto golpeia à esquerda")
	_expect(bearer.tell.has_node("FractureSpine") and bearer.tell.has_node("ImpactRune"), "Estela voltou ao trapézio chapado de graybox")
	bearer.state = "slam"
	bearer.state_elapsed = bearer.SLAM_STARTUP * 0.8
	bearer._update_slam_telegraph()
	_expect(bearer.tell.scale.x > 0.9 and bearer.tell.modulate.a > 0.5, "fissura da Estela não cresce com a preparação física")
	bearer.state = "guard"
	bearer.take_hit(1.0, 6)
	_expect(bearer.health == initial_health - 2, "Estela não reduz golpe frontal")
	bearer.invulnerability_remaining = 0.0
	bearer.take_hit(-1.0, 6)
	_expect(bearer.health == initial_health - 8, "costas do Portador continuam protegidas")

	# Cruzar o Portador durante o tell é uma resposta espacial válida. A direção
	# comprometida não pode rastrear o jogador e inverter o golpe no último frame.
	bearer.invulnerability_remaining = 0.0
	bearer.player = bearer_target
	bearer_target.global_position = bearer.global_position + Vector2(-60.0, 0.0)
	bearer._change_state("guard")
	bearer._physics_process(0.01)
	var committed_slam_facing: float = bearer.facing
	_expect(bearer.state == "slam" and committed_slam_facing < 0.0, "Portador não comprometeu o esmagamento para o lado anunciado")
	bearer_target.global_position = bearer.global_position + Vector2(60.0, 0.0)
	bearer._physics_process(bearer.SLAM_STARTUP * 0.75)
	_expect(
		bearer.facing == committed_slam_facing and bearer.tell.position.x < 0.0,
		"Portador virou tell/corpo depois que o jogador atravessou a preparação"
	)
	bearer._physics_process(bearer.SLAM_STARTUP * 0.26)
	_expect(
		bearer.hitbox.monitoring
		and bearer.hitbox._direction == committed_slam_facing
		and bearer.hitbox.position.x < 0.0,
		"hitbox do esmagamento não respeitou a direção comprometida"
	)
	bearer.hitbox.cancel_strike()
	bearer._change_state("guard")

	# O Oráculo usa o olho pétreo autoral, não o losango de graybox.
	var prophecy_direction := Vector2(-160.0, -40.0).normalized()
	oracle.facing = -1.0
	var prophecy_target := Node2D.new()
	stage.add_child(prophecy_target)
	prophecy_target.global_position = oracle._prophecy_origin() + prophecy_direction * 160.0
	oracle.player = prophecy_target
	oracle._begin_foretell(prophecy_target.global_position)
	var committed_prophecy_direction: Vector2 = oracle.prophecy_direction
	var committed_oracle_facing: float = oracle.facing
	# Cruzar o corpo durante a previsão não pode virar o sprite, o lado de
	# nascimento ou o vetor anunciado no último instante.
	prophecy_target.global_position = oracle.global_position + Vector2(180.0, 0.0)
	oracle._physics_process(0.1)
	_expect(
		oracle.facing == committed_oracle_facing
		and oracle.prophecy_direction.is_equal_approx(committed_prophecy_direction),
		"Oráculo rastreia o jogador durante uma profecia já anunciada"
	)
	oracle._update_sigil(oracle.prophecy_direction)
	var sigil_local_axis: Vector2 = oracle.sigil.points[-1] - oracle.sigil.points[0]
	var announced_prophecy_direction := sigil_local_axis.rotated(oracle.sigil.rotation).normalized()
	_expect(
		announced_prophecy_direction.dot(committed_prophecy_direction) > 0.999,
		"sigilo do Oráculo aponta para longe da trajetória física"
	)
	var committed_prophecy_origin: Vector2 = oracle._prophecy_origin()
	oracle._release_prophecy()
	var prophecy := stage.get_node("Prophecy")
	var memory_eye := prophecy.get_node("MemoryEye") as Sprite2D
	_expect(memory_eye.texture.resource_path.ends_with("echo-memory-sigil-v1.png"), "profecia voltou ao losango provisório")
	_expect(
		prophecy.direction.is_equal_approx(announced_prophecy_direction)
		and prophecy.global_position.is_equal_approx(committed_prophecy_origin),
		"projétil do Oráculo não segue a direção anunciada pelo sigilo"
	)
	prophecy.queue_free()
	prophecy_target.queue_free()
	oracle._change_state("watch")
	oracle.player = stage
	var oracle_authored_position: Vector2 = oracle.sprite.position
	oracle._physics_process(0.1)
	_expect(oracle.sprite.position == oracle_authored_position, "Oráculo move arte sem mover corpo/sombra e volta a flutuar")

	# O mergulho anuncia exatamente a distância física e trava corpo/linha no
	# mesmo lado. Cruzar sob a Harpia durante o tell não pode fazer só o sprite
	# virar enquanto a trajetória continua antiga.
	var harpy_target := Node2D.new()
	stage.add_child(harpy_target)
	harpy.player = harpy_target
	harpy.origin = harpy.global_position
	harpy_target.global_position = harpy.global_position + Vector2(-120.0, 80.0)
	harpy._change_state("hover")
	harpy.state_elapsed = 1.0
	harpy._physics_process(0.01)
	var committed_dive_direction: Vector2 = harpy.dive_direction
	var committed_dive_facing: float = harpy.facing
	_expect(harpy.state == "tell" and committed_dive_facing < 0.0, "Harpia não comprometeu o mergulho para o lado anunciado")
	_expect(
		is_equal_approx(harpy.tell.points[1].length(), harpy.DIVE_TRAVEL_DISTANCE),
		"linha da Harpia não representa a distância física do mergulho"
	)
	harpy_target.global_position = harpy.global_position + Vector2(120.0, 80.0)
	harpy._physics_process(harpy.DIVE_STARTUP * 0.5)
	_expect(
		harpy.facing == committed_dive_facing
		and harpy.dive_direction.is_equal_approx(committed_dive_direction)
		and harpy.tell.points[1].normalized().is_equal_approx(committed_dive_direction),
		"Harpia virou corpo ou trajetória depois que o jogador cruzou o tell"
	)
	harpy._change_state("hover")
	harpy.tell.visible = false
	harpy_target.queue_free()

	# Dano comum confirma contato por flash, mas não pode trocar a silhueta de
	# um ataque que continua fisicamente ativo. Somente stagger o interrompe.
	for committed_case in [
		[oracle, "foretell", "Oráculo"],
		[harpy, "tell", "Harpia"],
		[bearer, "slam", "Portador"],
	]:
		var committed_enemy: Node = committed_case[0]
		var committed_state: String = committed_case[1]
		var committed_label: String = committed_case[2]
		var committed_animator: ActorFrameAnimator = committed_enemy.get_node("FrameAnimator")
		var committed_texture: Texture2D = committed_enemy.get_node("Sprite2D").texture
		committed_animator.register_clip(&"hurt", [committed_texture, committed_texture], 0.08, false)
		committed_enemy._change_state(committed_state)
		committed_enemy.invulnerability_remaining = 0.0
		committed_enemy.take_hit(1.0, 1)
		_expect(committed_animator.current_state == StringName(committed_state), "%s mascara ataque comprometido com pose de dano" % committed_label)

	# Stagger interrompe a trajetória antiga e força recuperação limpa.
	harpy.state = "tell"
	harpy.tell.visible = true
	harpy.hitbox.monitoring = true
	harpy.apply_order_pressure(harpy.posture_capacity, 1.0)
	harpy._physics_process(0.01)
	_expect(harpy.state == "stagger" and not harpy.tell.visible and not harpy.hitbox.monitoring, "Harpia preserva mergulho durante stagger")
	harpy._physics_process(0.7)
	_expect(harpy.state == "stagger_recover", "Harpia retoma ataque antigo ao sair do stagger")
	harpy.player = stage
	harpy._physics_process(harpy.STAGGER_RECOVERY + 0.01)
	_expect(harpy.state == "hover", "Harpia não conclui recuperação própria do stagger")

	# Mortes desarmam dano e colisão antes do dissolve.
	var harpy_floor := StaticBody2D.new()
	var harpy_floor_shape := CollisionShape2D.new()
	var harpy_floor_rectangle := RectangleShape2D.new()
	harpy_floor_rectangle.size = Vector2(260.0, 12.0)
	harpy_floor_shape.shape = harpy_floor_rectangle
	harpy_floor.add_child(harpy_floor_shape)
	harpy_floor.position = Vector2(500.0, 304.0)
	stage.add_child(harpy_floor)
	harpy.global_position = Vector2(500.0, 116.0)
	harpy.origin = harpy.global_position
	harpy.velocity = Vector2.ZERO
	harpy.invulnerability_remaining = 0.0
	harpy.take_hit(1.0, harpy.health)
	_expect(harpy.is_defeated and not harpy.hitbox.monitoring and harpy.collision_layer == 0, "Harpia derrotada continua ofensiva ou bloqueando o Vaso")
	var harpy_fall_elapsed := 0.0
	while is_instance_valid(harpy) and not harpy._dissolve_started and harpy_fall_elapsed < 1.1:
		await physics_frame
		harpy_fall_elapsed += 1.0 / 60.0
	_expect(
		is_instance_valid(harpy)
		and harpy._dissolve_started
		and harpy.global_position.y >= 294.0,
		"Harpia dissolve no ar antes de alcançar a superfície visível"
	)
	var harpy_landing_position: Vector2 = harpy.global_position
	await create_timer(0.18).timeout
	_expect(
		is_instance_valid(harpy)
		and harpy.global_position.is_equal_approx(harpy_landing_position),
		"Harpia atravessa o piso durante a dissipação"
	)
	bearer.invulnerability_remaining = 0.0
	var bearer_defeat_position: Vector2 = bearer.global_position
	bearer.take_hit(-1.0, bearer.health)
	await process_frame
	_expect(bearer.is_defeated and not bearer.hitbox.monitoring and bearer.get_node("CollisionShape2D").disabled, "Portador derrotado mantém corpo ofensivo")
	var bearer_animator := bearer.get_node("FrameAnimator") as ActorFrameAnimator
	await create_timer(bearer.DEFEAT_MOTION_TIME * 0.75).timeout
	_expect(
		is_instance_valid(bearer)
		and bearer.sprite.modulate.a > 0.98
		and bearer_animator.current_frame >= 3,
		"Portador dissolve antes de tornar legível o colapso corporal"
	)
	_expect(
		bearer.global_position.is_equal_approx(bearer_defeat_position),
		"Portador atravessa o piso depois de desarmar a colisão"
	)

	# A morte autoral do Oráculo precisa ser lida antes da dissipação. O teste
	# protege tanto a duração da atuação quanto a remoção final do corpo.
	oracle.invulnerability_remaining = 0.0
	oracle.take_hit(1.0, oracle.health)
	await process_frame
	var oracle_animator := oracle.get_node("FrameAnimator") as ActorFrameAnimator
	_expect(
		oracle.is_defeated
		and oracle.state == "defeated"
		and oracle.get_node("CollisionShape2D").disabled,
		"Oráculo derrotado não entra no colapso ou mantém colisão"
	)
	await create_timer(oracle.DEFEAT_MOTION_TIME * 0.75).timeout
	_expect(
		is_instance_valid(oracle)
		and oracle.sprite.modulate.a > 0.98
		and oracle_animator.current_frame >= 3,
		"Oráculo dissolve antes de tornar legível o colapso corporal"
	)
	await create_timer(oracle.DEFEAT_MOTION_TIME * 0.35 + oracle.DEFEAT_DISSOLVE_TIME + 0.05).timeout
	_expect(not is_instance_valid(oracle), "Oráculo não é removido após concluir morte e dissipação")
	_expect(not is_instance_valid(bearer), "Portador não é removido após concluir morte e dissipação")

	# Os inimigos-base obedecem ao mesmo contrato de interrupção: uma quebra
	# não reinicia a pose a cada frame nem deixa a janela ofensiva ativa.
	hoplite.state = "attack"
	hoplite.attack_hitbox.monitoring = true
	hoplite.apply_order_pressure(hoplite.posture_capacity, 1.0)
	hoplite._physics_process(0.01)
	var hoplite_stagger_elapsed: float = hoplite.state_elapsed
	hoplite._physics_process(0.08)
	_expect(hoplite.state == "hurt" and hoplite.state_elapsed > hoplite_stagger_elapsed and not hoplite.attack_hitbox.monitoring, "Hoplita corta ou reinicia a reação de stagger")
	hoplite.invulnerability_remaining = 0.0
	var grounded_floor := StaticBody2D.new()
	var grounded_floor_shape := CollisionShape2D.new()
	var grounded_floor_rectangle := RectangleShape2D.new()
	grounded_floor_rectangle.size = Vector2(520.0, 12.0)
	grounded_floor_shape.shape = grounded_floor_rectangle
	grounded_floor.add_child(grounded_floor_shape)
	grounded_floor.position = Vector2(800.0, 6.0)
	stage.add_child(grounded_floor)
	hoplite.global_position = Vector2(700.0, 0.0)
	hoplite.velocity = Vector2.ZERO
	hoplite.take_hit(1.0, hoplite.health)
	_expect(
		hoplite.is_defeated
		and not hoplite.attack_hitbox.monitoring
		and hoplite.collision_layer == 0,
		"Hoplita morto preserva hitbox ou bloqueio corporal"
	)
	await create_timer(hoplite.DEATH_MOTION_TIME + 0.04).timeout
	_expect(is_instance_valid(hoplite) and hoplite.death_cleanup_started, "Hoplita não conclui a atuação antes da dissipação")
	var hoplite_dissolve_position: Vector2 = hoplite.global_position
	await create_timer(hoplite.DEATH_DISSOLVE_TIME * 0.45).timeout
	_expect(
		is_instance_valid(hoplite)
		and hoplite.global_position.is_equal_approx(hoplite_dissolve_position),
		"Hoplita atravessa o piso após desarmar a colisão"
	)
	_expect(
		is_instance_valid(hoplite)
		and hoplite.contact_shadow.modulate.a < 0.9
		and hoplite.contact_shadow.modulate.a > 0.0,
		"sombra do Hoplita não acompanha a dissipação corporal"
	)
	await create_timer(hoplite.DEATH_DISSOLVE_TIME * 0.65).timeout
	_expect(not is_instance_valid(hoplite), "Hoplita não é removido após a morte completa")

	sentinel.state = "attack"
	sentinel.attack_hitbox.monitoring = true
	sentinel.apply_order_pressure(sentinel.posture_capacity, -1.0)
	sentinel._physics_process(0.01)
	var sentinel_stagger_elapsed: float = sentinel.state_elapsed
	sentinel._physics_process(0.08)
	_expect(sentinel.state == "stagger" and sentinel.state_elapsed > sentinel_stagger_elapsed and not sentinel.attack_hitbox.monitoring, "Sentinela corta ou reinicia a reação de stagger")
	sentinel.global_position = Vector2(900.0, 0.0)
	sentinel.velocity = Vector2.ZERO
	sentinel.invulnerability_remaining = 0.0
	sentinel.take_hit(-1.0, sentinel.health)
	_expect(
		sentinel.is_defeated
		and not sentinel.attack_hitbox.monitoring
		and sentinel.collision_layer == 0
		and not sentinel.get_node("CollisionShape2D").disabled,
		"Sentinela derrotada perde apoio no cenário ou mantém bloqueio corporal"
	)
	# Morte por quadros (animacoes/pixellab): o desmoronamento vive na folha
	# e o entulho fica na arena — sem dissolve, sem remoção. O teste protege
	# a atuação legível e a permanência do último quadro.
	var sentinel_animator := sentinel.get_node("FrameAnimator") as ActorFrameAnimator
	_expect(
		sentinel_animator.current_state == &"death",
		"Sentinela derrotada não entra no desmoronamento por quadros"
	)
	await create_timer(sentinel.DEATH_TIME * 0.75).timeout
	_expect(
		is_instance_valid(sentinel)
		and absf(sentinel.global_position.y) < 1.0
		and sentinel_animator.current_frame >= 5,
		"Sentinela atravessa o piso ou não chega ao colapso corporal"
	)
	await create_timer(sentinel.DEATH_TIME * 0.35).timeout
	_expect(
		is_instance_valid(sentinel)
		and sentinel_animator.current_frame == 8
		and sentinel.sprite.modulate.a > 0.98,
		"entulho da Sentinela some antes de ser lido"
	)
	stage.queue_free()
	await process_frame
	if failures.is_empty():
		print("PASS enemy_archetypes_test: telegraphs, compromisso, aterramento, defesa e morte autoral")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL enemy_archetypes_test: %s" % failure)
	quit(1)

func _test_common_contract(enemy: Node, label: String) -> void:
	_expect(enemy.is_in_group("enemies"), "%s fora do grupo de combate" % label)
	_expect(enemy.health > 1, "%s sem orçamento de vida" % label)
	_expect(enemy.has_method("take_hit"), "%s não recebe dano físico" % label)
	var texture: Texture2D = enemy.get_node("Sprite2D").texture
	_expect(texture != null and texture.get_size() == Vector2(128, 128), "%s rompe contrato 128x128" % label)
	var image := texture.get_image()
	_expect(image.detect_alpha() != Image.ALPHA_NONE and image.get_pixel(0, 0).a < 0.01, "%s mantém fundo opaco" % label)
