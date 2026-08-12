extends "res://godot/scripts/combat/combat_actor.gd"
class_name MarbleHarpy

signal dive_telegraphed

const CRUISE_SPEED := 115.0
const ENGAGEMENT_RANGE := 360.0
const DIVE_SPEED := 390.0
const DIVE_STARTUP := 0.48
const DIVE_TIME := 0.44
const DIVE_TRAVEL_DISTANCE := DIVE_SPEED * DIVE_TIME
const RECOVERY := 0.72
const STAGGER_RECOVERY := 0.52
const MAX_DEFEAT_FALL_TIME := 0.9

@onready var sprite: Sprite2D = $Sprite2D
@onready var hitbox: CombatHitbox = $AttackHitbox
@onready var tell: Line2D = $DiveTell
@onready var frame_animator = $FrameAnimator

var player: Node2D
var origin := Vector2.ZERO
var state := "hover"
var state_elapsed := 0.0
var facing := -1.0
var dive_direction := Vector2.DOWN
var cue_audio: AudioStreamPlayer
var _was_staggered := false
var _defeat_elapsed := 0.0
var _dissolve_started := false

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as Node2D
	origin = global_position
	maximum_health = 7
	posture_capacity = 3.0
	initialize_combat()
	cue_audio = AudioStreamPlayer.new()
	cue_audio.stream = load("res://assets/audio/echo-freedom.wav")
	cue_audio.volume_db = -15.0
	cue_audio.bus = &"SFX"
	add_child(cue_audio)
	tell.visible = false

func _physics_process(delta: float) -> void:
	advance_combat(delta)
	state_elapsed += delta
	if is_defeated:
		if _dissolve_started:
			velocity = Vector2.ZERO
			return
		_defeat_elapsed += delta
		velocity.y = move_toward(velocity.y, 340.0, 900.0 * delta)
		move_and_slide()
		if is_on_floor() or _defeat_elapsed >= MAX_DEFEAT_FALL_TIME:
			_start_defeat_dissolve()
		return
	if is_echo_staggered():
		if not _was_staggered:
			_was_staggered = true
			_change_state("stagger")
			tell.visible = false
			hitbox.cancel_strike()
		velocity = velocity.move_toward(Vector2.ZERO, 700.0 * delta)
		move_and_slide()
		return
	if _was_staggered:
		_was_staggered = false
		_change_state("stagger_recover")
	if not is_instance_valid(player):
		return
	var to_player := player.global_position - global_position
	# Tell e mergulho compartilham a mesma decisão espacial. A trajetória já
	# era travada, mas o corpo continuava virando para seguir o jogador e mentia
	# sobre o lado comprometido.
	if state not in ["tell", "dive"] and absf(to_player.x) > 2.0:
		facing = signf(to_player.x)
	sprite.flip_h = facing > 0.0
	match state:
		"hover":
			var hover_target := origin + Vector2(sin(Time.get_ticks_msec() * 0.0018) * 46.0, sin(Time.get_ticks_msec() * 0.0032) * 12.0)
			velocity = global_position.direction_to(hover_target) * minf(CRUISE_SPEED, global_position.distance_to(hover_target) * 3.0)
			if to_player.length() < ENGAGEMENT_RANGE and state_elapsed >= 1.0:
				_change_state("tell")
				dive_direction = (player.global_position + Vector2(0, -28) - global_position).normalized()
				tell.points = PackedVector2Array([Vector2.ZERO, dive_direction * DIVE_TRAVEL_DISTANCE])
				tell.visible = true
				if DisplayServer.get_name() != "headless": cue_audio.play()
				dive_telegraphed.emit()
		"tell":
			velocity = velocity.move_toward(Vector2.ZERO, 600.0 * delta)
			tell.modulate.a = 0.35 + 0.65 * clampf(state_elapsed / DIVE_STARTUP, 0.0, 1.0)
			if state_elapsed >= DIVE_STARTUP:
				_change_state("dive")
				tell.visible = false
				# A hurtbox acompanha o corpo, inclusive em mergulho quase vertical;
				# o antigo deslocamento horizontal fixo podia errar o Vaso atravessado.
				hitbox.begin_strike(self, 4, facing, DIVE_TIME, Vector2(0.0, -30.0), &"harpy_dive", PackedStringArray(["enemy", "contact", "air", "dive"]))
		"dive":
			velocity = dive_direction * DIVE_SPEED
			if state_elapsed >= DIVE_TIME:
				_change_state("recover")
		"recover":
			velocity = global_position.direction_to(origin) * CRUISE_SPEED
			if state_elapsed >= RECOVERY:
				_change_state("hover")
		"stagger_recover":
			velocity = global_position.direction_to(origin) * CRUISE_SPEED
			if state_elapsed >= STAGGER_RECOVERY:
				_change_state("hover")
	move_and_slide()

func take_hit(source_direction: float, damage: int) -> bool:
	if not receive_damage(damage, source_direction, 70.0, 0.06):
		return false
	if health == 0:
		_begin_defeat()
		return true
	# Startup e mergulho são comprometidos. O flash confirma dano sem substituir
	# a silhueta que informa a janela física; stagger continua cancelando ambos.
	if state not in ["tell", "dive"]:
		frame_animator.play_one_shot(&"hurt")
	sprite.modulate = Color(0.55, 0.94, 1.0)
	create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.13)
	return true

func _begin_defeat() -> void:
	_change_state("defeated")
	_defeat_elapsed = 0.0
	tell.visible = false
	hitbox.cancel_strike()
	# Ainda colide com o mundo durante a queda, mas deixa de bloquear o Vaso.
	collision_layer = 0

func _start_defeat_dissolve() -> void:
	_dissolve_started = true
	velocity = Vector2.ZERO
	collision_mask = 0
	$CollisionShape2D.set_deferred("disabled", true)
	begin_defeat_dissolve(
		sprite,
		Color(0.42, 0.48, 0.52, 0.0),
		0.38
	)

func _change_state(next_state: String) -> void:
	state = next_state
	state_elapsed = 0.0
	frame_animator.set_state(StringName(next_state))
