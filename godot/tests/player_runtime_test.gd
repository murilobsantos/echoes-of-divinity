extends SceneTree

const PLAYER_SCENE := preload("res://godot/scenes/player.tscn")

class ManifestationTarget extends StaticBody2D:
	var hits := 0
	var memory_marks := 0
	var last_damage := 0

	func take_hit(_source_direction: float, damage: int) -> bool:
		hits += 1
		last_damage = damage
		return true

	func apply_memory_mark(_damage: int, _direction: float, _delay: float) -> bool:
		memory_marks += 1
		return true

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _run() -> void:
	var stage := Node2D.new()
	get_root().add_child(stage)
	var player = PLAYER_SCENE.instantiate()
	stage.add_child(player)
	await process_frame

	_test_animation_contract(player)
	_test_presentation_events(player)
	_test_echo_contract(player)
	_test_damage_contract(player)
	_test_dash_contract(player)
	_test_jump_buffer_contract(player)
	_test_attack_variants(player)
	_test_attack_input_contract(player)
	_test_attack_motion_profiles(player)
	_test_death_animation(player)
	_test_stage_two_contract(player)
	await _test_divine_manifestation_contract(player)
	_test_relic_contract(player)
	await _test_mobility_prototype_contract()
	await _test_hit_stop_contract()

	stage.queue_free()
	await process_frame
	if failures.is_empty():
		print("PASS player_runtime_test: estados, Ecos, dano e recursos")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL player_runtime_test: %s" % failure)
	quit(1)

func _test_animation_contract(player) -> void:
	var player_source := FileAccess.get_file_as_string("res://godot/scripts/player.gd")
	for forbidden_identity in [
		"ritual_v4", "ritual_v5", "res://assets/sprites/ritual/",
		"ritual-cleave", "hermes-dash", "echo_order_cast",
		"echo_memory_cast", "stage_1/air_attack",
	]:
		_expect(
			not player_source.contains(forbidden_identity),
			"player ainda referencia identidade legada: %s" % forbidden_identity
		)
	for animation_name in [
		"idle", "walk", "jump_start", "rise", "fall", "land",
		"dash", "attack_1", "attack_2", "finisher", "hurt", "death",
		"idle_advanced", "stage_2_rite", "echo_passage", "charged_attack",
		"titan_jump", "marble_wings",
	]:
		var sequence: Array = player._frames(animation_name)
		_expect(not sequence.is_empty(), "rework sem sequência %s" % animation_name)
		_expect(
			sequence.all(func(texture): return texture != null and texture.get_size() == Vector2(128.0, 128.0)),
			"sequência %s fora do contrato 128x128" % animation_name
		)
		_expect(
			sequence.all(func(texture): return texture.resource_path.begins_with("res://assets/sprites/vessel_rework/")),
			"sequência %s contém frame fora da família do Vaso" % animation_name
		)
		var requires_edge_margin: bool = animation_name in [
			"idle", "walk", "jump_start", "rise", "fall", "land",
			"dash", "attack_1", "attack_2", "finisher", "hurt", "death",
		]
		for texture in sequence:
			var opaque_bounds: Rect2i = texture.get_image().get_used_rect()
			_expect(
				opaque_bounds.has_area()
				and opaque_bounds.position.y > 0
				and (not requires_edge_margin or opaque_bounds.end.y < 128),
				"sequência %s possui frame cortado na borda vertical: %s"
				% [animation_name, opaque_bounds]
			)
	for stable_sequence_name in ["idle", "walk", "attack_1", "attack_2"]:
		var stable_sequence: Array = player._frames(stable_sequence_name)
		var opaque_heights: Array[int] = []
		for texture in stable_sequence:
			var stable_bounds: Rect2i = texture.get_image().get_used_rect()
			opaque_heights.append(stable_bounds.size.y)
			_expect(
				stable_bounds.position.y >= 24,
				"sequência %s ainda contém vazamento de outra célula: %s"
				% [stable_sequence_name, stable_bounds]
			)
		_expect(
			opaque_heights.max() - opaque_heights.min() <= 12,
			"sequência %s muda de escala entre quadros: %s"
			% [stable_sequence_name, opaque_heights]
		)
	var states := [
		player.PlayerState.JUMP_START,
		player.PlayerState.RISE,
		player.PlayerState.FALL,
		player.PlayerState.LAND,
	]
	var textures: Array[Texture2D] = []
	for next_state in states:
		player._set_state(next_state)
		player.update_sprite(1.0)
		textures.append(player.sprite.texture)
	_expect(textures.all(func(texture): return texture != null), "estado aéreo sem textura")
	_expect(textures[0] != player._frames("idle")[0], "pulo voltou ao primeiro idle")
	_expect(textures[1] != textures[2], "subida e queda não têm leitura distinta")
	_expect(not player._frames("jump_start").has(player._frames("walk")[3]), "pulo ainda reaproveita caminhada")
	_expect(not player._frames("fall").has(player._frames("walk")[-1]), "queda ainda reaproveita caminhada")
	_expect(player.STATE_LABELS.size() == player.PlayerState.size(), "estado sem rótulo de inspeção")
	_expect(
		player.VISUAL_SCALE > 0.65 and player.VISUAL_SCALE <= 0.75,
		"escala visual do Vaso rompe a hierarquia personagem/cenário"
	)
	player._set_state(player.PlayerState.IDLE)
	player.action_elapsed = 4.95
	player.update_sprite(1.0)
	_expect(
		player._frames("idle_advanced").has(player.sprite.texture),
		"idle ritual não entra após repouso prolongado"
	)

