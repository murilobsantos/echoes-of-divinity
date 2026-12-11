extends "res://godot/scripts/combat/combat_actor.gd"
class_name ChainedServant

## Servo Acorrentado (GameLab, 2026-12-11) — inimigo corpo a corpo da Catedral.
## Estátua de mármore rachada presa por correntes de bronze. Anda devagar,
## arrastando as correntes, e golpeia com o braço acorrentado. Um só perfil de
## ataque: o impacto vive nos quadros da folha (o golpe cai no quadro 12,
## 0,60/1,00). Sem idle/hurt próprios — o shamble (walk) é a pose de repouso
## e o stagger é só um clarão dourado, sem trocar de clip.

signal defeated(servant: CharacterBody2D)
signal attack_telegraphed
signal attack_executed
signal attack_connected(target: Node2D, damage: int)

const GRAVITY := 1800.0
const WALK_SPEED := 42.0
const ATTACK_RANGE := 80.0
const ATTACK_DAMAGE := 3
const ATTACK_DURATION := 1.0
const ATTACK_STRIKE_TIME := 0.6
const ATTACK_TELEGRAPH_TIME := 0.3
const CHASE_RANGE := 320.0
const LEASH_DISTANCE := 160.0
const DEATH_TIME := 1.2

@onready var sprite: Sprite2D = $Sprite2D
@onready var frame_animator: ActorFrameAnimator = $FrameAnimator
@onready var attack_hitbox: CombatHitbox = $AttackHitbox
@onready var contact_shadow: Polygon2D = $ContactShadow

var player: CharacterBody2D
var state := "walk"
var state_elapsed := 0.0
var attack_struck := false
var attack_announced := false
var facing := -1.0
var _was_staggered := false
var _telegraph_chevron: Polygon2D
var _windup_audio: AudioStreamPlayer
var _strike_audio: AudioStreamPlayer
var _death_audio: AudioStreamPlayer

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	maximum_health = 6
	initialize_combat()
	attack_hitbox.connected.connect(_on_attack_hitbox_connected)
	_create_telegraph_chevron()
	_windup_audio = _create_cue("res://assets/audio/stone-step-a.wav", -8.0)
	_strike_audio = _create_cue("res://assets/audio/SwordSwoosh.wav", -6.0)
	_death_audio = _create_cue("res://assets/audio/stone-break.wav", -4.0)
	_update_sprite()

func _create_telegraph_chevron() -> void:
	_telegraph_chevron = Polygon2D.new()
	_telegraph_chevron.name = "AttackTelegraphChevron"
	_telegraph_chevron.polygon = PackedVector2Array([
		Vector2(14.0, 0.0), Vector2(-8.0, -9.0), Vector2(-8.0, 9.0),
	])
	_telegraph_chevron.color = Color(0.96, 0.72, 0.3, 0.85)
	_telegraph_chevron.z_index = 6
	_telegraph_chevron.visible = false
	add_child(_telegraph_chevron)

func _create_cue(path: String, volume_db: float) -> AudioStreamPlayer:
	var cue := AudioStreamPlayer.new()
	cue.stream = load(path)
	cue.volume_db = volume_db
	cue.bus = &"SFX"
	add_child(cue)
	return cue

func _play_cue(cue: AudioStreamPlayer) -> void:
	if DisplayServer.get_name() != "headless":
		cue.play()

func _update_telegraph_chevron() -> void:
	if state != "attack" or not attack_announced or attack_struck:
		_telegraph_chevron.visible = false
		return
	_telegraph_chevron.visible = state_elapsed < ATTACK_STRIKE_TIME
	_telegraph_chevron.position = Vector2(48.0 * facing, -40.0)
	_telegraph_chevron.scale = Vector2(facing, 1.0)
	var pulse := 0.55 + 0.35 * sin(state_elapsed * 25.0)
	_telegraph_chevron.color = Color(0.96, 0.72, 0.3, pulse)

