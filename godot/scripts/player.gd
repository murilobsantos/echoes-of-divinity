extends CharacterBody2D

signal attack_active(origin: Vector2, facing_direction: float, damage: int)
signal attack_connected(damage: int)
signal damage_received(amount: int)
signal died
signal landed(world_position: Vector2, intensity: float)
signal echo_connected(echo_name: String, damage: int)

const SPEED := 230.0
const DASH_SPEED := 560.0
const GRAVITY := 1800.0
const FALL_GRAVITY := 2460.0
const JUMP_FORCE := 610.0
const COYOTE_TIME := 0.12
const JUMP_BUFFER_TIME := 0.12
const DASH_TIME := 0.18
const LANDING_TIME := 0.13
const JUMP_START_TIME := 0.065
const HURT_TIME := 0.16
const ATTACK_TIMES := [0.66, 0.58, 0.78]
const ATTACK_HIT_TIMES := [0.32, 0.27, 0.42]
const ATTACK_ACTIVE_TIMES := [0.11, 0.10, 0.13]
const ATTACK_DAMAGE := [1, 1, 2]

# PixelLab v4 preserva máscara, capa e espadão numa única família lateral.
# Nenhuma transição usa a antiga folha top-down nem um segundo personagem.
const IDLE_FRAMES := [
	preload("res://assets/sprites/ritual_v4/idle/0.png"), preload("res://assets/sprites/ritual_v4/idle/1.png"),
	preload("res://assets/sprites/ritual_v4/idle/2.png"), preload("res://assets/sprites/ritual_v4/idle/3.png"),
	preload("res://assets/sprites/ritual_v4/idle/4.png"),
]
const WALK_FRAMES := [
	preload("res://assets/sprites/ritual_v4/walk/0.png"), preload("res://assets/sprites/ritual_v4/walk/1.png"),
	preload("res://assets/sprites/ritual_v4/walk/2.png"), preload("res://assets/sprites/ritual_v4/walk/3.png"),
	preload("res://assets/sprites/ritual_v4/walk/4.png"), preload("res://assets/sprites/ritual_v4/walk/5.png"),
	preload("res://assets/sprites/ritual_v4/walk/6.png"), preload("res://assets/sprites/ritual_v4/walk/7.png"),
	preload("res://assets/sprites/ritual_v4/walk/8.png"),
]
const ATTACK_FRAMES := [
	preload("res://assets/sprites/ritual_v4/attack/0.png"), preload("res://assets/sprites/ritual_v4/attack/1.png"),
	preload("res://assets/sprites/ritual_v4/attack/2.png"), preload("res://assets/sprites/ritual_v4/attack/3.png"),
	preload("res://assets/sprites/ritual_v4/attack/4.png"), preload("res://assets/sprites/ritual_v4/attack/5.png"),
	preload("res://assets/sprites/ritual_v4/attack/6.png"), preload("res://assets/sprites/ritual_v4/attack/7.png"),
	preload("res://assets/sprites/ritual_v4/attack/8.png"),
]
const DASH_FRAMES := [
	preload("res://assets/sprites/ritual/dash/0.png"), preload("res://assets/sprites/ritual/dash/1.png"),
	preload("res://assets/sprites/ritual/dash/2.png"), preload("res://assets/sprites/ritual/dash/3.png"),
	preload("res://assets/sprites/ritual/dash/4.png"), preload("res://assets/sprites/ritual/dash/5.png"),
]
const HURT_FRAMES := [
	preload("res://assets/sprites/ritual/hit/0.png"), preload("res://assets/sprites/ritual/hit/1.png"),
	preload("res://assets/sprites/ritual/hit/2.png"), preload("res://assets/sprites/ritual/hit/3.png"),
	preload("res://assets/sprites/ritual/hit/4.png"), preload("res://assets/sprites/ritual/hit/5.png"),
]
const CLEAVE := preload("res://assets/vfx/ritual-cleave.png")
const ATHENA_RUPTURE := preload("res://assets/vfx/athena-rupture.png")
const HADES_REVELATION := preload("res://assets/vfx/hades-revelation.png")
const HERMES_DASH := preload("res://assets/vfx/hermes-dash.png")
const AttackTimelineScript := preload("res://godot/scripts/combat/attack_timeline.gd")

