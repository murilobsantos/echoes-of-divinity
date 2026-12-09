extends "res://godot/scripts/combat/combat_actor.gd"

signal defeated(hoplite: CharacterBody2D)

const GRAVITY := 1800.0
const WALK_SPEED := 92.0
const ATTACK_RANGE := 78.0
const ATTACK_TIME := 0.72
const CHASE_RANGE := 310.0
const CHASE_HEIGHT := 70.0
const LEASH_DISTANCE := 160.0
const DEATH_MOTION_TIME := 0.64
const DEATH_DISSOLVE_TIME := 0.36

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
@onready var attack_hitbox: CombatHitbox = $AttackHitbox
@onready var contact_shadow: Polygon2D = $ContactShadow

var player: CharacterBody2D
var home_x := 0.0
var state := "idle"
var state_elapsed := 0.0
var attack_struck := false
var death_cleanup_started := false
var facing := -1.0
var _was_staggered := false

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	home_x = global_position.x
	maximum_health = 4
	initialize_combat()
	health_bar.max_value = maximum_health
	health_bar.value = health

func _physics_process(delta: float) -> void:
	advance_combat(delta)
	# Depois que a colisão é retirada para a dissipação, a posição passa a ser
	# um dado visual fixo. Reaplicar gravidade aqui enterrava o cadáver no piso.
	if is_defeated and death_cleanup_started:
		velocity = Vector2.ZERO
		return
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	if is_echo_staggered() and not is_defeated:
		if not _was_staggered:
			_was_staggered = true
			state = "hurt"
			state_elapsed = 0.0
			attack_hitbox.cancel_strike()
		state_elapsed += delta
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 12.0 * delta)
		move_and_slide()
		_update_sprite(delta)
		return
	if _was_staggered:
		_was_staggered = false
		state = "stagger_recover"
		state_elapsed = 0.0
	if is_defeated:
		# A morte é uma animação finita. Sem este relógio o inimigo ficava
		# eternamente preso no primeiro frame do estado "death".
		state_elapsed += delta
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 4.0 * delta)
		move_and_slide()
		_update_sprite(delta)
		if state_elapsed >= DEATH_MOTION_TIME and not death_cleanup_started:
			_finish_death()
		return
	if state == "stagger_recover":
		state_elapsed += delta
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 10.0 * delta)
		move_and_slide()
		_update_sprite(delta)
		if state_elapsed >= 0.18:
			state = "idle"
			state_elapsed = 0.0
		return
	if player == null:
		# A física do corpo não depende da ordem em que o alvo entra na árvore.
		# Sem este passo, a gravidade crescia sem mover o Hoplita e o deixava no ar.
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 7.0 * delta)
		move_and_slide()
		_update_sprite(delta)
		return
	var distance_x := player.global_position.x - global_position.x
	# A investida de lança começa no primeiro quadro da animação. Virar durante
	# seus 380 ms de preparação convertia uma esquiva por travessia em acerto.
	if state != "attack" and distance_x != 0.0:
		facing = signf(distance_x)
	if state == "attack":
		state_elapsed += delta
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 10.0 * delta)
		if state_elapsed >= 0.38 and not attack_struck:
			attack_struck = true
			# O alcance visual da lança é a autoridade. Distância ao alvo decide
			# iniciar o golpe, nunca resolver dano.
			attack_hitbox.begin_strike(self, 3, facing, 0.11, Vector2(52.0, -32.0), &"hoplite_thrust", PackedStringArray(["enemy", "melee", "weapon", "thrust"]))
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
		# O Hoplita só persegue no mesmo nível e perto do posto: sem o corte
		# vertical ele seguia o jogador para cima das galerias e acampava sob
		# a plataforma, ao lado do Oráculo — dois inimigos empilhados no mesmo
		# ponto, um deles lendo como NPC inofensivo. Longe do posto, ele volta.
		var player_above := player.global_position.y < global_position.y - CHASE_HEIGHT
		var home_distance := global_position.x - home_x
		if absf(distance_x) <= ATTACK_RANGE and not player_above:
			state = "attack"
			state_elapsed = 0.0
			attack_struck = false
		elif absf(distance_x) < CHASE_RANGE and not player_above and absf(home_distance) < LEASH_DISTANCE:
			state = "walk"
			velocity.x = move_toward(velocity.x, facing * WALK_SPEED, WALK_SPEED * 7.0 * delta)
		elif absf(home_distance) > 40.0:
			state = "walk"
			facing = -signf(home_distance)
			velocity.x = move_toward(velocity.x, facing * WALK_SPEED, WALK_SPEED * 7.0 * delta)
		else:
			state = "idle"
			velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 7.0 * delta)
		state_elapsed += delta
	move_and_slide()
	_update_sprite(delta)

func take_hit(source_direction: float, damage: int) -> bool:
	if not receive_damage(damage, source_direction, 185.0):
		return false
	health_bar.value = health
	if health == 0:
		state = "death"
		state_elapsed = 0.0
		attack_hitbox.cancel_strike()
		# Continua apoiado no cenário durante o colapso, mas deixa de bloquear o
		# Vaso e os demais atores desde o primeiro quadro da derrota.
		collision_layer = 0
		defeated.emit(self)
		return true
	state = "hurt"
	state_elapsed = 0.0
	sprite.modulate = Color(1.0, 0.35, 0.5)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.13)
	return true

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
		"stagger_recover":
			frames = HURT
			cadence = 0.25
		"death":
			frames = DEATH
			cadence = DEATH_MOTION_TIME
	var frame_index := int(floor(fmod(state_elapsed, cadence) / cadence * frames.size()))
	if state == "death" or state == "stagger_recover" or (state == "hurt" and is_echo_staggered()):
		# Morte e quebra de guarda não entram em loop: a reação progride uma
		# vez e sustenta o quadro final durante a janela de punição.
		frame_index = int(floor(clampf(state_elapsed / cadence, 0.0, 0.999) * frames.size()))
	sprite.texture = frames[clampi(frame_index, 0, frames.size() - 1)]
	sprite.flip_h = facing > 0.0

func _finish_death() -> void:
	death_cleanup_started = true
	velocity = Vector2.ZERO
	health_bar.visible = false
	$CollisionShape2D.set_deferred("disabled", true)
	attack_hitbox.cancel_strike()
	begin_defeat_dissolve(
		sprite,
		Color(sprite.modulate.r, sprite.modulate.g, sprite.modulate.b, 0.0),
		DEATH_DISSOLVE_TIME,
		0.0,
		[contact_shadow]
	)
