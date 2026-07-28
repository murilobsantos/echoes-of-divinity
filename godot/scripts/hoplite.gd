extends "res://godot/scripts/combat/combat_actor.gd"

signal defeated(hoplite: CharacterBody2D)

const GRAVITY := 1800.0
const WALK_SPEED := 92.0
const ATTACK_RANGE := 78.0
const ATTACK_TIME := 0.72

const IDLE := [preload("res://assets/sprites/hoplite/idle/00.png")]
const WALK := [
	preload("res://assets/sprites/hoplite/walk/00.png"), preload("res://assets/sprites/hoplite/walk/01.png"),
	preload("res://assets/sprites/hoplite/walk/02.png"), preload("res://assets/sprites/hoplite/walk/03.png"),
	preload("res://assets/sprites/hoplite/walk/04.png"), preload("res://assets/sprites/hoplite/walk/05.png"),
	preload("res://assets/sprites/hoplite/walk/06.png"), preload("res://assets/sprites/hoplite/walk/07.png"),
	preload("res://assets/sprites/hoplite/walk/08.png"),
]
const ATTACK := [
	preload("res://assets/sprites/hoplite/attack/00.png"), preload("res://assets/sprites/hoplite/attack/01.png"),
	preload("res://assets/sprites/hoplite/attack/02.png"), preload("res://assets/sprites/hoplite/attack/03.png"),
	preload("res://assets/sprites/hoplite/attack/04.png"), preload("res://assets/sprites/hoplite/attack/05.png"),
	preload("res://assets/sprites/hoplite/attack/06.png"), preload("res://assets/sprites/hoplite/attack/07.png"),
	preload("res://assets/sprites/hoplite/attack/08.png"),
]
const HURT := [
	preload("res://assets/sprites/hoplite/hurt/00.png"), preload("res://assets/sprites/hoplite/hurt/01.png"),
	preload("res://assets/sprites/hoplite/hurt/02.png"), preload("res://assets/sprites/hoplite/hurt/03.png"),
	preload("res://assets/sprites/hoplite/hurt/04.png"),
]
const DEATH := [
	preload("res://assets/sprites/hoplite/death/00.png"), preload("res://assets/sprites/hoplite/death/01.png"),
	preload("res://assets/sprites/hoplite/death/02.png"), preload("res://assets/sprites/hoplite/death/03.png"),
	preload("res://assets/sprites/hoplite/death/04.png"), preload("res://assets/sprites/hoplite/death/05.png"),
	preload("res://assets/sprites/hoplite/death/06.png"), preload("res://assets/sprites/hoplite/death/07.png"),
	preload("res://assets/sprites/hoplite/death/08.png"),
]

@onready var sprite: Sprite2D = $Sprite2D
@onready var health_bar: ProgressBar = $HealthBar

var player: CharacterBody2D
var state := "idle"
var state_elapsed := 0.0
var attack_struck := false
var death_cleanup_started := false
var facing := -1.0

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	maximum_health = 4
	initialize_combat()
	health_bar.max_value = maximum_health
	health_bar.value = health

func _physics_process(delta: float) -> void:
	advance_combat(delta)
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	if is_defeated:
		# A morte é uma animação finita. Sem este relógio o inimigo ficava
		# eternamente preso no primeiro frame do estado "death".
		state_elapsed += delta
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 4.0 * delta)
		move_and_slide()
		_update_sprite(delta)
		if state_elapsed >= 0.64 and not death_cleanup_started:
			_finish_death()
		return
	if player == null:
		return
	var distance_x := player.global_position.x - global_position.x
	if distance_x != 0.0:
		facing = signf(distance_x)
	if state == "attack":
		state_elapsed += delta
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 10.0 * delta)
		if state_elapsed >= 0.38 and not attack_struck:
			attack_struck = true
			if absf(distance_x) < ATTACK_RANGE and absf(player.global_position.y - global_position.y) < 80.0:
				player.take_damage(3, facing)
		if state_elapsed >= ATTACK_TIME:
			state = "idle"
			state_elapsed = 0.0
	elif state == "hurt":
		state_elapsed += delta
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 8.0 * delta)
		if state_elapsed >= 0.25:
			state = "idle"
			state_elapsed = 0.0
	else:
		if absf(distance_x) <= ATTACK_RANGE:
			state = "attack"
			state_elapsed = 0.0
			attack_struck = false
		elif absf(distance_x) < 310.0:
			state = "walk"
			velocity.x = move_toward(velocity.x, facing * WALK_SPEED, WALK_SPEED * 7.0 * delta)
		else:
			state = "idle"
			velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 7.0 * delta)
		state_elapsed += delta
	move_and_slide()
	_update_sprite(delta)

func take_hit(source_direction: float, damage: int) -> void:
	if not receive_damage(damage, source_direction, 185.0):
		return
	health_bar.value = health
	if health == 0:
		state = "death"
		state_elapsed = 0.0
		defeated.emit(self)
		return
	state = "hurt"
	state_elapsed = 0.0
	sprite.modulate = Color(1.0, 0.35, 0.5)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.13)

func _update_sprite(_delta: float) -> void:
	var frames: Array = IDLE
	var cadence := 1.0
	match state:
		"walk":
			frames = WALK
			cadence = 0.68
		"attack":
			frames = ATTACK
			cadence = ATTACK_TIME
		"hurt":
			frames = HURT
			cadence = 0.25
		"death":
			frames = DEATH
			cadence = 0.64
	var frame_index := int(floor(fmod(state_elapsed, cadence) / cadence * frames.size()))
	if state == "death":
		# Morte não entra em loop: mantém o último quadro até o dissolve.
		frame_index = int(floor(clampf(state_elapsed / cadence, 0.0, 0.999) * frames.size()))
	sprite.texture = frames[clampi(frame_index, 0, frames.size() - 1)]
	sprite.flip_h = facing > 0.0

func _finish_death() -> void:
	death_cleanup_started = true
	health_bar.visible = false
	$CollisionShape2D.set_deferred("disabled", true)
	var dissolve := create_tween()
	dissolve.tween_property(sprite, "modulate:a", 0.0, 0.36)
	dissolve.tween_callback(queue_free)