func _test_presentation_events(player) -> void:
	var animations: Array[StringName] = []
	var frames: Array[String] = []
	var phases: Array[String] = []
	player.animation_changed.connect(func(animation: StringName): animations.append(animation))
	player.animation_frame_entered.connect(func(animation: StringName, frame: int): frames.append("%s:%d" % [animation, frame]))
	player.animation_phase_changed.connect(func(animation: StringName, phase: StringName): phases.append("%s:%s" % [animation, phase]))
	player._stage_rite_elapsed = -1.0
	player._set_state(player.PlayerState.WALK)
	player.action_elapsed = 0.0
	player.update_sprite(0.0)
	_expect(animations.has(&"walk") and frames.has("walk:0"), "apresentador não publica entrada da animação de caminhada")
	var frame_event_count := frames.size()
	player.update_sprite(0.0)
	_expect(frames.size() == frame_event_count, "mesmo frame publica evento repetido a cada tick")
	player.attack_variant = "basic"
	player.combo_index = 0
	player._set_state(player.PlayerState.ATTACK)
	player._begin_attack_timeline()
	player.update_sprite(0.0)
	player.attack_timeline.advance(player.ATTACK_HIT_TIMES[0] + 0.01)
	player.action_elapsed = player.attack_timeline.elapsed
	player.update_sprite(0.0)
	_expect(phases.has("attack_1:startup") and phases.has("attack_1:active"), "timeline física não publica mudança startup/active")
	var weapon_socket: Marker2D = player.get_vfx_socket(&"WeaponArc")
	var foot_socket: Marker2D = player.get_vfx_socket(&"Feet")
	_expect(weapon_socket != null and foot_socket != null, "Vaso não expõe sockets semânticos para VFX")
	player.facing = -1.0
	player.update_sprite(0.0)
	_expect(player.to_local(weapon_socket.global_position).x < 0.0, "socket da arma não acompanha facing à esquerda")