## Estados exclusivos do Vaso. O texto `action` é preservado apenas como uma
## leitura amigável para HUDs e inspeção; a regra de gameplay usa este enum.
enum PlayerState { IDLE, WALK, JUMP_START, RISE, FALL, LAND, DASH, ATTACK, HURT, DEAD, LOCKED }
const STATE_LABELS := {
	PlayerState.IDLE: "idle",
	PlayerState.WALK: "walk",
	PlayerState.JUMP_START: "jump_start",
	PlayerState.RISE: "rise",
	PlayerState.FALL: "fall",
	PlayerState.LAND: "landing",
	PlayerState.DASH: "dash",
	PlayerState.ATTACK: "attack",
	PlayerState.HURT: "hurt",
	PlayerState.DEAD: "dead",
	PlayerState.LOCKED: "locked",
}

@onready var sprite: Sprite2D = $Sprite2D
@onready var echo_visuals: Node2D = $EchoVisuals
@onready var attack_hitbox: CombatHitbox = $AttackHitbox
@onready var echo_front_hitbox: CombatHitbox = $EchoFrontHitbox
@onready var echo_burst_hitbox: CombatHitbox = $EchoBurstHitbox

var max_health := 30
var health := 30
var max_energy := 20
var energy := 20.0
var facing := 1.0
var state := PlayerState.IDLE
var action := "idle"
var action_elapsed := 0.0
var dash_remaining := 0.0
var jump_held := false
var coyote_remaining := 0.0
var jump_buffer_remaining := 0.0
var dash_afterimage_remaining := 0.0
var active_echo := "Nenhum"
var attack_hit_emitted := false
var attack_queued := false
var combo_index := 0
var invulnerability := 0.0
var is_dead := false
var controls_locked := false
var attack_timeline

func _ready() -> void:
	attack_hitbox.connected.connect(_on_attack_connected)
	echo_front_hitbox.connected.connect(_on_echo_front_connected)
	echo_burst_hitbox.connected.connect(_on_echo_burst_connected)
	_refresh_echo_visuals()

func _set_state(next_state: PlayerState) -> void:
	if state == next_state:
		return
	state = next_state
	action = STATE_LABELS.get(state, "idle")
	action_elapsed = 0.0

func set_echo(echo_name: String) -> void:
	active_echo = echo_name
	# A afinidade altera regras e marcas ao redor da silhueta; ela nunca cria
	# outra espada ou troca o corpo por um PNG concorrente.
	if is_node_ready():
		_refresh_echo_visuals()

func _refresh_echo_visuals() -> void:
	for child in echo_visuals.get_children():
		child.queue_free()
	if active_echo == "Nenhum":
		return
	match active_echo:
		"Ordem":
			_build_order_marks()
		"Memória":
			_build_memory_marks()
		"Liberdade":
			_build_freedom_marks()

func _build_order_marks() -> void:
	# Ordem não clareia a armadura inteira: pequenos fragmentos dourados se
	# mantêm em órbita disciplinada, como uma geometria tentando ocupar o Vaso.
	for index in range(5):
		var mark := Polygon2D.new()
		var size := 1.6 if index % 2 == 0 else 1.1
		mark.polygon = PackedVector2Array([
			Vector2(0.0, -size * 2.0), Vector2(size, 0.0),
			Vector2(0.0, size * 2.0), Vector2(-size, 0.0),
		])
		mark.color = Color(0.86, 0.62, 0.24, 0.66)
		var angle := TAU * float(index) / 5.0
		mark.position = Vector2(cos(angle) * 20.0, -58.0 + sin(angle) * 13.0)
		echo_visuals.add_child(mark)
		var orbit := create_tween().set_loops()
		orbit.tween_property(mark, "position:y", mark.position.y - 3.0, 0.9 + index * 0.08)
		orbit.tween_property(mark, "position:y", mark.position.y, 0.9 + index * 0.08)

func _build_memory_marks() -> void:
	# Memória é discreta e vertical: inscrições e pequenos ecos índigo escapam
	# da máscara, em vez de uma segunda capa ou arma espectral.
	var glyph := Line2D.new()
	glyph.width = 1.0
	glyph.default_color = Color(0.55, 0.45, 0.8, 0.5)
	glyph.points = PackedVector2Array([
		Vector2(0.0, -78.0), Vector2(5.0, -72.0), Vector2(0.0, -66.0),
		Vector2(-5.0, -72.0), Vector2(0.0, -78.0),
	])
	echo_visuals.add_child(glyph)
	for index in range(3):
		var mote := Polygon2D.new()
		mote.polygon = PackedVector2Array([Vector2(-1.2, 0.0), Vector2(0.0, -1.2), Vector2(1.2, 0.0), Vector2(0.0, 1.2)])
		mote.color = Color(0.58, 0.5, 0.88, 0.52)
		mote.position = Vector2(-13.0 + index * 13.0, -48.0 - index * 8.0)
		echo_visuals.add_child(mote)
		var drift := create_tween().set_loops()
		drift.tween_property(mote, "position:y", mote.position.y - 6.0, 1.1 + index * 0.16)
		drift.tween_property(mote, "position:y", mote.position.y, 1.1 + index * 0.16)

