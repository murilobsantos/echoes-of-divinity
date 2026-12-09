extends "res://godot/scripts/combat/combat_actor.gd"
class_name LastHerald

## O Último Arauto: chefe de leitura, compromisso e resposta.
##
## A família visual do Arauto usa mármore funerário, bronze escuro, fissuras
## douradas (Eco da Ordem) e um único machado ritual. O timing físico nasce das
## mesmas fases que dirigem as poses; toda ofensiva termina numa janela punível.
## Fase 1 (Reescrita Bíblia/Steam): primeiro chefe da Catedral da Ordem.
## Fase 2 (Avatar da Ordem) usa o dourado da Ordem — nunca o ciano antigo.

signal defeated(boss: CharacterBody2D)
signal phase_changed(phase: int)
signal attack_telegraphed(mode: String)
signal attack_executed(mode: String)
signal attack_connected(mode: String, target: Node2D, damage: int)
signal attack_phase_entered(mode: String, phase: StringName)
signal echo_counter_prepared(echo_name: String)

enum State {
	DORMANT,
	NEUTRAL,
	APPROACH,
	CLEAVE,
	CHARGE,
	RUPTURE,
	STAGGER,
	PHASE_TRANSITION,
	DEFEATED,
}

const GRAVITY := 1800.0
const WALK_SPEED := 62.0
const PHASE_TWO_SPEED := 78.0
const CLEAVE_RANGE := 126.0
const ENGAGE_RANGE := 500.0
const CLEAVE_STARTUP := 0.56
const CLEAVE_ACTIVE := 0.13
const CLEAVE_RECOVERY := 0.52
const CHARGE_STARTUP := 0.72
const CHARGE_ACTIVE := 0.52
const CHARGE_RECOVERY := 0.68
const CHARGE_SPEED := 285.0
const RUPTURE_STARTUP := 0.88
const RUPTURE_ACTIVE := 0.16
const RUPTURE_RECOVERY := 0.74
const DECISION_PAUSE := 0.32
const STAGGER_TIME := 0.24
const STAGGER_THRESHOLD := 6
const DEATH_DURATION := 1.35
const ANIMATION_ROOT := "res://assets/sprites/last_herald_rework"
const ATTACK_VFX := {
	"cleave": preload("res://assets/vfx/ritual-cleave.png"),
	"charge": preload("res://assets/vfx/hermes-dash.png"),
	"rupture": preload("res://assets/vfx/athena-rupture.png"),
}
const AttackTimelineScript := preload("res://godot/scripts/combat/attack_timeline.gd")

# Bandas inclusivas por fase. O contato físico e a pose de contato compartilham
# agora a mesma fonte temporal; isso impede, por exemplo, que o corte encerre a
# hitbox um frame antes do rastro de impacto aparecer.
const ATTACK_FRAME_BANDS := {
	"cleave": {
		&"startup": Vector2i(0, 2),
		&"active": Vector2i(3, 4),
		&"recovery": Vector2i(5, 6),
	},
	"charge": {
		&"startup": Vector2i(0, 2),
		&"active": Vector2i(3, 5),
		&"recovery": Vector2i(6, 7),
	},
	"rupture": {
		&"startup": Vector2i(0, 3),
		&"active": Vector2i(4, 5),
		&"recovery": Vector2i(6, 7),
	},
}

@onready var sprite: Sprite2D = $Sprite2D
@onready var attack_hitbox: CombatHitbox = $AttackHitbox
@onready var contact_shadow: Polygon2D = $ContactShadow

var player: Node2D
var max_health := 30
var active := false
var state := State.DORMANT
var state_elapsed := 0.0
var facing := -1.0
var phase_two := false
var attack_mode := ""
var attack_timeline
var decision_cooldown := 0.0
var attack_sequence := 0
var stagger_meter := 0
var _base_sprite_position := Vector2.ZERO
var _base_sprite_scale := Vector2.ONE
var _telegraph: Polygon2D
var _telegraph_outline: Line2D
var _rupture_ring: Line2D
var _phase_aura: Node2D
var _animations: Dictionary = {}
var _echo_reaction := ""
var _queued_followup := ""
var _stagger_pending := false
var _pending_guard_break := false

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as Node2D
	maximum_health = max_health
	initialize_combat()
	for animation_name in ["idle", "walk", "cleave", "charge", "rupture", "hurt", "death"]:
		_animations[animation_name] = FrameAnimationLibrary.load_sequence(ANIMATION_ROOT.path_join(animation_name))
	_base_sprite_position = sprite.position
	_base_sprite_scale = sprite.scale
	_create_combat_readability()
	attack_hitbox.connected.connect(_on_attack_hitbox_connected)
	_update_sprite()

