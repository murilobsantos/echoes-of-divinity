extends CharacterBody2D

signal attack_active(origin: Vector2, facing_direction: float, damage: int)
signal damage_received(amount: int)
signal died
signal echo_ability_active(origin: Vector2, facing_direction: float, echo_name: String, damage: int, reach: float, hit_behind: bool)

const SPEED := 230.0
const DASH_SPEED := 560.0
const GRAVITY := 1800.0
const JUMP_FORCE := 610.0
const ATTACK_TIME := 0.62
const DASH_TIME := 0.18

const IDLE_FRAMES := [
	preload("res://assets/sprites/ritual/idle/0.png"), preload("res://assets/sprites/ritual/idle/1.png"),
	preload("res://assets/sprites/ritual/idle/2.png"), preload("res://assets/sprites/ritual/idle/3.png"),
]
const WALK_FRAMES := [
	preload("res://assets/sprites/ritual/walk/0.png"), preload("res://assets/sprites/ritual/walk/1.png"),
	preload("res://assets/sprites/ritual/walk/2.png"), preload("res://assets/sprites/ritual/walk/3.png"),
	preload("res://assets/sprites/ritual/walk/4.png"), preload("res://assets/sprites/ritual/walk/5.png"),
	preload("res://assets/sprites/ritual/walk/6.png"), preload("res://assets/sprites/ritual/walk/7.png"),
]
const ATTACK_FRAMES := [
	preload("res://assets/sprites/ritual/attack/0.png"), preload("res://assets/sprites/ritual/attack/1.png"),
	preload("res://assets/sprites/ritual/attack/2.png"), preload("res://assets/sprites/ritual/attack/3.png"),
	preload("res://assets/sprites/ritual/attack/4.png"), preload("res://assets/sprites/ritual/attack/5.png"),
	preload("res://assets/sprites/ritual/attack/7.png"), preload("res://assets/sprites/ritual/attack/8.png"),
	preload("res://assets/sprites/ritual/attack/9.png"), preload("res://assets/sprites/ritual/attack/0.png"),
]
const CLEAVE := preload("res://assets/vfx/ritual-cleave.png")
const ATHENA_RUPTURE := preload("res://assets/vfx/athena-rupture.png")
const HADES_REVELATION := preload("res://assets/vfx/hades-revelation.png")
const HERMES_DASH := preload("res://assets/vfx/hermes-dash.png")

@onready var sprite: Sprite2D = $Sprite2D

var max_health := 30
var health := 30
var max_energy := 20
var energy := 20.0
var facing := 1.0
var action := "idle"
var action_elapsed := 0.0
var dash_remaining := 0.0
var dash_held := false
var active_echo := "Nenhum"
var attack_hit_emitted := false
var invulnerability := 0.0
var is_dead := false
var controls_locked := false

func set_echo(echo_name: String) -> void:
	active_echo = echo_name
	# A afinidade passa a ser uma fonte de regras e VFX, não uma segunda camada
	# de sprite. Isso preserva a silhueta única do Viajante.

func _physics_process(delta: float) -> void:
	if is_dead:
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		move_and_slide()
		return
	if controls_locked:
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 10.0 * delta)
		move_and_slide()
		update_sprite(delta)
		return
	invulnerability = maxf(0.0, invulnerability - delta)
	var horizontal := Input.get_axis("ui_left", "ui_right")
	if Input.is_key_pressed(KEY_A): horizontal = -1.0
	if Input.is_key_pressed(KEY_D): horizontal = 1.0
	if horizontal != 0.0 and action != "attack": facing = horizontal
	if not is_on_floor(): velocity.y += GRAVITY * delta
	if (Input.is_action_just_pressed("ui_accept") or Input.is_key_pressed(KEY_W)) and is_on_floor() and action != "attack":
		velocity.y = -JUMP_FORCE
	var dash_pressed := Input.is_key_pressed(KEY_SHIFT) and not dash_held
	dash_held = Input.is_key_pressed(KEY_SHIFT)
	if dash_pressed and dash_remaining <= 0.0 and action != "attack" and energy >= 4.0:
		start_dash()
	if dash_remaining > 0.0:
		dash_remaining -= delta
		velocity.x = facing * DASH_SPEED
	else:
		velocity.x = move_toward(velocity.x, horizontal * SPEED, SPEED * 10.0 * delta)
	if action == "attack":
		action_elapsed += delta
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 9.0 * delta)
		if action_elapsed >= 0.24 and not attack_hit_emitted:
			attack_hit_emitted = true
			attack_active.emit(global_position, facing, 1)
		if action_elapsed >= ATTACK_TIME:
			action = "idle"
			action_elapsed = 0.0
	elif dash_remaining > 0.0:
		action = "dash"
	else:
		action = "walk" if absf(velocity.x) > 20.0 and is_on_floor() else "idle"
		action_elapsed += delta
	energy = minf(max_energy, energy + 2.4 * delta)
	move_and_slide()
	update_sprite(delta)

func _unhandled_input(event: InputEvent) -> void:
	if controls_locked or is_dead:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F and action != "attack": start_attack()
		if event.keycode == KEY_Q and energy >= 5.0 and action != "attack": use_echo_ability()

func start_attack() -> void:
	action = "attack"
	action_elapsed = 0.0
	attack_hit_emitted = false
	await get_tree().create_timer(0.24).timeout
	if action == "attack": spawn_effect(CLEAVE, Vector2(54.0 * facing, -56.0), Vector2(0.46, 0.46), 0.22)

func use_echo_ability() -> void:
	energy -= 5.0
	match active_echo:
		"Memória":
			echo_ability_active.emit(global_position, facing, active_echo, 1, 220.0, true)
			spawn_effect(HADES_REVELATION, Vector2(0.0, -58.0), Vector2(0.48, 0.48), 0.52)
		"Liberdade":
			start_dash(0.0)
		"Ordem", _:
			echo_ability_active.emit(global_position, facing, "Ordem", 2, 138.0, false)
			spawn_effect(ATHENA_RUPTURE, Vector2(54.0 * facing, -55.0), Vector2(0.39, 0.39), 0.52)

func take_damage(amount: int, source_direction: float) -> void:
	if invulnerability > 0.0:
		return
	health = max(0, health - amount)
	damage_received.emit(amount)
	if health == 0:
		is_dead = true
		velocity = Vector2.ZERO
		action = "idle"
		died.emit()
		return
	invulnerability = 0.55
	velocity.x = source_direction * 210.0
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
	action = "idle"
	sprite.modulate = Color.WHITE

func start_dash(cost: float = 4.0) -> void:
	energy -= cost
	dash_remaining = DASH_TIME
	action = "dash"
	action_elapsed = 0.0
	spawn_effect(HERMES_DASH, Vector2(-38.0 * facing, -48.0), Vector2(0.46, 0.46), DASH_TIME)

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
	var cadence := 1.2
	if action == "walk":
		frames = WALK_FRAMES
		cadence = 0.68
	elif action == "attack":
		frames = ATTACK_FRAMES
		cadence = ATTACK_TIME
	elif action == "dash":
		frames = WALK_FRAMES
		cadence = DASH_TIME
	var frame_index := int(floor(fmod(action_elapsed, cadence) / cadence * frames.size()))
	frame_index = clampi(frame_index, 0, frames.size() - 1)
	sprite.texture = frames[frame_index]
	sprite.flip_h = facing < 0.0
