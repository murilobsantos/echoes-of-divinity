extends "res://godot/scripts/combat/combat_actor.gd"
class_name MarbleSentinel

signal defeated(sentinel: CharacterBody2D)
signal attack_telegraphed
signal attack_executed
signal attack_connected(target: Node2D, damage: int)
signal roared

const GRAVITY := 1800.0
const WALK_SPEED := 54.0
const ATTACK_RANGE := 92.0
const ATTACK_DAMAGE := 4
const ROAR_TIME := 1.2
const DEATH_TIME := 1.2
const SWEEP_POINT_BLANK := 48.0
## Perfis de ataque (animacoes/pixellab): os quadros PixelLab carregam a
## pose — inclinação, recuo e avanço vivem na folha, não mais em código.
## O relógio físico de cada perfil casa com o quadro de impacto da folha:
## em todos os três o golpe cai no quadro 5 (0,66/1,05; 0,85/1,35; 0,42/0,75).
## Dano 4 em todos: as variantes diferem em tempo e leitura, não em números,
## para não reequilibrar a luta que o teste e a sala já conhecem.
const ATTACK_PROFILES := {
	"attack_overhead": {"duration": 1.05, "strike_time": 0.66, "telegraph_time": 0.32, "lunge_speed": 150.0, "lunge_end": 0.78},
	"attack_slam": {"duration": 1.35, "strike_time": 0.85, "telegraph_time": 0.32, "lunge_speed": 0.0, "lunge_end": 0.85},
	"attack_sweep": {"duration": 0.75, "strike_time": 0.42, "telegraph_time": 0.18, "lunge_speed": 120.0, "lunge_end": 0.52},
}

@onready var sprite: Sprite2D = $Sprite2D
@onready var frame_animator: ActorFrameAnimator = $FrameAnimator
@onready var attack_hitbox: CombatHitbox = $AttackHitbox
@onready var contact_shadow: Polygon2D = $ContactShadow

var player: CharacterBody2D
var state := "idle"
var state_elapsed := 0.0
var attack_struck := false
var attack_announced := false
var facing := -1.0
var attack_kind := "attack_overhead"
var attack_count := 0
var has_roared := false
var _was_staggered := false
var _telegraph_chevron: Polygon2D
var _windup_audio: AudioStreamPlayer
var _strike_audio: AudioStreamPlayer
var _death_audio: AudioStreamPlayer

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	maximum_health = 14
	initialize_combat()
	attack_hitbox.connected.connect(_on_attack_hitbox_connected)
	_create_telegraph_chevron()
	_windup_audio = _create_cue("res://assets/audio/stone-step-a.wav", -8.0)
	_strike_audio = _create_cue("res://assets/audio/SwordSwoosh.wav", -6.0)
	_death_audio = _create_cue("res://assets/audio/stone-break.wav", -4.0)
	_update_sprite()

func _attack_profile() -> Dictionary:
	return ATTACK_PROFILES.get(attack_kind, ATTACK_PROFILES["attack_overhead"])

## Rugido de abertura (animacoes/pixellab): a sala dispara quando o Vaso
## entra na arena pela primeira vez, antes de qualquer ataque. Não é IA —
## o rugido nunca dispara sozinho aqui, para o contrato de teste da
## Sentinela continuar dirigindo o ataque sem interferência.
func play_roar() -> bool:
	if has_roared or is_defeated or state == "roar":
		return false
	has_roared = true
	state = "roar"
	state_elapsed = 0.0
	attack_hitbox.cancel_strike()
	frame_animator.set_state(&"roar")
	roared.emit()
	_play_cue(_windup_audio)
	return true

## Chevron dourado de antecipação (Fase 2/assets): o soco já tinha windup
## nos quadros da folha, mas sem cor de aviso. O chevron acende entre o
## anúncio do telegraph e o impacto e apaga no golpe.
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
	var profile: Dictionary = _attack_profile()
	if state != "attack" or not attack_announced or attack_struck:
		_telegraph_chevron.visible = false
		return
	_telegraph_chevron.visible = state_elapsed < float(profile["strike_time"])
	_telegraph_chevron.position = Vector2(48.0 * facing, -74.0)
	_telegraph_chevron.scale = Vector2(facing, 1.0)
	var pulse := 0.55 + 0.35 * sin(state_elapsed * 25.0)
	_telegraph_chevron.color = Color(0.96, 0.72, 0.3, pulse)

