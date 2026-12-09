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
const LUNGE_SPEED := 150.0
const LUNGE_END := 0.78
const LEAN_MAX := 0.10
const STRIKE_TILT := 0.16
const CLEAVE_TEXTURE: Texture2D = preload("res://assets/vfx/ritual-cleave.png")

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

## Chevron dourado de antecipação (Fase 2/assets): o soco já tinha windup
## nos quadros da folha, mas sem cor de aviso. O chevron acende entre o
## anúncio do telegraph (0,32 s) e o impacto (0,66 s) e apaga no golpe.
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
	_telegraph_chevron.visible = state_elapsed < 0.66
	_telegraph_chevron.position = Vector2(48.0 * facing, -74.0)
	_telegraph_chevron.scale = Vector2(facing, 1.0)
	var pulse := 0.55 + 0.35 * sin(state_elapsed * 25.0)
	_telegraph_chevron.color = Color(0.96, 0.72, 0.3, pulse)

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
		_update_telegraph_chevron()
		if state_elapsed >= 0.32 and not attack_announced:
			attack_announced = true
			attack_telegraphed.emit()
			_play_cue(_windup_audio)
		# O soco existe no fim da preparação, não no primeiro quadro.
		if state_elapsed >= 0.66 and not attack_struck:
			attack_struck = true
			attack_hitbox.begin_strike(self, 4, facing, 0.12, Vector2(56.0, -34.0), &"sentinel_fist", PackedStringArray(["enemy", "melee", "heavy", "fist"]))
			_spawn_cleave_vfx()
			_spawn_dust(global_position + Vector2(facing * 56.0, -8.0), 8)
			_play_cue(_strike_audio)
			attack_executed.emit()
		# Pedra não desliza: o avanço é um passo pesado e curto, só na janela
		# do golpe (0,66..0,78 s). Fora dela a inércia morre como antes.
		if state_elapsed >= 0.66 and state_elapsed < LUNGE_END:
			velocity.x = facing * LUNGE_SPEED
		else:
			velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 9.0 * delta)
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
		state_elapsed = 0.0
		attack_hitbox.cancel_strike()
		_telegraph_chevron.visible = false
		# Preserva a máscara contra o cenário para uma queda honesta, mas retira
		# a camada corporal que bloquearia o jogador durante a dissipação.
		collision_layer = 0
		_spawn_rubble_burst()
		_play_cue(_death_audio)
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

## Arco de corte do Arauto (last_herald.gd): mesmo VFX, mesma leitura —
## o golpe da Sentinela usa o `ritual-cleave` que o jogo já tem, na altura
## do punho, e some em 0,2 s.
func _spawn_cleave_vfx() -> void:
	var effect := Sprite2D.new()
	effect.name = "AttackVFX_Cleave"
	effect.texture = CLEAVE_TEXTURE
	effect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	effect.z_index = 4
	effect.flip_h = facing < 0.0
	effect.position = Vector2(facing * 56.0, -40.0)
	effect.scale = Vector2(0.5, 0.5)
	effect.modulate = Color(0.95, 0.78, 0.38, 0.86)
	add_child(effect)
	var tween := effect.create_tween().set_parallel(true)
	tween.tween_property(effect, "scale", effect.scale * 1.08, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(effect, "modulate:a", 0.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(effect.queue_free)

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

## Morte em entulho, procedural: a folha antiga trazia o desmoronamento em
## 4 quadros; o sprite novo é um quadro só, então os estilhaços nascem aqui.
## Doze lascas de mármore (uma azul fria, como a fissura) caem no piso e
## somem com o dissolve (0,8 s). São filhas do World, não da Sentinela,
## para sobreviverem ao queue_free do dissolve.
func _spawn_rubble_burst() -> void:
	var parent := get_parent()
	if parent == null:
		return
	var floor_y: float = parent.to_local(global_position).y
	var origin: Vector2 = parent.to_local(global_position + Vector2(0.0, -40.0))
	for i in range(12):
		var shard := Polygon2D.new()
		shard.name = "RubbleShard_%d" % i
		var size := randf_range(1.6, 3.6)
		shard.polygon = PackedVector2Array([
			Vector2(-size, 0.0), Vector2(0.0, -size),
			Vector2(size, 0.0), Vector2(0.0, size),
		])
		if i % 5 == 0:
			shard.color = Color(0.42, 0.62, 0.85, 0.95)
		elif i % 2 == 0:
			shard.color = Color(0.78, 0.78, 0.76, 0.95)
		else:
			shard.color = Color(0.55, 0.56, 0.58, 0.95)
		shard.position = origin + Vector2(randf_range(-16.0, 16.0), randf_range(-30.0, 10.0))
		shard.z_index = 5
		parent.add_child(shard)
		var landing := Vector2(shard.position.x + randf_range(-52.0, 52.0), floor_y - 2.0)
		var fall := shard.create_tween().set_parallel(true)
		fall.tween_property(shard, "position", landing, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		fall.tween_property(shard, "rotation", randf_range(-2.4, 2.4), 0.55)
		fall.chain().tween_property(shard, "modulate:a", 0.0, 0.25)
		fall.chain().tween_callback(shard.queue_free)

## Pose por código, determinística a partir de state_elapsed: sem tweens
## na pose, então um stagger no meio do ataque não deixa a estátua torta.
## Pedra: recuo lento no windup, tremor contido no telegraph, inclinação
## para frente no golpe e retorno pesado na recuperação. O Vaso é o único
## que se move com leveza aqui.
func _update_sprite() -> void:
	var base_position := Vector2(0.0, -18.0)
	sprite.flip_h = facing < 0.0
	match state:
		"attack":
			var t := state_elapsed
			if t < 0.32:
				var p := t / 0.32
				sprite.rotation = -facing * LEAN_MAX * p
				sprite.position = base_position + Vector2(-facing * 4.0 * p, 0.0)
			elif t < 0.66:
				sprite.rotation = -facing * (LEAN_MAX + 0.012 * sin(t * 40.0))
				sprite.position = base_position + Vector2(-facing * 4.0, 0.0)
			elif t < LUNGE_END:
				var p2 := (t - 0.66) / (LUNGE_END - 0.66)
				sprite.rotation = lerpf(-facing * LEAN_MAX, facing * STRIKE_TILT, p2)
				sprite.position = base_position + Vector2(lerpf(-facing * 4.0, facing * 6.0, p2), 0.0)
			else:
				var p3 := clampf((t - LUNGE_END) / (ATTACK_TIME - LUNGE_END), 0.0, 1.0)
				sprite.rotation = lerpf(facing * STRIKE_TILT, 0.0, p3)
				sprite.position = base_position + Vector2(lerpf(facing * 6.0, 0.0, p3), 0.0)
		"walk":
			sprite.rotation = sin(state_elapsed * 9.0) * 0.02
			sprite.position = base_position + Vector2(0.0, sin(state_elapsed * 9.0) * 1.5)
		_:
			sprite.rotation = 0.0
			sprite.position = base_position
	if state != "attack":
		_telegraph_chevron.visible = false