func _begin_attack() -> void:
	state = "attack"
	state_elapsed = 0.0
	attack_struck = false
	attack_announced = false
	frame_animator.set_state(&"attack")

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
			frame_animator.set_state(&"walk")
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
		state_elapsed += delta
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 5.0 * delta)
		move_and_slide()
		_update_sprite()
		return
	if state == "stagger_recover":
		state_elapsed += delta
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 10.0 * delta)
		move_and_slide()
		_update_sprite()
		if state_elapsed >= 0.22:
			state = "walk"
			state_elapsed = 0.0
		return
	if player == null:
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 5.0 * delta)
		move_and_slide()
		_update_sprite()
		return
	var distance_x := player.global_position.x - global_position.x
	if state != "attack" and absf(distance_x) > 1.0:
		facing = signf(distance_x)
	if state == "attack":
		state_elapsed += delta
		_update_telegraph_chevron()
		if state_elapsed >= ATTACK_TELEGRAPH_TIME and not attack_announced:
			attack_announced = true
			attack_telegraphed.emit()
			_play_cue(_windup_audio)
		if state_elapsed >= ATTACK_STRIKE_TIME and not attack_struck:
			attack_struck = true
			attack_hitbox.begin_strike(self, ATTACK_DAMAGE, facing, 0.12, Vector2(56.0, -34.0), &"servant_chain", PackedStringArray(["enemy", "melee", "chain"]))
			_spawn_dust(global_position + Vector2(facing * 56.0, -8.0), 8)
			_play_cue(_strike_audio)
			attack_executed.emit()
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 9.0 * delta)
		if state_elapsed >= ATTACK_DURATION:
			state = "walk"
			state_elapsed = 0.0
			frame_animator.set_state(&"walk")
	else:
		if absf(distance_x) <= ATTACK_RANGE:
			_begin_attack()
		elif absf(distance_x) < CHASE_RANGE:
			state = "walk"
			velocity.x = move_toward(velocity.x, facing * WALK_SPEED, WALK_SPEED * 4.0 * delta)
		else:
			state = "walk"
			velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 5.0 * delta)
		state_elapsed += delta
	move_and_slide()
	_update_sprite()

func _on_attack_hitbox_connected(target: Node2D, damage: int) -> void:
	attack_connected.emit(target, damage)

func take_hit(source_direction: float, damage: int) -> bool:
	if not receive_damage(damage, source_direction, 90.0):
		return false
	if health == 0:
		state = "defeated"
		state_elapsed = 0.0
		attack_hitbox.cancel_strike()
		_telegraph_chevron.visible = false
		collision_layer = 0
		# Morte por quadros: o desmoronamento vive na folha — o último
		# quadro é o monte de entulho, e ele fica na sala.
		frame_animator.set_state(&"death")
		_play_cue(_death_audio)
		defeated.emit(self)
		return true
	sprite.modulate = Color(0.72, 1.0, 0.98)
	var flash := create_tween()
	flash.tween_property(sprite, "modulate", Color.WHITE, 0.16)
	return true

func _spawn_dust(origin_global: Vector2, count: int) -> void:
	var parent := get_parent()
	if parent == null:
		return
	var origin: Vector2 = parent.to_local(origin_global)
	for i in range(count):
		var mote := Polygon2D.new()
		mote.name = "ImpactDust_%d" % i
		var size := randf_range(0.8, 1.8)
		mote.polygon = PackedVector2Array([
			Vector2(-size, 0.0), Vector2(0.0, -size),
			Vector2(size, 0.0), Vector2(0.0, size),
		])
		mote.color = Color(0.62, 0.62, 0.60, randf_range(0.5, 0.85)) if i % 3 else Color(0.85, 0.68, 0.35, randf_range(0.5, 0.8))
		mote.position = origin + Vector2(randf_range(-14.0, 14.0), randf_range(-6.0, 2.0))
		mote.z_index = 5
		parent.add_child(mote)
		var drift := Vector2(randf_range(-46.0, 46.0) + facing * 26.0, randf_range(-26.0, -6.0))
		var tween := mote.create_tween().set_parallel(true)
		tween.tween_property(mote, "position", mote.position + drift, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(mote, "modulate:a", 0.0, 0.42)
		tween.chain().tween_callback(mote.queue_free)

func _update_sprite() -> void:
	var base_position := Vector2(0.0, -35.0)
	sprite.flip_h = facing < 0.0
	match state:
		"walk":
			sprite.rotation = sin(state_elapsed * 9.0) * 0.02
			sprite.position = base_position + Vector2(0.0, sin(state_elapsed * 9.0) * 1.5)
		_:
			sprite.rotation = 0.0
			sprite.position = base_position
	if state != "attack":
		_telegraph_chevron.visible = false
