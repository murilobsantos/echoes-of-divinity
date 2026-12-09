extends "res://godot/scripts/combat/combat_actor.gd"
class_name VigilStatue

## Estátua Vigilante (Fase 2/assets) — novo inimigo do catálogo da Catedral
## (Bíblia Vol. V, Cap. 25). Variante dourada da Sentinela de Mármore com o
## comportamento do Guardião da Coluna (Bíblia Vol. XV, Cap. 24): permanece
## imóvel como estátua e só desperta quando o jogador cruza a linha de
## vigília. Mesma folha (linhas 0/1/2/8), núcleo dourado em vez de ciano.
## Números iguais aos da Sentinela (HP 14, dano 4); só o despertar e a
## velocidade mudam. Sem cena de sala: o posicionamento é do level design.

signal defeated(statue: CharacterBody2D)
signal attack_telegraphed
signal attack_executed
signal attack_connected(target: Node2D, damage: int)

const GRAVITY := 1800.0
const WALK_SPEED := 40.0
## Distância que acorda a estátua (Guardião da Coluna: "só desperta quando
## o jogador cruza determinada linha").
@export var wake_range := 260.0
const ATTACK_RANGE := 92.0
const ATTACK_TIME := 1.05
const DEFEAT_DISSOLVE_TIME := 0.8
const CELL_SIZE := Vector2(100.0, 100.0)

@onready var sprite: Sprite2D = $Sprite2D
@onready var attack_hitbox: CombatHitbox = $AttackHitbox
@onready var contact_shadow: Polygon2D = $ContactShadow

var player: CharacterBody2D
var state := "dormant"
var state_elapsed := 0.0
var attack_struck := false
var attack_announced := false
var facing := -1.0
var _was_staggered := false
var _telegraph_chevron: Polygon2D

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	maximum_health = 14
	initialize_combat()
	# Adormecida, a estátua lê como cenário: mais escura e imóvel.
	sprite.modulate = Color(0.72, 0.72, 0.76)
	sprite.region_enabled = true
	attack_hitbox.connected.connect(_on_attack_hitbox_connected)
	_create_telegraph_chevron()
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
	if state == "dormant" and not is_defeated:
		if player != null and absf(player.global_position.x - global_position.x) <= wake_range:
			state = "idle"
			state_elapsed = 0.0
			sprite.modulate = Color.WHITE
		else:
			velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 5.0 * delta)
			if not is_on_floor():
				velocity.y += GRAVITY * delta
			move_and_slide()
			_update_sprite()
			return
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
		# A morte agora tem quadros: a folha já trazia o desmoronamento na
		# linha 8 (corpo virando entulho) e o código só fazia dissolve.
		# Os 4 quadros tocam durante o dissolve (0,8 s) e o nó some no fim.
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
		# A Estátua deve aterrissar mesmo antes da aquisição do Vaso; depender do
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
		_update_telegraph_chevron()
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
	if state == "dormant":
		# Ser atingida acorda a estátua — um guardião não dorme sob golpe.
		state = "idle"
		state_elapsed = 0.0
		sprite.modulate = Color.WHITE
	if health == 0:
		state = "defeated"
		state_elapsed = 0.0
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
		"defeated":
			# Linha 8 da folha: desmoronamento em entulho (4 quadros, sem loop).
			row = 8
			frames = 4
			cadence = DEFEAT_DISSOLVE_TIME
	var frame := int(floor(fmod(state_elapsed, cadence) / cadence * frames))
	if state == "defeated":
		frame = int(floor(clampf(state_elapsed / cadence, 0.0, 0.999) * frames))
	sprite.region_rect = Rect2(Vector2(frame * CELL_SIZE.x, row * CELL_SIZE.y), CELL_SIZE)
	# A folha fonte encara a direita; só espelhar para o alvo que está à esquerda.
	sprite.flip_h = facing < 0.0
	if state != "attack":
		_telegraph_chevron.visible = false