func awaken() -> void:
	if active or is_defeated:
		return
	active = true
	# O Arauto se ergue devagar: 1 s de silêncio antes de agir (Bíblia Vol. XIV,
	# Cap. 17 — "levanta lentamente e a arena inteira vibra"). A cinemática
	# completa de ajoelhado→erguido precisa de quadros novos (Fase 2).
	decision_cooldown = 1.0
	_enter_state(State.NEUTRAL)
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		game_state.progression_event.emit(GameState.EVENT_BOSS_STARTED, {"boss": "ultimo_arauto"})

func disable_from_save() -> void:
	is_defeated = true
	active = false
	visible = false
	$CollisionShape2D.set_deferred("disabled", true)
	attack_hitbox.cancel_strike()

func complete_phase_transition() -> void:
	if state != State.PHASE_TRANSITION:
		return
	sprite.modulate = _resting_sprite_color()
	_phase_aura.visible = true
	decision_cooldown = 0.45
	_enter_state(State.NEUTRAL)

func _physics_process(delta: float) -> void:
	advance_combat(delta)
	# O Arauto permanece em quadro durante o encerramento. Como sua colisão é
	# desarmada ao morrer, gravidade posterior o enterraria sob a arena.
	if state == State.DEFEATED:
		state_elapsed += delta
		velocity = Vector2.ZERO
		_update_sprite()
		return
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	if not active or is_defeated:
		move_and_slide()
		if state != State.DEFEATED:
			_update_sprite()
		return
	state_elapsed += delta
	decision_cooldown = maxf(0.0, decision_cooldown - delta)
	if is_instance_valid(player) and state not in [State.CLEAVE, State.CHARGE, State.RUPTURE, State.STAGGER, State.PHASE_TRANSITION]:
		var delta_x := player.global_position.x - global_position.x
		if absf(delta_x) > 2.0:
			facing = signf(delta_x)
	match state:
		State.NEUTRAL:
			_process_neutral(delta)
		State.APPROACH:
			_process_approach(delta)
		State.CLEAVE, State.CHARGE, State.RUPTURE:
			_process_attack(delta)
		State.STAGGER:
			velocity.x = move_toward(velocity.x, 0.0, 420.0 * delta)
			if state_elapsed >= STAGGER_TIME:
				decision_cooldown = 0.3
				_enter_state(State.NEUTRAL)
		State.PHASE_TRANSITION:
			velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
	move_and_slide()
	_update_phase_aura()
	_update_sprite()

func _process_neutral(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, 360.0 * delta)
	if decision_cooldown > 0.0 or not is_instance_valid(player):
		return
	var distance := absf(player.global_position.x - global_position.x)
	if distance > ENGAGE_RANGE:
		return
	if phase_two and not _echo_reaction.is_empty():
		var reaction := _echo_reaction
		_echo_reaction = ""
		match reaction:
			"Ordem":
				_queued_followup = "cleave"
				_begin_attack("rupture")
			"Memória":
				_queued_followup = "rupture"
				_begin_attack("cleave")
			"Liberdade":
				_queued_followup = "cleave"
				_begin_attack("charge")
		return
	if distance > CLEAVE_RANGE:
		if phase_two and attack_sequence % 3 == 2 and distance < 330.0:
			_begin_attack("rupture")
		elif attack_sequence % 2 == 1 and distance > 185.0:
			_begin_attack("charge")
		else:
			_enter_state(State.APPROACH)
	else:
		_begin_attack("cleave")