func _test_echo_contract(player) -> void:
	var committed_abilities: Array[Dictionary] = []
	player.ability_committed.connect(func(ability_name: String, cost: float):
		committed_abilities.append({"ability": ability_name, "cost": cost})
	)
	for echo_name in ["Ordem", "Memória", "Liberdade"]:
		player.set_echo(echo_name)
		_expect(player.active_echo == echo_name, "Eco %s não foi equipado" % echo_name)
		_expect(player.echo_visuals.get_child_count() > 0, "Eco %s não gerou marca visual" % echo_name)
		var authored_crest_found := false
		for visual in player.echo_visuals.get_children():
			if visual is Sprite2D and visual.texture == player.ECHO_SIGIL_TEXTURES[echo_name]:
				authored_crest_found = true
				break
		_expect(authored_crest_found, "Eco %s voltou a usar marca geométrica sem brasão autoral" % echo_name)
		player.energy = 20.0
		var previous_commits := committed_abilities.size()
		player.use_echo_ability()
		_expect(player.energy == 15.0, "Eco %s não consumiu recurso" % echo_name)
		_expect(
			committed_abilities.size() == previous_commits + 1
				and committed_abilities[-1].ability == echo_name
				and is_equal_approx(float(committed_abilities[-1].cost), 5.0),
			"Eco %s não publica uso comprometido para observadores" % echo_name
		)
		if echo_name != "Liberdade":
			_expect(player.state == player.PlayerState.ECHO_CAST, "Eco %s não entrou em conjuração dedicada" % echo_name)
			_expect(not player._echo_cast_hit_emitted, "Eco %s causa dano antes do telegraph" % echo_name)
			player.update_sprite(1.0)
			var cast_animation := "idle_advanced" if echo_name == "Memória" else "stage_2_rite"
			_expect(
				player._frames(cast_animation).has(player.sprite.texture),
				"Eco %s ainda usa pose externa à animação dedicada" % echo_name
			)
			player._update_echo_cast_state(player.ECHO_CAST_HIT_TIME + 0.01)
			_expect(player._echo_cast_hit_emitted, "Eco %s não sincronizou impacto com a pose" % echo_name)

func _test_damage_contract(player) -> void:
	var detailed_damage: Array[Dictionary] = []
	player.combat_damage_received.connect(func(amount: int, attack_id: StringName, tags: PackedStringArray, source_kind: String):
		detailed_damage.append({"amount": amount, "attack": String(attack_id), "tags": Array(tags), "source": source_kind})
	)
	player.health = player.max_health
	player.invulnerability = 0.0
	player.take_damage(3, 1.0)
	_expect(player.health == player.max_health - 3, "dano não reduziu Essência")
	_expect(is_equal_approx(player.hurt_audio.pitch_scale, 0.94), "dano aplicado não alcança o foley local do Vaso")
	var health_after_hit: int = player.health
	player.take_damage(3, 1.0)
	_expect(player.health == health_after_hit, "invulnerabilidade não bloqueou dano repetido")
	_expect(detailed_damage.size() == 1 and detailed_damage[0].attack == "environment", "dano bloqueado publicou causalidade falsa")
	player.invulnerability = 0.0
	player.take_damage(2, -1.0, &"contract_cleave", PackedStringArray(["enemy", "melee"]), "contract_actor")
	_expect(
		detailed_damage.size() == 2
			and detailed_damage[-1].amount == 2
			and detailed_damage[-1].attack == "contract_cleave"
			and detailed_damage[-1].source == "contract_actor",
		"dano aceito não publica golpe, tags e fonte estáveis"
	)

func _test_dash_contract(player) -> void:
	player.energy = 20.0
	player.start_dash()
	_expect(player.state == player.PlayerState.DASH, "dash não entrou no estado dedicado")
	_expect(player.energy == 16.0, "dash não consumiu Vigor")
	_expect(player.dash_remaining > 0.0, "dash não abriu janela temporal")
	_expect(player.invulnerability >= player.DASH_TIME, "dash não abriu esquiva")
	_expect(not player._echo_passage_active, "dash comum usa Passagem entre Ecos")
	player.set_echo("Liberdade")
	player.energy = 20.0
	player.use_echo_ability()
	player.update_sprite(1.0)
	_expect(player._echo_passage_active, "Liberdade não ativou Passagem entre Ecos")
	_expect(
		player._frames("echo_passage").has(player.sprite.texture),
		"Passagem entre Ecos não usa a nova sequência"
	)

