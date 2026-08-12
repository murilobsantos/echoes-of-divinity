extends "res://godot/scripts/combat/combat_actor.gd"
class_name MarbleSentinel

signal defeated(sentinel: CharacterBody2D)
signal attack_telegraphed
signal attack_executed
signal attack_connected(target: Node2D, damage: int)

const GRAVITY := 1800.0
const WALK_SPEED := 54.0
const ATTACK_RANGE := 92.0
const ATTACK_TIME := 1.05
const DEFEAT_DISSOLVE_TIME := 0.8
const CELL_SIZE := Vector2(100.0, 100.0)

@onready var sprite: Sprite2D = $Sprite2D
@onready var attack_hitbox: CombatHitbox = $AttackHitbox
@onready var contact_shadow: Polygon2D = $ContactShadow

var player: CharacterBody2D
var state := "idle"
var state_elapsed := 0.0
var attack_struck := false
var attack_announced := false
var facing := -1.0
var _was_staggered := false

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	maximum_health = 14
	initialize_combat()
	sprite.region_enabled = true
	attack_hitbox.connected.connect(_on_attack_hitbox_connected)
	_update_sprite()

func _physics_process(delta: float) -> void:
	advance_combat(delta)
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	if is_echo_staggered() and not is_defeated:
		if not _was_staggered:
			_was_staggered = true
			state = "stagger"
			state_elapsed = 0.0
			attack_struck = true
			attack_hitbox.cancel_strike()
			sprite.modulate = Color(0.96, 0.72, 0.3)
			create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.3)
		state_elapsed += delta
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 12.0 * delta)
		move_and_slide()
		_update_sprite()
		return
	if _was_staggered:
		_was_staggered = false
		state = "stagger_recover"
		state_elapsed = 0.0
	if is_defeated:
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 5.0 * delta)
		move_and_slide()
		return
	if state == "stagger_recover":
		state_elapsed += delta
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 10.0 * delta)
		move_and_slide()
		_update_sprite()
		if state_elapsed >= 0.22:
			state = "idle"
			state_elapsed = 0.0
		return
	if player == null:
		# A Sentinela deve aterrissar mesmo antes da aquisição do Vaso; depender do
		# alvo para executar física recriava inimigos suspensos no primeiro frame.
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 5.0 * delta)
		move_and_slide()
		_update_sprite()
		return
	var distance_x := player.global_position.x - global_position.x
	# O soco compromete o lado ao entrar em ataque. Corpo e hitbox não podem
	# virar durante a antecipação só porque o Vaso atravessou a silhueta.
	if state != "attack" and absf(distance_x) > 1.0:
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
			attack_hitbox.begin_strike(self, 4, facing, 0.12, Vector2(56.0, -34.0), &"sentinel_fist", PackedStringArray(["enemy", "melee", "heavy", "fist"]))
			attack_executed.emit()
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

func _on_attack_hitbox_connected(target: Node2D, damage: int) -> void:
	attack_connected.emit(target, damage)

func take_hit(source_direction: float, damage: int) -> bool:
	if not receive_damage(damage, source_direction, 118.0):
		return false
	if health == 0:
		state = "defeated"
		attack_hitbox.cancel_strike()
		# Preserva a máscara contra o cenário para uma queda honesta, mas retira
		# a camada corporal que bloquearia o jogador durante a dissipação.
		collision_layer = 0
		begin_defeat_dissolve(
			sprite,
			Color(0.48, 0.62, 0.66, 0.0),
			DEFEAT_DISSOLVE_TIME,
			0.0,
			[contact_shadow]
		)
		defeated.emit(self)
		return true
	sprite.modulate = Color(0.72, 1.0, 0.98)
	var flash := create_tween()
	flash.tween_property(sprite, "modulate", Color.WHITE, 0.16)
	return true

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