func _process_approach(delta: float) -> void:
	if not is_instance_valid(player):
		_enter_state(State.NEUTRAL)
		return
	var distance := absf(player.global_position.x - global_position.x)
	if distance <= CLEAVE_RANGE:
		_begin_attack("cleave")
		return
	if distance > ENGAGE_RANGE:
		decision_cooldown = DECISION_PAUSE
		_enter_state(State.NEUTRAL)
		return
	var speed := PHASE_TWO_SPEED if phase_two else WALK_SPEED
	velocity.x = move_toward(velocity.x, facing * speed, speed * 5.0 * delta)

func _process_attack(delta: float) -> void:
	var events: Dictionary = attack_timeline.advance(delta)
	state_elapsed = attack_timeline.elapsed
	if state == State.CHARGE and attack_timeline.active_started and not attack_timeline.active_finished:
		velocity.x = facing * CHARGE_SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, 560.0 * delta)
	if events.active_started:
		attack_phase_entered.emit(attack_mode, &"active")
		_activate_attack()
	if events.active_ended:
		attack_phase_entered.emit(attack_mode, &"recovery")
		_hide_telegraph()
	if events.finished:
		attack_phase_entered.emit(attack_mode, &"complete")
		if _stagger_pending:
			_resolve_stagger()
			return
		if phase_two and not _queued_followup.is_empty():
			var followup := _queued_followup
			_queued_followup = ""
			_begin_attack(followup)
			return
		decision_cooldown = DECISION_PAUSE if not phase_two else 0.22
		_enter_state(State.NEUTRAL)

func _activate_attack() -> void:
	attack_hitbox.scale = Vector2.ONE
	match attack_mode:
		"charge":
			attack_hitbox.begin_strike(self, 6, facing, CHARGE_ACTIVE, Vector2(70.0, -44.0), &"herald_charge", PackedStringArray(["boss", "contact", "charge", "heavy"]))
		"rupture":
			# A ruptura ocupa 300 px de largura, exatamente o espaço anunciado
			# pela faixa no chão. Pular ou atravessar com dash são respostas válidas.
			attack_hitbox.scale = Vector2(2.58, 0.72)
			attack_hitbox.begin_strike(self, 5, facing, RUPTURE_ACTIVE, Vector2(0.0, -24.0), &"herald_rupture", PackedStringArray(["boss", "ground_wave", "area"]))
			_animate_rupture_ring()
		_:
			attack_hitbox.begin_strike(self, 5, facing, CLEAVE_ACTIVE, Vector2(86.0, -42.0), &"herald_cleave", PackedStringArray(["boss", "melee", "weapon", "cleave"]))
	_spawn_attack_vfx(attack_mode)
	attack_executed.emit(attack_mode)

func _on_attack_hitbox_connected(target: Node2D, damage: int) -> void:
	# Execução e contato são fatos distintos. O ataque pode mover ar, poeira ou
	# chão sem acertar o Vaso; impacto de arma/corpo só pertence a dano aceito.
	attack_connected.emit(attack_mode, target, damage)