func _build_freedom_marks() -> void:
	# Liberdade aparece no tecido e no ar atrás do Vaso: traços breves de vento,
	# não asas nem um clone luminoso do personagem.
	for index in range(3):
		var wind := Line2D.new()
		wind.width = 1.0
		wind.default_color = Color(0.28, 0.84, 0.91, 0.46)
		wind.points = PackedVector2Array([
			Vector2(-8.0 - index * 4.0, -36.0 - index * 10.0),
			Vector2(-22.0 - index * 8.0, -32.0 - index * 10.0),
			Vector2(-31.0 - index * 8.0, -35.0 - index * 10.0),
		])
		echo_visuals.add_child(wind)
		var flutter := create_tween().set_loops()
		flutter.tween_property(wind, "position:x", -4.0, 0.52 + index * 0.11)
		flutter.tween_property(wind, "position:x", 2.0, 0.52 + index * 0.11)

func _physics_process(delta: float) -> void:
	if is_dead:
		_set_state(PlayerState.DEAD)
		_apply_gravity(delta)
		move_and_slide()
		return
	if controls_locked:
		_set_state(PlayerState.LOCKED)
		_apply_gravity(delta)
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 10.0 * delta)
		move_and_slide()
		update_sprite(delta)
		return

	var was_grounded := is_on_floor()
	if was_grounded:
		coyote_remaining = COYOTE_TIME
	else:
		coyote_remaining = maxf(0.0, coyote_remaining - delta)
	invulnerability = maxf(0.0, invulnerability - delta)

	var horizontal := EodInput.move_axis()
	if horizontal != 0.0 and state != PlayerState.ATTACK:
		facing = horizontal

	var wants_jump := EodInput.jump_just_pressed()
	jump_held = EodInput.jump_pressed()
	if wants_jump:
		jump_buffer_remaining = JUMP_BUFFER_TIME
	else:
		jump_buffer_remaining = maxf(0.0, jump_buffer_remaining - delta)
	if jump_buffer_remaining > 0.0 and coyote_remaining > 0.0 and state != PlayerState.ATTACK:
		velocity.y = -JUMP_FORCE
		jump_buffer_remaining = 0.0
		coyote_remaining = 0.0
		_set_state(PlayerState.JUMP_START)

	_apply_gravity(delta)
	var dash_pressed := EodInput.dash_just_pressed()
	if dash_pressed and dash_remaining <= 0.0 and state != PlayerState.ATTACK and state != PlayerState.HURT and energy >= 4.0:
		start_dash()
	if EodInput.attack_just_pressed() and dash_remaining <= 0.0 and state != PlayerState.HURT:
		start_attack()
	if EodInput.echo_just_pressed() and energy >= 5.0 and state != PlayerState.ATTACK and dash_remaining <= 0.0:
		use_echo_ability()

	if dash_remaining > 0.0:
		action_elapsed += delta
		dash_remaining -= delta
		dash_afterimage_remaining -= delta
		velocity.x = facing * DASH_SPEED
		if dash_afterimage_remaining <= 0.0:
			_spawn_afterimage()
			dash_afterimage_remaining = 0.045
	else:
		velocity.x = move_toward(velocity.x, horizontal * SPEED, SPEED * 10.0 * delta)

	_update_attack_state(delta)
	# Landing tem uma janela curta própria. Antes esta ação era criada e apagada
	# no mesmo tick por esta seleção genérica, tornando o pouso sem peso visual.
	if state == PlayerState.HURT:
		action_elapsed += delta
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 7.0 * delta)
		if action_elapsed >= HURT_TIME:
			_set_state(PlayerState.IDLE)
	elif state == PlayerState.JUMP_START:
		action_elapsed += delta
		if action_elapsed >= JUMP_START_TIME:
			_set_state(PlayerState.RISE)
	elif state == PlayerState.LAND:
		action_elapsed += delta
		if action_elapsed >= LANDING_TIME:
			_set_state(PlayerState.IDLE)
	elif state != PlayerState.ATTACK and state != PlayerState.HURT and dash_remaining <= 0.0:
		if not was_grounded:
			_set_state(PlayerState.RISE if velocity.y < 0.0 else PlayerState.FALL)
		elif absf(velocity.x) > 20.0:
			_set_state(PlayerState.WALK)
		else:
			_set_state(PlayerState.IDLE)
		action_elapsed += delta
	energy = minf(max_energy, energy + 2.4 * delta)
	var was_falling := velocity.y > 0.0
	move_and_slide()
	if not was_grounded and is_on_floor() and was_falling:
		_on_landed()
	update_sprite(delta)

