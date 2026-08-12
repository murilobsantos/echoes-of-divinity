extends "res://godot/scripts/combat/combat_actor.gd"
class_name BlindOracle

signal attack_telegraphed

# A ameaça precisa entrar no enquadramento antes de iniciar a profecia. Com o
# viewport de 640 px e look-ahead de 72 px, 360 px preservam uma margem visual
# para ler corpo, sigilo e direção antes do disparo.
const ENGAGEMENT_RANGE := 360.0
const FORETELL_TIME := 0.72
const RECOVERY_TIME := 0.8
const DEFEAT_MOTION_TIME := 0.72
const DEFEAT_DISSOLVE_TIME := 0.34
const ProjectileScript := preload("res://godot/scripts/enemies/oracle_prophecy.gd")
const MEMORY_SIGIL := preload("res://assets/ui/echo-memory-sigil-v1.png")

@onready var sprite: Sprite2D = $Sprite2D
@onready var sigil: Line2D = $ForetellSigil
@onready var frame_animator = $FrameAnimator

var player: Node2D
var state := "watch"
var state_elapsed := 0.0
var facing := -1.0
var prophecy_direction := Vector2.LEFT
var cue_audio: AudioStreamPlayer
var _was_staggered := false
var _defeat_started := false

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as Node2D
	maximum_health = 6
	posture_capacity = 3.0
	initialize_combat()
	cue_audio = _create_cue("res://assets/audio/echo-memory.wav", -13.0)
	sigil.visible = false

func _physics_process(delta: float) -> void:
	advance_combat(delta)
	state_elapsed += delta
	if is_defeated:
		return
	if is_echo_staggered():
		if not _was_staggered:
			_was_staggered = true
			_change_state("stagger")
			sigil.visible = false
		return
	if _was_staggered:
		_was_staggered = false
		_change_state("watch")
	if not is_instance_valid(player):
		return
	var delta_to_player := player.global_position - global_position
	# A profecia é uma decisão espacial, não um laser de rastreamento. Corpo,
	# sigilo, origem e projétil mantêm o lado escolhido no início do telegraph.
	if state != "foretell" and absf(delta_to_player.x) > 2.0:
		facing = signf(delta_to_player.x)
	sprite.flip_h = facing > 0.0
	match state:
		"watch":
			if delta_to_player.length() <= ENGAGEMENT_RANGE and state_elapsed >= 0.35:
				_begin_foretell(player.global_position)
		"foretell":
			_update_sigil(prophecy_direction)
			if state_elapsed >= FORETELL_TIME:
				_release_prophecy()
		"recover":
			if state_elapsed >= RECOVERY_TIME:
				_change_state("watch")
	# A presença ritual vem dos quadros corporais. Mover o Sprite sem mover
	# collider/sombra fazia os pés respirarem acima do chão e recriava a falha de
	# flutuação já removida das salas.

func _begin_foretell(target_position: Vector2) -> void:
	_change_state("foretell")
	var aim_vector := target_position - _prophecy_origin()
	prophecy_direction = aim_vector.normalized() if aim_vector.length_squared() > 0.001 else Vector2(facing, 0.0)
	sigil.visible = true
	_play_cue()
	attack_telegraphed.emit()

func _prophecy_origin() -> Vector2:
	return global_position + Vector2(24.0 * facing, -55.0)

func _create_cue(path: String, volume: float) -> AudioStreamPlayer:
	var cue := AudioStreamPlayer.new()
	cue.stream = load(path)
	cue.volume_db = volume
	cue.bus = &"SFX"
	add_child(cue)
	return cue

func _play_cue() -> void:
	if DisplayServer.get_name() != "headless":
		cue_audio.play()

func _update_sigil(delta_to_player: Vector2) -> void:
	var progress := clampf(state_elapsed / FORETELL_TIME, 0.0, 1.0)
	# A linha é autorada no eixo local esquerdo (0 -> -92). Aplicar o ângulo
	# absoluto do alvo a fazia apontar 180° para longe enquanto o projétil seguia
	# na direção correta. Alinhar eixos mantém arte e física na mesma promessa.
	var authored_axis: Vector2 = sigil.points[-1] - sigil.points[0]
	if authored_axis.length_squared() > 0.001 and delta_to_player.length_squared() > 0.001:
		sigil.rotation = delta_to_player.angle() - authored_axis.angle()
	sigil.scale = Vector2.ONE * (0.55 + progress * 0.65)
	sigil.modulate.a = 0.28 + progress * 0.72

func _release_prophecy() -> void:
	var projectile := Area2D.new()
	projectile.name = "Prophecy"
	projectile.collision_layer = 0
	projectile.collision_mask = 1
	projectile.set_script(ProjectileScript)
	var shape_node := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 10.0
	shape_node.shape = shape
	projectile.add_child(shape_node)
	var memory_eye := Sprite2D.new()
	memory_eye.name = "MemoryEye"
	memory_eye.texture = MEMORY_SIGIL
	memory_eye.scale = Vector2.ONE * 0.25
	memory_eye.modulate = Color(0.82, 0.72, 1.0, 0.94)
	memory_eye.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	projectile.add_child(memory_eye)
	get_parent().add_child(projectile)
	projectile.global_position = _prophecy_origin()
	projectile.direction = prophecy_direction
	sigil.visible = false
	_change_state("recover")

func take_hit(source_direction: float, damage: int) -> bool:
	if not receive_damage(damage, source_direction, 90.0, 0.08):
		return false
	if health == 0:
		_begin_defeat()
		return true
	# A profecia já lançada é um compromisso físico: trocar o corpo para `hurt`
	# sem cancelar o disparo faria a apresentação mentir. Dano comum mantém a
	# pose e o flash; somente stagger de Eco interrompe a intenção.
	if state != "foretell":
		frame_animator.play_one_shot(&"hurt")
	sprite.modulate = Color(0.84, 0.66, 1.0)
	var flash := create_tween()
	flash.tween_property(sprite, "modulate", Color.WHITE, 0.14)
	return true

func _begin_defeat() -> void:
	if _defeat_started:
		return
	_defeat_started = true
	_change_state("defeated")
	velocity = Vector2.ZERO
	sigil.visible = false
	$CollisionShape2D.set_deferred("disabled", true)
	# O colapso corporal precisa terminar opaco. Dissolver desde o primeiro
	# quadro apagava a atuação e fazia a morte parecer uma remoção de protótipo.
	begin_defeat_dissolve(
		sprite,
		Color(0.34, 0.27, 0.42, 0.0),
		DEFEAT_DISSOLVE_TIME,
		DEFEAT_MOTION_TIME,
		[$ContactShadow]
	)

func _change_state(next_state: String) -> void:
	state = next_state
	state_elapsed = 0.0
	frame_animator.set_state(StringName(next_state))
