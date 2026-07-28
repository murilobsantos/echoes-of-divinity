extends "res://godot/scripts/combat/combat_actor.gd"
class_name MarbleSentinel

signal defeated(sentinel: CharacterBody2D)
signal attack_telegraphed
signal attack_landed

const GRAVITY := 1800.0
const WALK_SPEED := 54.0
const ATTACK_RANGE := 92.0
const ATTACK_TIME := 1.05
const CELL_SIZE := Vector2(100.0, 100.0)

@onready var sprite: Sprite2D = $Sprite2D
@onready var attack_hitbox: CombatHitbox = $AttackHitbox

var player: CharacterBody2D
var state := "idle"
var state_elapsed := 0.0
var attack_struck := false
var attack_announced := false
var facing := -1.0

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	maximum_health = 14
	initialize_combat()
	sprite.region_enabled = true
	_update_sprite()

func _physics_process(delta: float) -> void:
	advance_combat(delta)
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	if is_defeated:
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 5.0 * delta)
		move_and_slide()
		return
	if player == null:
		return
	var distance_x := player.global_position.x - global_position.x
	if absf(distance_x) > 1.0:
		facing = signf(distance_x)
	if state == "attack":
		state_elapsed += delta
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 9.0 * delta)
		if state_elapsed >= 0.32 and not attack_announced:
			attack_announced = true
			attack_telegraphed.emit()
		# O soco existe no fim da preparação, não no primeiro quadro.
		if state_elapsed >= 0.66 and not attack_struck:
			attack_struck = true
			attack_landed.emit()
			attack_hitbox.begin_strike(self, 4, facing, 0.12, Vector2(56.0, -34.0))
		if state_elapsed >= ATTACK_TIME:
			state = "idle"
			state_elapsed = 0.0
	else:
		if absf(distance_x) <= ATTACK_RANGE:
			state = "attack"
			state_elapsed = 0.0
			attack_struck = false
			attack_announced = false
		elif absf(distance_x) < 380.0:
			state = "walk"
			velocity.x = move_toward(velocity.x, facing * WALK_SPEED, WALK_SPEED * 4.0 * delta)
		else:
			state = "idle"
			velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 5.0 * delta)
		state_elapsed += delta
	move_and_slide()
	_update_sprite()

func take_hit(source_direction: float, damage: int) -> void:
	if not receive_damage(damage, source_direction, 118.0):
		return
	sprite.modulate = Color(0.72, 1.0, 0.98)
	var flash := create_tween()
	flash.tween_property(sprite, "modulate", Color.WHITE, 0.16)
	if health == 0:
		state = "defeated"
		$CollisionShape2D.set_deferred("disabled", true)
		attack_hitbox.monitoring = false
		var dissolve := create_tween()
		dissolve.tween_property(sprite, "modulate:a", 0.0, 0.8)
		dissolve.tween_callback(queue_free)
		defeated.emit(self)

func _update_sprite() -> void:
	var row := 0
	var frames := 4
	var cadence := 1.2
	match state:
		"walk":
			row = 1
			frames = 8
			cadence = 1.05
		"attack":
			row = 2
			frames = 10
			cadence = ATTACK_TIME
	var frame := int(floor(fmod(state_elapsed, cadence) / cadence * frames))
	sprite.region_rect = Rect2(Vector2(frame * CELL_SIZE.x, row * CELL_SIZE.y), CELL_SIZE)
	# A folha fonte encara a direita; só espelhar para o alvo que está à esquerda.
	sprite.flip_h = facing < 0.0