func _test_jump_buffer_contract(player) -> void:
	player.dash_remaining = 0.0
	player._set_state(player.PlayerState.IDLE)
	player.coyote_remaining = player.COYOTE_TIME
	player.jump_buffer_remaining = player.JUMP_BUFFER_TIME
	_expect(player.try_consume_jump_buffer(), "salto no chão não consumiu o buffer")
	_expect(player.state == player.PlayerState.JUMP_START, "buffer válido não entrou em antecipação de salto")
	_expect(player.velocity.y == -player.JUMP_FORCE, "buffer válido não aplicou impulso de salto")

	player._set_state(player.PlayerState.HURT)
	player.coyote_remaining = player.COYOTE_TIME
	player.jump_buffer_remaining = player.JUMP_BUFFER_TIME
	_expect(not player.try_consume_jump_buffer(), "salto cancelou hitstun")
	_expect(player.state == player.PlayerState.HURT, "buffer de salto removeu reação de dano")

	player._set_state(player.PlayerState.IDLE)
	player.start_attack(false)
	player.coyote_remaining = player.COYOTE_TIME
	player.jump_buffer_remaining = player.JUMP_BUFFER_TIME
	_expect(not player.try_consume_jump_buffer(), "salto cancelou startup do ataque")
	player.attack_timeline.advance(player.ATTACK_HIT_TIMES[0] + player.ATTACK_ACTIVE_TIMES[0] + 0.01)
	player.attack_hitbox.scale = Vector2(1.28, 1.12)
	player.attack_hitbox.monitoring = true
	_expect(player.try_consume_jump_buffer(), "recuperação ofensiva não aceitou salto defensivo")
	_expect(player.state == player.PlayerState.JUMP_START, "salto de cancelamento não entrou no estado correto")
	_expect(player.attack_timeline == null, "salto carregou timeline ofensiva para o ar")
	_expect(not player.attack_hitbox.monitoring, "salto deixou hitbox ofensiva ativa")
	_expect(player.attack_hitbox.scale == Vector2.ONE, "salto deixou escala ofensiva residual")
	_expect(player.attack_variant == "basic" and player.combo_index == 0, "salto deixou variante/combo residual")

	player._set_state(player.PlayerState.DASH)
	player.coyote_remaining = player.COYOTE_TIME
	player.jump_buffer_remaining = player.JUMP_BUFFER_TIME
	_expect(not player.try_consume_jump_buffer(), "salto atravessou a janela comprometida do dash")
	player.dash_remaining = 0.0
	player.jump_buffer_remaining = 0.0
	player._set_state(player.PlayerState.IDLE)

func _test_attack_variants(player) -> void:
	var active_events: Array[Dictionary] = []
	player.attack_active.connect(func(_origin: Vector2, _facing: float, damage: int):
		active_events.append({"variant": player.attack_variant, "damage": damage})
	)
	player._set_state(player.PlayerState.IDLE)
	player.start_attack(true)
	_expect(player.attack_variant == "heavy", "hold não selecionou golpe carregado")
	_expect(player.combo_index == 2, "golpe carregado não usa postura de finalizador")
	player._update_attack_state(0.29)
	_expect(active_events.size() == 1 and active_events[0].damage == 5, "carregado não publica um único início ativo com dano correto")
	_expect(
		player.attack_hitbox.monitoring
			and player.attack_hitbox._attack_id == &"vessel_charged"
			and player.attack_hitbox._tags.has("heavy"),
		"carregado anima, mas não abre sua hitbox física autoral"
	)
	player._update_attack_state(0.02)
	_expect(active_events.size() == 1, "carregado repete o evento de corte durante a mesma janela")
	player.attack_hitbox.cancel_strike()
	player._set_state(player.PlayerState.IDLE)
	player.start_air_attack()
	_expect(player.attack_variant == "air", "ataque aéreo não entrou em variante própria")
	_expect(player.velocity.y >= 180.0, "ataque aéreo não iniciou descida comprometida")
	player._update_attack_state(0.13)
	_expect(active_events.size() == 2 and active_events[1].damage == 3, "execução aérea não publica um único início ativo com dano correto")
	_expect(
		player.attack_hitbox.monitoring
			and player.attack_hitbox._attack_id == &"vessel_air_execution"
			and player.attack_hitbox._tags.has("air"),
		"execução aérea anima, mas não abre a hitbox descendente"
	)
	_expect(player._attack_frame_index() == 3, "hitbox aérea não coincide com primeiro quadro de impacto")
	player.update_sprite(1.0)
	_expect(player._current_attack_frames().has(player.sprite.texture), "ataque aéreo saiu de sua sequência")
	_expect(
		player._current_attack_frames()[0] == player._frames("titan_jump")[0],
		"ataque aéreo não usa o Salto do Titã autoral"
	)
	player.attack_timeline.elapsed = player.attack_timeline.startup + player.attack_timeline.active + player.attack_timeline.recovery * 0.9
	player.action_elapsed = player.attack_timeline.elapsed
	_expect(player._attack_frame_index() == 5, "recovery aérea não apaga o corpo nos resíduos 6–7")
	player.attack_variant = "heavy"
	_expect(
		player._current_attack_frames()[0] == player._frames("charged_attack")[0],
		"carregado não usa os quadros limpos do advanced motion"
	)
	_expect(
		not player._current_attack_frames().has(player._frames("finisher")[0]),
		"carregado ainda usa o finisher anterior"
	)
	player.attack_hitbox.cancel_strike()
	player._set_state(player.PlayerState.IDLE)
	player.start_attack(false)
	player._update_attack_state(player.ATTACK_HIT_TIMES[0] + 0.01)
	_expect(active_events.size() == 3 and active_events[2].damage == 1, "combo básico rompeu o contrato comum ao centralizar variantes")
	player.attack_hitbox.cancel_strike()
	player._set_state(player.PlayerState.IDLE)

