extends "res://godot/scripts/combat/combat_actor.gd"
class_name BronzeArcher

## Arqueiro de Bronze (GameLab, 2026-12-11) — inimigo à distância da Catedral.
## Armadura de bronze e ouro, arco curvo, aljava nas costas. Mantém distância:
## atira quando o Vaso está no alcance, recua quando ele chega perto demais.
## O disparo vive nos quadros da folha (a flecha sai no quadro 11, 0,55/1,00).
## Sem idle/hurt próprios — o walk é a pose de repouso e o stagger é só um
## clarão dourado, sem trocar de clip.

signal defeated(archer: CharacterBody2D)
signal shot_fired

const GRAVITY := 1800.0
const WALK_SPEED := 60.0
const ENGAGEMENT_RANGE := 320.0
const RETREAT_RANGE := 70.0
const PREFERRED_RANGE := 150.0
const AIM_TIME := 0.55
const ATTACK_DURATION := 1.0
const RECOVER_TIME := 0.3
const ARROW_SPEED := 320.0
const ARROW_DAMAGE := 2

const ArrowScript := preload("res://godot/scripts/archer_arrow.gd")

@onready var sprite: Sprite2D = $Sprite2D
@onready var frame_animator: ActorFrameAnimator = $FrameAnimator
@onready var contact_shadow: Polygon2D = $ContactShadow

var player: CharacterBody2D
var state := "walk"
var state_elapsed := 0.0
var shot_released := false
var facing := -1.0
var _was_staggered := false
var _telegraph_chevron: Polygon2D
var _draw_audio: AudioStreamPlayer
var _shoot_audio: AudioStreamPlayer
var _death_audio: AudioStreamPlayer

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	maximum_health = 4
	initialize_combat()
	_create_telegraph_chevron()
	_draw_audio = _create_cue("res://assets/audio/stone-step-a.wav", -10.0)
	_shoot_audio = _create_cue("res://assets/audio/SwordSwoosh.wav", -8.0)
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

func _begin_aim() -> void:
	state = "aim"
	state_elapsed = 0.0
	shot_released = false
	frame_animator.set_state(&"attack")
	_telegraph_chevron.visible = true
	_play_cue(_draw_audio)

func _release_arrow() -> void:
	if player == null:
		return
	var arrow := Area2D.new()
	arrow.name = "Arrow"
	arrow.collision_layer = 0
	arrow.collision_mask = 1
	arrow.set_script(ArrowScript)
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(16.0, 4.0)
	shape_node.shape = shape
	arrow.add_child(shape_node)
	var head := Polygon2D.new()
	head.name = "ArrowHead"
	# Flecha desenhada no eixo +X (ponta à direita); gira para a direção do tiro.
	head.polygon = PackedVector2Array([
		Vector2(10.0, 0.0), Vector2(2.0, -3.0), Vector2(-8.0, -2.0),
		Vector2(-8.0, 2.0), Vector2(2.0, 3.0),
	])
	head.color = Color(0.85, 0.68, 0.35)
	arrow.add_child(head)
	get_parent().add_child(arrow)
	var origin := global_position + Vector2(30.0 * facing, -50.0)
	arrow.global_position = origin
	var target: Vector2 = player.global_position + Vector2(0.0, -35.0)
	var dir := (target - origin).normalized()
	arrow.direction = dir
	arrow.rotation = dir.angle()
	arrow.speed = ARROW_SPEED
	arrow.damage = ARROW_DAMAGE
	_play_cue(_shoot_audio)
	shot_fired.emit()

func _physics_process(delta: float) -> void:
	advance_combat(delta)
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	if is_echo_staggered() and not is_defeated:
		if not _was_staggered:
			_was_staggered = true
			state = "stagger"
			state_elapsed = 0.0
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
	var distance := absf(distance_x)
	if state != "aim" and distance > 1.0:
		facing = signf(distance_x)
	if state == "aim":
		state_elapsed += delta
		_telegraph_chevron.visible = state_elapsed < AIM_TIME
		_telegraph_chevron.position = Vector2(40.0 * facing, -50.0)
		_telegraph_chevron.scale = Vector2(facing, 1.0)
		var pulse := 0.55 + 0.35 * sin(state_elapsed * 25.0)
		_telegraph_chevron.color = Color(0.96, 0.72, 0.3, pulse)
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 9.0 * delta)
		if state_elapsed >= AIM_TIME and not shot_released:
			shot_released = true
			_release_arrow()
		if state_elapsed >= ATTACK_DURATION:
			state = "recover"
			state_elapsed = 0.0
			_telegraph_chevron.visible = false
			frame_animator.set_state(&"walk")
	elif state == "recover":
		state_elapsed += delta
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 9.0 * delta)
		if state_elapsed >= RECOVER_TIME:
			state = "walk"
			state_elapsed = 0.0
	else:
		if distance <= ENGAGEMENT_RANGE and distance > RETREAT_RANGE:
			_begin_aim()
		elif distance <= RETREAT_RANGE:
			# Perto demais: recua para manter a distância preferida.
			state = "walk"
			velocity.x = move_toward(velocity.x, -facing * WALK_SPEED, WALK_SPEED * 4.0 * delta)
		elif distance < ENGAGEMENT_RANGE + 60.0:
			state = "walk"
			velocity.x = move_toward(velocity.x, facing * WALK_SPEED, WALK_SPEED * 4.0 * delta)
		else:
			state = "walk"
			velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 5.0 * delta)
		state_elapsed += delta
	move_and_slide()
	_update_sprite()

func take_hit(source_direction: float, damage: int) -> bool:
	if not receive_damage(damage, source_direction, 90.0):
		return false
	if health == 0:
		state = "defeated"
		state_elapsed = 0.0
		_telegraph_chevron.visible = false
		collision_layer = 0
		frame_animator.set_state(&"death")
		_play_cue(_death_audio)
		defeated.emit(self)
		return true
	sprite.modulate = Color(0.72, 1.0, 0.98)
	var flash := create_tween()
	flash.tween_property(sprite, "modulate", Color.WHITE, 0.16)
	return true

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
	if state != "aim":
		_telegraph_chevron.visible = false