func _apply_gravity(delta: float) -> void:
	if is_on_floor():
		return
	var gravity := GRAVITY
	if velocity.y < 0.0 and not jump_held:
		gravity = FALL_GRAVITY
	elif velocity.y > 0.0:
		gravity = FALL_GRAVITY
	velocity.y += gravity * delta

func _update_attack_state(delta: float) -> void:
	if state != PlayerState.ATTACK:
		return
	var events: Dictionary = attack_timeline.advance(delta)
	action_elapsed = attack_timeline.elapsed
	velocity.x = move_toward(velocity.x, 0.0, SPEED * 9.0 * delta)
	if events.active_started and not attack_hit_emitted:
		attack_hit_emitted = true
		attack_active.emit(global_position, facing, ATTACK_DAMAGE[combo_index])
		attack_hitbox.begin_strike(self, ATTACK_DAMAGE[combo_index], facing, ATTACK_ACTIVE_TIMES[combo_index], Vector2(64.0, -34.0))
		spawn_effect(CLEAVE, Vector2(54.0 * facing, -56.0), Vector2(0.46 + combo_index * 0.04, 0.46 + combo_index * 0.04), 0.22)
	if not events.finished:
		return
	if attack_queued and combo_index < ATTACK_TIMES.size() - 1:
		combo_index += 1
		attack_queued = false
		_begin_attack_timeline()
		attack_hit_emitted = false
		return
	_set_state(PlayerState.IDLE)
	combo_index = 0
	attack_queued = false

func start_attack() -> void:
	if state == PlayerState.ATTACK:
		attack_queued = true
		return
	if state == PlayerState.DASH or state == PlayerState.HURT or state == PlayerState.LOCKED:
		return
	_set_state(PlayerState.ATTACK)
	combo_index = 0
	attack_hit_emitted = false
	attack_queued = false
	_begin_attack_timeline()

func _begin_attack_timeline() -> void:
	var startup: float = ATTACK_HIT_TIMES[combo_index]
	var active: float = ATTACK_ACTIVE_TIMES[combo_index]
	var recovery: float = maxf(0.0, ATTACK_TIMES[combo_index] - startup - active)
	attack_timeline = AttackTimelineScript.new(startup, active, recovery)
	action_elapsed = 0.0

func _on_attack_connected(_target: Node2D, damage: int) -> void:
	attack_connected.emit(damage)

func _on_echo_front_connected(_target: Node2D, damage: int) -> void:
	echo_connected.emit("Ordem", damage)

func _on_echo_burst_connected(_target: Node2D, damage: int) -> void:
	echo_connected.emit("Memória", damage)

func use_echo_ability() -> void:
	energy -= 5.0
	match active_echo:
		"Memória":
			echo_burst_hitbox.begin_strike(self, 1, facing, 0.18, Vector2(0.0, -42.0))
			spawn_effect(HADES_REVELATION, Vector2(0.0, -58.0), Vector2(0.48, 0.48), 0.52)
		"Liberdade":
			start_dash(0.0)
		"Ordem", _:
			echo_front_hitbox.begin_strike(self, 2, facing, 0.16, Vector2(82.0, -36.0))
			spawn_effect(ATHENA_RUPTURE, Vector2(54.0 * facing, -55.0), Vector2(0.39, 0.39), 0.52)

func take_damage(amount: int, source_direction: float) -> void:
	if invulnerability > 0.0:
		return
	health = max(0, health - amount)
	damage_received.emit(amount)
	if health == 0:
		is_dead = true
		velocity = Vector2.ZERO
		_set_state(PlayerState.DEAD)
		died.emit()
		return
	invulnerability = 0.55
	velocity.x = source_direction * 210.0
	_set_state(PlayerState.HURT)
	sprite.modulate = Color(1.0, 0.38, 0.55)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.16)

func respawn(at_position: Vector2) -> void:
	global_position = at_position
	velocity = Vector2.ZERO
	health = max_health
	energy = max_energy
	is_dead = false
	invulnerability = 1.0
	_set_state(PlayerState.IDLE)
	sprite.modulate = Color.WHITE

func start_dash(cost: float = 4.0) -> void:
	energy -= cost
	dash_remaining = DASH_TIME
	dash_afterimage_remaining = 0.0
	_set_state(PlayerState.DASH)
	spawn_effect(HERMES_DASH, Vector2(-38.0 * facing, -48.0), Vector2(0.46, 0.46), DASH_TIME)