func _test_attack_input_contract(player) -> void:
	player.dash_remaining = 0.0
	player._set_state(player.PlayerState.IDLE)
	player._begin_primary_attack_intent()
	_expect(player.state == player.PlayerState.ATTACK, "pressionar ataque não entra imediatamente no golpe")
	_expect(player.attack_variant == "basic", "toque inicial não preserva o corte comum")
	_expect(player.attack_timeline != null, "pressionamento não cria timeline no mesmo frame")
	player.update_sprite(0.0)
	_expect(
		player._frames("attack_1").has(player.sprite.texture),
		"pressionamento não troca imediatamente para uma pose de ataque"
	)
	player.advance_attack_intent(player.CHARGE_THRESHOLD + 0.01, true)
	_expect(player.attack_variant == "heavy", "segurar não ramifica o corte inicial para carregado")
	player.attack_timeline.advance(0.45)
	_expect(player.can_cancel_attack_recovery(), "recuperação não abre cancelamento defensivo")
	player.energy = 20.0
	player.start_dash()
	_expect(player.state == player.PlayerState.DASH, "dash não cancelou a recuperação")
	_expect(player.attack_hitbox.scale == Vector2.ONE, "cancelamento deixou escala de hitbox residual")
	_expect(not player._charge_indicator.visible, "cancelamento deixou indicador de hold visível")

func _test_attack_motion_profiles(player) -> void:
	var profile_positions: Array[Vector2] = []
	for combo_step in range(3):
		player.attack_variant = "basic"
		player.combo_index = combo_step
		player._begin_attack_timeline()
		player.attack_timeline.advance(player.ATTACK_HIT_TIMES[combo_step] + 0.01)
		player.action_elapsed = player.attack_timeline.elapsed
		var profile: Dictionary = player._attack_pose_profile()
		profile_positions.append(profile.position)
		_expect(profile.scale != Vector2.ONE, "golpe %d não transfere peso na pose" % (combo_step + 1))
		var frame_index: int = player._attack_frame_index()
		var animation_name: String = player.presentation_clock.current_attack_animation(player)
		var active_band: Vector2i = player.presentation_clock.ATTACK_FRAME_BANDS[animation_name][&"active"]
		_expect(
			frame_index >= active_band.x and frame_index <= active_band.y,
			"janela ativa do golpe %d não usa pose de contato" % (combo_step + 1)
		)
	player._set_state(player.PlayerState.IDLE)
	player.start_attack(true)
	player.attack_timeline.elapsed = player.attack_timeline.startup + player.attack_timeline.active * 0.8
	player.action_elapsed = player.attack_timeline.elapsed
	_expect(player._attack_frame_index() == 3, "carregado mantém seu segundo quadro de impacto dentro da janela ativa")
	_expect(profile_positions[0] != profile_positions[2], "combo não diferencia alcance corporal")
	player.attack_variant = "basic"
	player.combo_index = 0
	var first_attack: Array = player._current_attack_frames()
	player.combo_index = 1
	var second_attack: Array = player._current_attack_frames()
	player.combo_index = 2
	var finisher: Array = player._current_attack_frames()
	_expect(first_attack[0] != second_attack[0], "golpes 1 e 2 repetem a mesma silhueta")
	_expect(second_attack[0] != finisher[0], "golpe 2 e finalizador repetem a mesma silhueta")
	_expect(
		player.ATTACK_ROOT_SPEEDS[0] < player.ATTACK_ROOT_SPEEDS[1]
		and player.ATTACK_ROOT_SPEEDS[1] < player.ATTACK_ROOT_SPEEDS[2],
		"root motion não cresce com o compromisso do combo"
	)

