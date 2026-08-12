extends "res://godot/scripts/combat/combat_actor.gd"
class_name SteleBearer

signal slam_telegraphed

const GRAVITY := 1800.0
const WALK_SPEED := 42.0
const ENGAGEMENT_RANGE := 330.0
const SLAM_RANGE := 96.0
const SLAM_STARTUP := 0.82
const SLAM_ACTIVE := 0.14
const SLAM_RECOVERY := 0.76
const DEFEAT_MOTION_TIME := 0.7
const DEFEAT_DISSOLVE_TIME := 0.34

@onready var sprite: Sprite2D = $Sprite2D
@onready var hitbox: CombatHitbox = $AttackHitbox
@onready var tell: Node2D = $SlamTell
@onready var frame_animator = $FrameAnimator

var player: Node2D
var state := "guard"
var state_elapsed := 0.0
var facing := -1.0
var strike_emitted := false
var cue_audio: AudioStreamPlayer
var _was_staggered := false
var _defeat_started := false

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as Node2D
	maximum_health = 12
	posture_capacity = 7.0
	initialize_combat()
	cue_audio = AudioStreamPlayer.new()
	cue_audio.stream = load("res://assets/audio/stone-break.wav")
	cue_audio.volume_db = -16.0
	cue_audio.bus = &"SFX"
	add_child(cue_audio)
	tell.visible = false
	_update_facing_visuals()

func _physics_process(delta: float) -> void:
	advance_combat(delta)
	state_elapsed += delta
	# A colisão é desarmada no primeiro quadro da derrota. Aplicar gravidade
	# depois disso fazia corpo e estela atravessarem o piso durante o dissolve.
	if is_defeated:
		velocity = Vector2.ZERO
		return
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	if is_echo_staggered():
		if not _was_staggered:
			_was_staggered = true
			_change_state("broken")
		tell.visible = false
		hitbox.cancel_strike()
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 10.0 * delta)
		move_and_slide()
		return
	if _was_staggered:
		_was_staggered = false
		_change_state("guard")
	if not is_instance_valid(player):
		# A física não depende da aquisição de alvo: uma ordem de carregamento
		# diferente nunca pode deixar o Portador suspenso acima do piso.
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 5.0 * delta)
		move_and_slide()
		return
	var distance_x := player.global_position.x - global_position.x
	# O esmagamento é um compromisso espacial. Recalcular facing durante os
	# 820 ms de preparação fazia a fissura e a hitbox virarem quando o jogador
	# atravessava o corpo, invalidando a esquiva conquistada pela leitura do tell.
	if state != "slam" and absf(distance_x) > 2.0:
		facing = signf(distance_x)
	_update_facing_visuals()
	if state == "slam":
		velocity.x = 0.0
		_update_slam_telegraph()
		if state_elapsed >= SLAM_STARTUP and not strike_emitted:
			strike_emitted = true
			if DisplayServer.get_name() != "headless": cue_audio.play()
			# A estela é ancorada atrás do corpo; a fissura ritual conduz o impacto
			# para a frente. Corpo, VFX e hitbox compartilham a mesma janela, sem
			# exigir que a placa atravesse a silhueta ou ataque na direção errada.
			hitbox.begin_strike(self, 6, facing, SLAM_ACTIVE, Vector2(58.0, -30.0), &"stele_slam", PackedStringArray(["enemy", "melee", "heavy", "slam"]))
			tell.visible = false
		if state_elapsed >= SLAM_STARTUP + SLAM_ACTIVE + SLAM_RECOVERY:
			_change_state("guard")
	else:
		if absf(distance_x) <= SLAM_RANGE:
			_change_state("slam")
			strike_emitted = false
			tell.scale = Vector2(0.72, 1.0)
			tell.modulate = Color(1.0, 0.76, 0.48, 0.42)
			tell.visible = true
			slam_telegraphed.emit()
		elif absf(distance_x) < ENGAGEMENT_RANGE:
			if state != "walk":
				_change_state("walk")
			velocity.x = move_toward(velocity.x, facing * WALK_SPEED, WALK_SPEED * 4.0 * delta)
		else:
			if state != "guard":
				_change_state("guard")
			velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 5.0 * delta)
	move_and_slide()

func take_hit(source_direction: float, damage: int) -> bool:
	# `source_direction` aponta do atacante para o Portador; portanto o golpe
	# frontal viaja no sentido oposto ao vetor para o qual a Estela está voltada.
	var attacker_is_in_front := signf(source_direction) == -facing
	var resolved_damage := maxi(1, damage / 3) if attacker_is_in_front and not is_echo_staggered() else damage
	if not receive_damage(resolved_damage, source_direction, 45.0, 0.08):
		return false
	if health == 0:
		_begin_defeat()
		return true
	# O esmagamento só muda de pose quando é realmente quebrado por stagger.
	# Um hit comum ainda pisca por material, mas não mascara a fissura/timeline.
	if state != "slam":
		frame_animator.play_one_shot(&"hurt")
	sprite.modulate = Color(1.0, 0.76, 0.34) if attacker_is_in_front else Color(1.0, 0.45, 0.5)
	create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.16)
	return true

func _begin_defeat() -> void:
	if _defeat_started:
		return
	_defeat_started = true
	_change_state("defeated")
	velocity = Vector2.ZERO
	tell.visible = false
	hitbox.cancel_strike()
	$CollisionShape2D.set_deferred("disabled", true)
	begin_defeat_dissolve(
		sprite,
		Color(0.34, 0.3, 0.26, 0.0),
		DEFEAT_DISSOLVE_TIME,
		DEFEAT_MOTION_TIME,
		[$ContactShadow]
	)

func _change_state(next_state: String) -> void:
	state = next_state
	state_elapsed = 0.0
	frame_animator.set_state(StringName(next_state))

func _update_facing_visuals() -> void:
	sprite.flip_h = facing > 0.0
	# O polígono é simétrico, mas seu socket precisa acompanhar o mesmo
	# sinal usado por CombatHitbox.begin_strike.
	tell.position.x = 55.0 * facing

func _update_slam_telegraph() -> void:
	var progress := clampf(state_elapsed / SLAM_STARTUP, 0.0, 1.0)
	var eased := smoothstep(0.0, 1.0, progress)
	tell.scale.x = lerpf(0.72, 1.0, eased)
	# Duas pulsações breves dão urgência sem usar flash de tela ou uma placa
	# geométrica opaca. O último terço sustenta a fissura no pico de contraste.
	var pulse := 0.78 + sin(progress * PI * 4.0) * 0.12
	tell.modulate = Color(1.0, 0.76, 0.48, lerpf(0.42, 1.0, eased) * pulse)
