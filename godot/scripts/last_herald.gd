extends CharacterBody2D
class_name LastHerald

signal health_changed(current: int, maximum: int)
signal defeated(boss: CharacterBody2D)
signal phase_changed(phase: int)

const GRAVITY := 1800.0
const WALK_SPEED := 72.0
const ATTACK_RANGE := 118.0
const ATTACK_TIME := 0.96

const IDLE := [
	preload("res://assets/sprites/minotaur/idle/idle_1.png"), preload("res://assets/sprites/minotaur/idle/idle_2.png"),
	preload("res://assets/sprites/minotaur/idle/idle_3.png"), preload("res://assets/sprites/minotaur/idle/idle_4.png"),
	preload("res://assets/sprites/minotaur/idle/idle_5.png"), preload("res://assets/sprites/minotaur/idle/idle_6.png"),
	preload("res://assets/sprites/minotaur/idle/idle_7.png"), preload("res://assets/sprites/minotaur/idle/idle_8.png"),
	preload("res://assets/sprites/minotaur/idle/idle_9.png"), preload("res://assets/sprites/minotaur/idle/idle_10.png"),
	preload("res://assets/sprites/minotaur/idle/idle_11.png"), preload("res://assets/sprites/minotaur/idle/idle_12.png"),
]
const WALK := [
	preload("res://assets/sprites/minotaur/walk/walk_1.png"), preload("res://assets/sprites/minotaur/walk/walk_2.png"),
	preload("res://assets/sprites/minotaur/walk/walk_3.png"), preload("res://assets/sprites/minotaur/walk/walk_4.png"),
	preload("res://assets/sprites/minotaur/walk/walk_5.png"), preload("res://assets/sprites/minotaur/walk/walk_6.png"),
	preload("res://assets/sprites/minotaur/walk/walk_7.png"), preload("res://assets/sprites/minotaur/walk/walk_8.png"),
	preload("res://assets/sprites/minotaur/walk/walk_9.png"), preload("res://assets/sprites/minotaur/walk/walk_10.png"),
	preload("res://assets/sprites/minotaur/walk/walk_11.png"), preload("res://assets/sprites/minotaur/walk/walk_12.png"),
]
const ATTACK := [
	preload("res://assets/sprites/minotaur/atk_1/atk_1_1.png"), preload("res://assets/sprites/minotaur/atk_1/atk_1_2.png"),
	preload("res://assets/sprites/minotaur/atk_1/atk_1_3.png"), preload("res://assets/sprites/minotaur/atk_1/atk_1_4.png"),
	preload("res://assets/sprites/minotaur/atk_1/atk_1_5.png"), preload("res://assets/sprites/minotaur/atk_1/atk_1_6.png"),
	preload("res://assets/sprites/minotaur/atk_1/atk_1_7.png"), preload("res://assets/sprites/minotaur/atk_1/atk_1_8.png"),
	preload("res://assets/sprites/minotaur/atk_1/atk_1_9.png"), preload("res://assets/sprites/minotaur/atk_1/atk_1_10.png"),
	preload("res://assets/sprites/minotaur/atk_1/atk_1_11.png"), preload("res://assets/sprites/minotaur/atk_1/atk_1_12.png"),
]

@onready var sprite: Sprite2D = $Sprite2D
var player: Node2D
var max_health := 24
var health := 24
var active := false
var is_defeated := false
var state := "dormant"
var state_elapsed := 0.0
var attack_struck := false
var facing := -1.0
var phase_two := false
var phase_transition := false

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as Node2D
	health_changed.emit(health, max_health)
	_update_sprite()

func awaken() -> void:
	if active or is_defeated:
		return
	active = true
	state = "idle"
	state_elapsed = 0.0

func disable_from_save() -> void:
	is_defeated = true
	active = false
	visible = false
	$CollisionShape2D.set_deferred("disabled", true)

func complete_phase_transition() -> void:
	phase_transition = false
	state = "idle"
	state_elapsed = 0.0

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	if not active or is_defeated:
		move_and_slide()
		_update_sprite()
		return
	if phase_transition:
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 10.0 * delta)
		move_and_slide()
		_update_sprite()
		return
	var distance_x: float = player.global_position.x - global_position.x
	if distance_x != 0.0:
		facing = signf(distance_x)
	if state == "attack":
		state_elapsed += delta
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 7.0 * delta)
		if state_elapsed >= 0.48 and not attack_struck:
			attack_struck = true
			if absf(distance_x) < ATTACK_RANGE and absf(player.global_position.y - global_position.y) < 100.0:
				player.call("take_damage", 5, facing)
		if state_elapsed >= ATTACK_TIME:
			state = "idle"
			state_elapsed = 0.0
	else:
		if absf(distance_x) <= ATTACK_RANGE:
			state = "attack"
			state_elapsed = 0.0
			attack_struck = false
		elif absf(distance_x) < 470.0:
			state = "walk"
			var phase_multiplier := 1.25 if phase_two else 1.0
			velocity.x = move_toward(velocity.x, facing * WALK_SPEED * phase_multiplier, WALK_SPEED * 5.0 * delta)
		else:
			state = "idle"
			velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 5.0 * delta)
		state_elapsed += delta
	move_and_slide()
	_update_sprite()

func take_hit(source_direction: float, damage: int) -> void:
	if not active or is_defeated:
		return
	health = max(0, health - damage)
	health_changed.emit(health, max_health)
	velocity.x = source_direction * 72.0
	sprite.modulate = Color(1.0, 0.42, 0.48)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.14)
	if health > 0 and health <= max_health / 2 and not phase_two:
		phase_two = true
		phase_transition = true
		state = "idle"
		state_elapsed = 0.0
		velocity = Vector2.ZERO
		# A prisão racha antes de o Arauto voltar a agir: é uma pausa de leitura,
		# não um simples multiplicador invisível de velocidade.
		var rupture_tween := create_tween()
		rupture_tween.tween_property(sprite, "modulate", Color(1.0, 0.72, 1.0), 0.08)
		rupture_tween.tween_property(sprite, "modulate", Color(0.92, 0.78, 1.0), 0.26)
		phase_changed.emit(2)
	if health == 0:
		is_defeated = true
		state = "defeated"
		$CollisionShape2D.set_deferred("disabled", true)
		var death_tween := create_tween()
		death_tween.tween_property(sprite, "modulate:a", 0.0, 1.2)
		defeated.emit(self)

func _update_sprite() -> void:
	var frames: Array = IDLE
	var cadence := 1.4
	if state == "walk":
		frames = WALK
		cadence = 0.9
	elif state == "attack":
		frames = ATTACK
		cadence = ATTACK_TIME
	var frame_index := int(floor(fmod(state_elapsed, cadence) / cadence * frames.size()))
	sprite.texture = frames[clampi(frame_index, 0, frames.size() - 1)]
	# A fonte original encara a direita; espelhamos só quando o jogador está à esquerda.
	sprite.flip_h = facing < 0.0