func _test_death_animation(player) -> void:
	var death_frames: Array = player._frames("death")
	player._set_state(player.PlayerState.DEAD)
	player.action_elapsed = 10.0
	player.update_sprite(1.0)
	_expect(player.sprite.texture == death_frames[-1], "morte não conclui na pose final")
	player.action_elapsed = 20.0
	player.update_sprite(1.0)
	_expect(player.sprite.texture == death_frames[-1], "morte reinicia em loop")

func _test_stage_two_contract(player) -> void:
	player.set_vessel_stage(2, true)
	_expect(player.vessel_stage == 2, "Stage 2 não atualizou o estado do Vaso")
	_expect(player._stage_two_visuals.visible, "Stage 2 não alterou a silhueta")
	_expect(player._stage_two_visuals.get_child_count() >= 6, "halo fragmentado incompleto")
	player._stage_rite_elapsed = 0.6
	player.update_sprite(1.0)
	_expect(
		player._frames("stage_2_rite").has(player.sprite.texture),
		"Stage 2 não usa o novo rito autoral"
	)
	player.set_vessel_stage(1, false)
	_expect(not player._stage_two_visuals.visible, "Stage 2 não pode ser revertido para QA")

func _test_mobility_prototype_contract() -> void:
	var lab = load("res://godot/scenes/dev/mobility_lab.tscn").instantiate()
	get_root().add_child(lab)
	for _frame in range(30):
		await physics_frame
	var vessel = lab.get_node("World/Player")
	_expect(vessel.mobility_prototypes_enabled, "Átrio não habilita protótipos de mobilidade")
	vessel.energy = 20.0
	_expect(vessel.is_on_floor(), "Vaso não assentou no piso físico da bancada")
	var titan_started: bool = vessel.request_mobility_prototype()
	_expect(titan_started, "Salto do Titã não parte do piso da bancada")
	_expect(vessel.energy == 14.0, "Salto do Titã não consome 6 de Vigor")
	_expect(vessel.velocity.y == -vessel.TITAN_JUMP_FORCE, "Salto do Titã perdeu o impulso definido")
	_expect(vessel._mobility_visual == "titan_jump", "Salto do Titã não usa sua sequência autoral")
	await physics_frame
	var wings_started: bool = vessel.request_mobility_prototype()
	_expect(wings_started, "Asas de Mármore não ativam no ar")
	_expect(absf(vessel.energy - 6.04) <= 0.06, "Asas de Mármore não consomem 8 de Vigor")
	_expect(vessel._marble_wings_spent, "Asas não registram o uso aéreo único")
	_expect(not vessel.request_mobility_prototype(), "Asas podem repetir antes do pouso")
	_expect(lab.has_node("World/TitanMeasure/Support"), "medida do Titã flutua sem massa arquitetônica")
	_expect(lab.has_node("World/WingMeasure/Support"), "medida das asas flutua sem massa arquitetônica")
	lab.queue_free()
	await process_frame