func _pick_attack_kind(distance_x: float) -> String:
	if absf(distance_x) <= SWEEP_POINT_BLANK:
		return "attack_sweep"
	attack_count += 1
	return "attack_overhead" if attack_count % 2 == 1 else "attack_slam"

func _begin_attack(distance_x: float) -> void:
	attack_kind = _pick_attack_kind(distance_x)
	state = "attack"
	state_elapsed = 0.0
	attack_struck = false
	attack_announced = false
	frame_animator.set_state(StringName(attack_kind))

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
			frame_animator.set_state(&"guard")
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
			state = "idle"
			state_elapsed = 0.0
		return
	if state == "roar":
		state_elapsed += delta
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 10.0 * delta)
		move_and_slide()
		_update_sprite()
		if state_elapsed >= ROAR_TIME:
			state = "idle"
			state_elapsed = 0.0
			frame_animator.set_state(&"guard")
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
		var profile: Dictionary = _attack_profile()
		var strike_time: float = float(profile["strike_time"])
		var telegraph_time: float = float(profile["telegraph_time"])
		var duration: float = float(profile["duration"])
		state_elapsed += delta
		_update_telegraph_chevron()
		if state_elapsed >= telegraph_time and not attack_announced:
			attack_announced = true
			attack_telegraphed.emit()
			_play_cue(_windup_audio)
		# O golpe existe no fim da preparação, não no primeiro quadro.
		if state_elapsed >= strike_time and not attack_struck:
			attack_struck = true
			attack_hitbox.begin_strike(self, ATTACK_DAMAGE, facing, 0.12, Vector2(56.0, -34.0), &"sentinel_fist", PackedStringArray(["enemy", "melee", "heavy", "fist"]))
			if attack_kind == "attack_slam":
				_spawn_dust(global_position + Vector2(facing * 20.0, -4.0), 14)
			elif attack_kind == "attack_sweep":
				_spawn_dust(global_position + Vector2(facing * 56.0, -8.0), 4)
			else:
				_spawn_dust(global_position + Vector2(facing * 56.0, -8.0), 8)
			_play_cue(_strike_audio)
			attack_executed.emit()
		# Pedra não desliza: o passo pesado só existe na janela do golpe.
		# O esmagamento não avança — o impacto é aos pés, não à frente.
		var lunge_speed: float = float(profile["lunge_speed"])
		var lunge_end: float = float(profile["lunge_end"])
		if state_elapsed >= strike_time and state_elapsed < lunge_end:
			velocity.x = facing * lunge_speed
		else:
			velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 9.0 * delta)
		if state_elapsed >= duration:
			state = "idle"
			state_elapsed = 0.0
			frame_animator.set_state(&"guard")
	else:
		if absf(distance_x) <= ATTACK_RANGE:
			_begin_attack(distance_x)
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
		state_elapsed = 0.0
		attack_hitbox.cancel_strike()
		_telegraph_chevron.visible = false
		# Preserva a máscara contra o cenário para uma queda honesta, mas retira
		# a camada corporal que bloquearia o jogador durante a dissipação.
		collision_layer = 0
		# Morte por quadros (animacoes/pixellab): o desmoronamento vive na
		# folha — o corpo não dissolve mais nem some; o último quadro é o
		# entulho, e ele fica na arena. O portão continua abrindo pelo sinal.
		frame_animator.set_state(&"death")
		_play_cue(_death_audio)
		defeated.emit(self)
		return true
	sprite.modulate = Color(0.72, 1.0, 0.98)
	var flash := create_tween()
	flash.tween_property(sprite, "modulate", Color.WHITE, 0.16)
	return true

## Poeira de mármore no impacto: mesma gramática dos motes da Nave, em
## rajada curta, sem tocar em colisão.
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

## Pose por código agora é só o que a folha não carrega: balanço leve de
## marcha e imobilidade de pedra. Inclinação, recuo e avanço do ataque
## vivem nos quadros PixelLab; um stagger no meio do golpe não deixa mais
## a estátua torta porque a pose não é interpolada aqui.
func _update_sprite() -> void:
	var base_position := Vector2(0.0, -75.0)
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