func _spawn_attack_vfx(mode: String) -> void:
	var texture: Texture2D = ATTACK_VFX.get(mode)
	if texture == null:
		return
	var effect := Sprite2D.new()
	effect.name = "AttackVFX_%s" % mode.capitalize()
	effect.texture = texture
	effect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	effect.z_index = 4
	effect.flip_h = facing < 0.0
	effect.set_meta("attack_mode", mode)
	match mode:
		"charge":
			effect.position = Vector2(facing * 58.0, -44.0)
			effect.scale = Vector2(0.82, 0.82)
			effect.modulate = Color(0.9, 0.7, 0.3, 0.82)
		"rupture":
			effect.position = Vector2(0.0, -20.0)
			effect.scale = Vector2(1.05, 0.46)
			effect.modulate = Color(1.0, 0.66, 0.24, 0.88)
		_:
			effect.position = Vector2(facing * 68.0, -51.0)
			effect.scale = Vector2(0.58, 0.58)
			effect.modulate = Color(0.95, 0.78, 0.38, 0.86)
	add_child(effect)
	var tween := effect.create_tween().set_parallel(true)
	tween.tween_property(effect, "scale", effect.scale * 1.08, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(effect, "modulate:a", 0.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(effect.queue_free)

func take_hit(source_direction: float, damage: int) -> bool:
	if not active or state == State.PHASE_TRANSITION or not receive_damage(damage, source_direction, 58.0, 0.08):
		return false
	_flash_damage()
	stagger_meter += damage
	if health <= 0:
		_begin_defeat()
		return true
	if health <= max_health / 2 and not phase_two:
		phase_two = true
		stagger_meter = 0
		_stagger_pending = false
		_pending_guard_break = false
		attack_hitbox.cancel_strike()
		_hide_telegraph()
		velocity = Vector2.ZERO
		_enter_state(State.PHASE_TRANSITION)
		phase_changed.emit(2)
		return true
	if stagger_meter >= STAGGER_THRESHOLD:
		_request_stagger(false)
	return true

func apply_order_pressure(amount: float, _source_direction: float) -> bool:
	if not active or is_defeated or state == State.PHASE_TRANSITION:
		return false
	stagger_meter += ceili(amount)
	if stagger_meter < STAGGER_THRESHOLD:
		return false
	return _request_stagger(true)

func react_to_echo(echo_name: String) -> void:
	if not active or not phase_two or echo_name not in ["Ordem", "Memória", "Liberdade"]:
		return
	_echo_reaction = echo_name
	echo_counter_prepared.emit(echo_name)

func _begin_attack(mode: String) -> void:
	attack_mode = mode
	attack_sequence += 1
	match mode:
		"charge":
			_enter_state(State.CHARGE)
			attack_timeline = AttackTimelineScript.new(CHARGE_STARTUP, CHARGE_ACTIVE, CHARGE_RECOVERY)
		"rupture":
			_enter_state(State.RUPTURE)
			attack_timeline = AttackTimelineScript.new(RUPTURE_STARTUP, RUPTURE_ACTIVE, RUPTURE_RECOVERY)
		_:
			_enter_state(State.CLEAVE)
			attack_timeline = AttackTimelineScript.new(CLEAVE_STARTUP, CLEAVE_ACTIVE, CLEAVE_RECOVERY)
	_show_telegraph(mode)
	attack_phase_entered.emit(mode, &"startup")
	attack_telegraphed.emit(mode)

func _request_stagger(from_guard_break: bool) -> bool:
	if state in [State.CLEAVE, State.CHARGE, State.RUPTURE]:
		_stagger_pending = true
		_pending_guard_break = _pending_guard_break or from_guard_break
		return false
	_pending_guard_break = _pending_guard_break or from_guard_break
	_resolve_stagger()
	return true

func _resolve_stagger() -> void:
	var should_emit_guard_break := _pending_guard_break
	stagger_meter = 0
	_stagger_pending = false
	_pending_guard_break = false
	_queued_followup = ""
	attack_hitbox.cancel_strike()
	_enter_state(State.STAGGER)
	if should_emit_guard_break:
		guard_broken.emit()

func _enter_state(next_state: State) -> void:
	state = next_state
	state_elapsed = 0.0
	if state not in [State.CLEAVE, State.CHARGE, State.RUPTURE]:
		attack_timeline = null
		attack_hitbox.scale = Vector2.ONE
		_hide_telegraph()

func _update_sprite() -> void:
	var frames: Array = _animations.get("idle", [])
	var cadence := 1.25
	sprite.position = _base_sprite_position
	sprite.scale = _base_sprite_scale
	sprite.rotation = 0.0
	match state:
		State.APPROACH:
			frames = _animations["walk"]
			cadence = 0.78 if not phase_two else 0.62
		State.CLEAVE:
			frames = _animations["cleave"]
		State.CHARGE:
			frames = _animations["charge"]
		State.RUPTURE:
			frames = _animations["rupture"]
		State.STAGGER:
			frames = _animations["hurt"]
			cadence = STAGGER_TIME
		State.PHASE_TRANSITION:
			sprite.scale = _base_sprite_scale * Vector2(1.0 + sin(state_elapsed * 18.0) * 0.035, 1.0 - sin(state_elapsed * 18.0) * 0.025)
			sprite.modulate = Color(1.0, 0.8, 0.45)
		State.DEFEATED:
			frames = _animations["death"]
			cadence = DEATH_DURATION
	var frame_index := 0
	if state in [State.CLEAVE, State.CHARGE, State.RUPTURE] and attack_timeline != null:
		frame_index = _attack_frame_index(attack_mode, frames.size())
	else:
		var normalized_time := minf(state_elapsed / cadence, 0.999) if state == State.DEFEATED else fmod(state_elapsed, cadence) / cadence
		frame_index = int(floor(normalized_time * frames.size()))
	sprite.texture = frames[clampi(frame_index, 0, frames.size() - 1)]
	sprite.flip_h = facing < 0.0

func _attack_frame_index(mode: String, frame_count: int) -> int:
	if frame_count <= 1 or attack_timeline == null:
		return 0
	var bands: Dictionary = ATTACK_FRAME_BANDS.get(mode, {})
	var phase: StringName = attack_timeline.current_phase()
	if phase == &"complete":
		return frame_count - 1
	var fallback := Vector2i(0, frame_count - 1)
	var band: Vector2i = bands.get(phase, fallback)
	var first := clampi(band.x, 0, frame_count - 1)
	var last := clampi(band.y, first, frame_count - 1)
	var span := last - first + 1
	return first + mini(floori(attack_timeline.phase_progress() * float(span)), span - 1)

func _create_combat_readability() -> void:
	_telegraph = Polygon2D.new()
	_telegraph.name = "AttackTelegraph"
	_telegraph.z_index = -1
	_telegraph.visible = false
	add_child(_telegraph)
	_telegraph_outline = Line2D.new()
	_telegraph_outline.name = "AttackTelegraphOutline"
	_telegraph_outline.width = 1.5
	_telegraph_outline.antialiased = false
	_telegraph_outline.closed = true
	_telegraph_outline.visible = false
	_telegraph_outline.z_index = 0
	add_child(_telegraph_outline)
	_rupture_ring = Line2D.new()
	_rupture_ring.name = "RuptureWave"
	_rupture_ring.width = 3.0
	_rupture_ring.default_color = Color(0.92, 0.58, 0.22, 0.9)
	_rupture_ring.closed = true
	_rupture_ring.visible = false
	_rupture_ring.z_index = 3
	add_child(_rupture_ring)
	_create_phase_aura()

func _create_phase_aura() -> void:
	# A segunda fase precisa permanecer visível depois da cartela: fissuras
	# orbitais discretas comunicam a prisão rompida sem esconder a silhueta.
	_phase_aura = Node2D.new()
	_phase_aura.name = "BrokenSealAura"
	_phase_aura.z_index = -1
	_phase_aura.visible = false
	add_child(_phase_aura)
	for ring_index in range(3):
		var fracture := Line2D.new()
		fracture.width = 1.35 if ring_index < 2 else 2.0
		# Dourado da Ordem (Bíblia Vol. II, Cap. 17): o Eco rompe o corpo do
		# Arauto e ele vira Avatar da Ordem. Nunca ciano — ciano é Memória.
		fracture.default_color = Color(0.93, 0.68, 0.28, 0.42 - ring_index * 0.07)
		fracture.antialiased = false
		var points := PackedVector2Array()
		var point_count := 13
		for point_index in range(point_count):
			var angle := TAU * float(point_index) / float(point_count - 1)
			var radius := 48.0 + ring_index * 13.0
			var fracture_offset := 5.0 if point_index % 2 == 0 else -3.0
			points.append(Vector2(
				cos(angle) * (radius + fracture_offset),
				sin(angle) * (radius * 0.72 + fracture_offset)
			) + Vector2(0.0, -48.0))
		fracture.points = points
		_phase_aura.add_child(fracture)

func _update_phase_aura() -> void:
	if not is_instance_valid(_phase_aura) or not _phase_aura.visible:
		return
	var pulse := 1.0 + sin(Time.get_ticks_msec() * 0.006) * 0.035
	_phase_aura.scale = Vector2(pulse, pulse)
	_phase_aura.rotation = sin(Time.get_ticks_msec() * 0.0017) * 0.018

func _show_telegraph(mode: String) -> void:
	_telegraph.visible = true
	_telegraph_outline.visible = true
	_telegraph.modulate.a = 0.12
	_telegraph_outline.modulate.a = 0.24
	match mode:
		"charge":
			_telegraph.polygon = _face_points(PackedVector2Array([
				Vector2(18.0, -10.0), Vector2(286.0, -10.0),
				Vector2(314.0, -3.0), Vector2(286.0, 5.0),
				Vector2(18.0, 5.0), Vector2(32.0, -2.0),
			]))
			_telegraph.color = Color(0.82, 0.25, 0.18, 0.72)
			_telegraph_outline.default_color = Color(1.0, 0.48, 0.3, 0.92)
		"rupture":
			_telegraph.polygon = PackedVector2Array([
				Vector2(-152.0, -6.0), Vector2(-110.0, -12.0),
				Vector2(0.0, -8.0), Vector2(110.0, -12.0),
				Vector2(152.0, -6.0), Vector2(142.0, 4.0),
				Vector2(-142.0, 4.0),
			])
			_telegraph.color = Color(0.76, 0.47, 0.18, 0.74)
			_telegraph_outline.default_color = Color(1.0, 0.72, 0.31, 0.94)
		_:
			_telegraph.polygon = _face_points(PackedVector2Array([
				Vector2(12.0, -54.0), Vector2(38.0, -65.0),
				Vector2(76.0, -62.0), Vector2(112.0, -40.0),
				Vector2(126.0, -14.0), Vector2(116.0, 2.0),
				Vector2(92.0, -6.0), Vector2(62.0, -20.0),
				Vector2(30.0, -34.0),
			]))
			_telegraph.color = Color(0.7, 0.23, 0.25, 0.7)
			_telegraph_outline.default_color = Color(0.98, 0.48, 0.48, 0.94)
	_telegraph_outline.points = _telegraph.polygon
	var tween := create_tween().set_parallel(true)
	tween.tween_property(_telegraph, "modulate:a", 0.42, 0.2)
	tween.tween_property(_telegraph_outline, "modulate:a", 0.86, 0.2)

func _face_points(points: PackedVector2Array) -> PackedVector2Array:
	var oriented := PackedVector2Array()
	for point in points:
		oriented.append(Vector2(point.x * facing, point.y))
	return oriented

func _hide_telegraph() -> void:
	if is_instance_valid(_telegraph):
		_telegraph.visible = false
	if is_instance_valid(_telegraph_outline):
		_telegraph_outline.visible = false

func _animate_rupture_ring() -> void:
	var points := PackedVector2Array()
	for index in range(25):
		var angle := TAU * float(index) / 24.0
		points.append(Vector2(cos(angle), sin(angle) * 0.18) * 24.0 + Vector2(0.0, -4.0))
	_rupture_ring.points = points
	_rupture_ring.scale = Vector2.ONE
	_rupture_ring.modulate.a = 1.0
	_rupture_ring.visible = true
	var tween := create_tween()
	tween.parallel().tween_property(_rupture_ring, "scale", Vector2(6.2, 6.2), 0.34)
	tween.parallel().tween_property(_rupture_ring, "modulate:a", 0.0, 0.34)
	tween.tween_callback(func(): _rupture_ring.visible = false)

func _flash_damage() -> void:
	var accessibility := get_node_or_null("/root/Accessibility")
	if accessibility != null and accessibility.reduce_flashes:
		sprite.modulate = _resting_sprite_color().darkened(0.12)
		create_tween().tween_property(sprite, "modulate", _resting_sprite_color(), 0.12)
		return
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color(1.0, 0.42, 0.48), 0.035)
	tween.tween_property(sprite, "modulate", _resting_sprite_color(), 0.11)

func _resting_sprite_color() -> Color:
	return Color(1.0, 0.88, 0.6) if phase_two else Color.WHITE

func _begin_defeat() -> void:
	active = false
	state = State.DEFEATED
	_stagger_pending = false
	_pending_guard_break = false
	attack_hitbox.cancel_strike()
	_hide_telegraph()
	if is_instance_valid(_phase_aura):
		_phase_aura.visible = false
	$CollisionShape2D.set_deferred("disabled", true)
	collision_layer = 0
	velocity = Vector2.ZERO
	# A sombra acompanha o colapso em vez de conservar a largura da postura de
	# combate enquanto o corpo já está comprimido no quadro final.
	var shadow_settle := create_tween().set_parallel(true)
	shadow_settle.tween_property(contact_shadow, "scale:x", 0.68, DEATH_DURATION).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	shadow_settle.tween_property(contact_shadow, "modulate:a", 0.68, DEATH_DURATION).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	defeated.emit(self)