func _test_divine_manifestation_contract(player) -> void:
	player.is_dead = false
	player.controls_locked = false
	player.dash_remaining = 0.0
	player._set_state(player.PlayerState.IDLE)
	player.set_vessel_stage(2, false)
	player.divine_manifestation_enabled = true
	player.set_echo("Memória")
	player.energy = 20.0
	var target := ManifestationTarget.new()
	target.add_to_group("enemies")
	target.collision_layer = 1
	target.collision_mask = 0
	var target_shape := CollisionShape2D.new()
	var target_circle := CircleShape2D.new()
	target_circle.radius = 18.0
	target_shape.shape = target_circle
	target.add_child(target_shape)
	target.global_position = player.global_position + Vector2(105.0, -42.0)
	player.get_parent().add_child(target)
	var echo_events: Array[String] = []
	var ability_events: Array[String] = []
	player.echo_connected.connect(func(echo_name: String, _damage: int): echo_events.append(echo_name), CONNECT_ONE_SHOT)
	player.ability_committed.connect(func(ability_name: String, _cost: float): ability_events.append(ability_name), CONNECT_ONE_SHOT)
	await physics_frame
	_expect(player.request_divine_manifestation(), "Manifestação não ativa no Stage 2 com recurso cheio")
	_expect(ability_events == ["Divindade"], "Manifestação aceita não publica sua decisão de recurso")
	_expect(player.energy == 0.0, "Manifestação não consome todo o Vigor")
	_expect(player._echo_cast_name == "Divindade", "Manifestação não possui estado de conjuração próprio")
	_expect(not player._echo_cast_hit_emitted, "Manifestação causa dano antes do telegraph")
	player._update_echo_cast_state(player.DIVINE_MANIFESTATION_HIT_TIME + 0.01)
	_expect(player._echo_cast_hit_emitted, "Manifestação não libera impacto na janela definida")
	var manifestation_shape := player.divine_manifestation_hitbox.get_node("CollisionShape2D").shape as CircleShape2D
	_expect(
		manifestation_shape != null
		and is_equal_approx(manifestation_shape.radius, 140.0)
		and player.echo_burst_hitbox.scale == Vector2.ONE,
		"Manifestação não possui alcance circular próprio ou ainda deforma a hitbox de Memória"
	)
	_expect(player.has_node("DivineManifestation"), "Manifestação não produz VFX procedural")
	var visual: Node = player.get_node_or_null("DivineManifestation")
	if visual != null:
		_expect(visual.get_child_count() == 20, "Manifestação excede ou perde o orçamento de 18 raios + 2 anéis")
	await physics_frame
	await physics_frame
	_expect(target.hits == 1 and target.last_damage == player.DIVINE_MANIFESTATION_DAMAGE, "Manifestação não aplica um único impacto com dano próprio")
	_expect(target.memory_marks == 0, "Manifestação ainda herda a marca da habilidade de Memória")
	_expect(echo_events == ["Divindade"], "feedback/telemetria registra a Manifestação como outro Eco")
	player._set_state(player.PlayerState.HURT)
	_expect(not player.divine_manifestation_hitbox.monitoring and player.divine_manifestation_hitbox._remaining == 0.0, "interrupção mantém a Manifestação causando dano")
	target.queue_free()
	await process_frame
	player._set_state(player.PlayerState.IDLE)
	player.set_vessel_stage(1, false)
	player.energy = 20.0
	_expect(not player.request_divine_manifestation(), "Stage 1 pode ativar a Manifestação")

func _test_relic_contract(player) -> void:
	player.is_dead = false
	player.controls_locked = false
	player.dash_remaining = 0.0
	player._set_state(player.PlayerState.IDLE)
	player._active_relic = "prometheus_heart"
	player._relic_cooldown = 0.0
	player.energy = 20.0
	_expect(player.request_active_relic(), "Coração de Prometeu equipado não ativa")
	_expect(player.energy == 12.0, "Coração não consome 8 de Vigor")
	_expect(player._echo_cast_name == "Prometeu", "relíquia ativa não possui conjuração própria")
	_expect(player._relic_cooldown == 5.0, "relíquia ativa não abre cooldown")
	player._set_state(player.PlayerState.IDLE)
	player._passive_relics = ["charon_obol"]
	player._obol_spent = false
	player.health = 3
	player.invulnerability = 0.0
	player.take_damage(6, 1.0)
	_expect(player.health == 1 and not player.is_dead, "Óbolo não evitou o primeiro dano fatal")
	player.invulnerability = 0.0
	player.take_damage(6, 1.0)
	_expect(player.is_dead, "Óbolo evitou mais de uma morte por vida")
	player.respawn(Vector2.ZERO)
	player.health = 3
	player.energy = 1.0
	player.rest_at_checkpoint()
	_expect(player.health == player.max_health and is_equal_approx(player.energy, float(player.max_energy)), "descanso no checkpoint não restaura Essência e Vigor")

func _test_hit_stop_contract() -> void:
	get_root().get_node("FeedbackDirector").hit_stop(0.035, 0.08)
	_expect(Engine.time_scale < 0.1, "hitstop não reduziu o tempo no impacto")
	await create_timer(0.16, true, false, true).timeout
	_expect(is_equal_approx(Engine.time_scale, 1.0), "hitstop não restaurou o tempo")