func _on_landed() -> void:
	_set_state(PlayerState.LAND)
	landed.emit(global_position, 4.0)
	_spawn_landing_dust()
	var squash := create_tween()
	sprite.scale = Vector2(1.12, 0.86)
	squash.tween_property(sprite, "scale", Vector2.ONE, 0.12)

func _spawn_afterimage() -> void:
	var ghost := Sprite2D.new()
	ghost.texture = sprite.texture
	ghost.global_position = sprite.global_position
	ghost.flip_h = sprite.flip_h
	ghost.scale = sprite.scale
	ghost.modulate = Color(0.28, 0.88, 1.0, 0.42)
	ghost.z_index = sprite.z_index - 1
	ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	get_parent().add_child(ghost)
	var fade := create_tween()
	fade.tween_property(ghost, "modulate:a", 0.0, 0.16)
	fade.tween_callback(ghost.queue_free)

func _spawn_landing_dust() -> void:
	var dust := Node2D.new()
	dust.global_position = global_position + Vector2(0.0, -2.0)
	dust.z_index = -1
	get_parent().add_child(dust)
	for index in range(7):
		var chip := Polygon2D.new()
		var size := randf_range(1.2, 3.4)
		chip.polygon = PackedVector2Array([Vector2(-size, 0.0), Vector2(0.0, -size), Vector2(size, 0.0)])
		chip.color = Color(0.48, 0.62, 0.63, 0.75)
		chip.position = Vector2(randf_range(-11.0, 11.0), randf_range(-2.0, 3.0))
		dust.add_child(chip)
		var tween := create_tween().set_parallel(true)
		tween.tween_property(chip, "position", chip.position + Vector2(randf_range(-24.0, 24.0), randf_range(-7.0, -18.0)), 0.22)
		tween.tween_property(chip, "modulate:a", 0.0, 0.24)
	var cleanup := create_tween()
	cleanup.tween_interval(0.28)
	cleanup.tween_callback(dust.queue_free)

func spawn_effect(texture: Texture2D, offset: Vector2, effect_scale: Vector2, lifetime: float) -> void:
	var effect := Sprite2D.new()
	effect.texture = texture
	effect.position = offset
	effect.scale = effect_scale
	effect.flip_h = facing < 0.0
	effect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(effect)
	var tween := create_tween()
	tween.tween_property(effect, "scale", effect_scale * 1.22, lifetime)
	tween.parallel().tween_property(effect, "modulate:a", 0.0, lifetime)
	tween.tween_callback(effect.queue_free)

func update_sprite(delta: float) -> void:
	var frames: Array = IDLE_FRAMES
	var cadence := 1.45
	var target_scale := Vector2.ONE
	if state == PlayerState.WALK:
		frames = WALK_FRAMES
		cadence = 0.78
	elif state == PlayerState.ATTACK:
		frames = ATTACK_FRAMES
		cadence = ATTACK_TIMES[combo_index]
	elif state == PlayerState.DASH:
		frames = DASH_FRAMES
		cadence = DASH_TIME
		target_scale = Vector2(1.14, 0.9)
	elif state == PlayerState.HURT:
		frames = HURT_FRAMES
		cadence = HURT_TIME
		target_scale = Vector2(0.96, 1.04)
	elif state == PlayerState.JUMP_START:
		frames = IDLE_FRAMES
		cadence = JUMP_START_TIME
		target_scale = Vector2(1.12, 0.88)
	elif state == PlayerState.RISE:
		frames = IDLE_FRAMES
		cadence = 0.4
		target_scale = Vector2(0.92, 1.08)
	elif state == PlayerState.FALL:
		frames = IDLE_FRAMES
		cadence = 0.4
		target_scale = Vector2(1.04, 0.97)
	elif state == PlayerState.LAND:
		frames = IDLE_FRAMES
		cadence = LANDING_TIME
		target_scale = Vector2(1.12, 0.86)
	var frame_index := int(floor(fmod(action_elapsed, cadence) / cadence * frames.size()))
	frame_index = clampi(frame_index, 0, frames.size() - 1)
	sprite.texture = frames[frame_index]
	sprite.flip_h = facing < 0.0
	# Mesmo antes de termos frames exclusivos de pulo, a silhueta responde ao arco
	# físico: comprime antes do salto, estica na subida e pesa no pouso.
	sprite.scale = sprite.scale.lerp(target_scale, minf(1.0, delta * 18.0))
