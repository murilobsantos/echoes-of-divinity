extends CharacterBody2D

signal attack_active(origin: Vector2, facing_direction: float, damage: int)
signal attack_connected(damage: int)
signal damage_received(amount: int)
signal died
signal landed(world_position: Vector2, intensity: float)
signal echo_connected(echo_name: String, damage: int)
signal vitals_changed(current_health: int, maximum_health: int, current_energy: int, maximum_energy: int, echo_name: String)
signal vessel_stage_changed(stage: int)
signal divine_manifestation_released(world_position: Vector2, damage: int)
signal ability_committed(ability_name: String, cost: float)
signal combat_damage_received(amount: int, attack_id: StringName, tags: PackedStringArray, source_kind: String)
signal animation_changed(animation_name: StringName)
signal animation_frame_entered(animation_name: StringName, frame_index: int)
signal animation_phase_changed(animation_name: StringName, phase: StringName)
signal parried(attack_id: StringName)

const CombatHitResultScript := preload("res://godot/scripts/combat/combat_hit_result.gd")
const ECHO_SIGIL_TEXTURES := {
	"Ordem": preload("res://assets/ui/echo-order-sigil-v1.png"),
	"Memória": preload("res://assets/ui/echo-memory-sigil-v1.png"),
	"Liberdade": preload("res://assets/ui/echo-freedom-sigil-v1.png"),
}

const SPEED := 230.0
const DASH_SPEED := 560.0
const GRAVITY := 1800.0
const FALL_GRAVITY := 2460.0
const JUMP_FORCE := 610.0
# Números canônicos da Bíblia (lei — Vol. XXIII, Caps. 34–35): buffer de input
# ~120 ms, coyote time ~80 ms. O coyote estava em 0.12 (120 ms) na Fase 1;
# corrigido para 0.08 na Fase 2/assets. Hit stop vive no FeedbackDirector.
const COYOTE_TIME := 0.08
const JUMP_BUFFER_TIME := 0.12
const DASH_TIME := 0.18
const LANDING_TIME := 0.13
const JUMP_START_TIME := 0.065
const HURT_TIME := 0.16
const CHARGE_THRESHOLD := 0.16
## Parry (animacoes/pixellab): 9 quadros em 0,54 s. A janela ativa é a
## guarda alta dos quadros 3–5 (0,12–0,36 s); antes é preparação, depois
## é recuperação — um parry fora da janela não nega dano.
const PARRY_TIME := 0.54
const PARRY_ACTIVE_START := 0.12
const PARRY_ACTIVE_END := 0.36
const ATTACK_TIMES := [0.48, 0.46, 0.62]
const ATTACK_HIT_TIMES := [0.18, 0.16, 0.24]
const ATTACK_ACTIVE_TIMES := [0.11, 0.10, 0.13]
const ATTACK_DAMAGE := [1, 2, 3]
const ATTACK_ROOT_SPEEDS := [74.0, 96.0, 132.0]
const ATTACK_POSE_ROTATIONS := [-0.025, 0.018, -0.045]
const ECHO_CAST_TIME := 0.54
const ECHO_CAST_HIT_TIME := 0.25
const TITAN_JUMP_FORCE := 780.0
const TITAN_JUMP_COST := 6.0
const MARBLE_WINGS_FORCE := 470.0
const MARBLE_WINGS_COST := 8.0
const DIVINE_MANIFESTATION_COST := 20.0
const DIVINE_MANIFESTATION_DAMAGE := 8
const DIVINE_MANIFESTATION_CAST_TIME := 0.92
const DIVINE_MANIFESTATION_HIT_TIME := 0.52
const DIVINE_MANIFESTATION_ACTIVE_TIME := 0.2
# O material autoral ocupa até 114 px dentro do canvas, mas o corpo físico do
# Vaso mede 62 px. Esta escala é parte do contrato visual do ator: mantém a
# silhueta perto de 82 px no pior quadro, sem alterar colisão, alcance ou câmera.
const VISUAL_SCALE := 0.72

# Manifesto explícito da identidade visual do Vaso. Preloads tornam o contrato
# idêntico no editor e no PCK exportado; não existe fallback para protagonistas
# anteriores. Uma sequência ausente agora falha com clareza em vez de trocar o herói.
const VESSEL_ANIMATIONS := {
	"idle": [
		preload("res://assets/sprites/vessel_rework/stage_1/idle/0.png"), preload("res://assets/sprites/vessel_rework/stage_1/idle/1.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/idle/2.png"), preload("res://assets/sprites/vessel_rework/stage_1/idle/3.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/idle/4.png"), preload("res://assets/sprites/vessel_rework/stage_1/idle/5.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/idle/6.png"),
	],
	"walk": [
		preload("res://assets/sprites/vessel_rework/stage_1/walk/0.png"), preload("res://assets/sprites/vessel_rework/stage_1/walk/1.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/walk/2.png"), preload("res://assets/sprites/vessel_rework/stage_1/walk/3.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/walk/4.png"), preload("res://assets/sprites/vessel_rework/stage_1/walk/5.png"),
	],
	"jump_start": [preload("res://assets/sprites/vessel_rework/stage_1/jump_start/0.png"), preload("res://assets/sprites/vessel_rework/stage_1/jump_start/1.png")],
	"rise": [preload("res://assets/sprites/vessel_rework/stage_1/rise/0.png"), preload("res://assets/sprites/vessel_rework/stage_1/rise/1.png")],
	"apex": [preload("res://assets/sprites/vessel_rework/stage_1/apex/0.png")],
	"fall": [preload("res://assets/sprites/vessel_rework/stage_1/fall/0.png"), preload("res://assets/sprites/vessel_rework/stage_1/fall/1.png")],
	"land": [preload("res://assets/sprites/vessel_rework/stage_1/land/0.png"), preload("res://assets/sprites/vessel_rework/stage_1/land/1.png"), preload("res://assets/sprites/vessel_rework/stage_1/land/2.png")],
	# Pose de ajoelhar para o ritual de descanso (Bíblia §6.4) — Fase 2/assets.
	# Ainda sem fiação: nenhum estado REST existe; o agente do descanso liga
	# estes quadros ao altar quando o ritual completo for implementado.
	"rest_kneel": [
		preload("res://assets/sprites/vessel_rework/stage_1/rest_kneel/0.png"), preload("res://assets/sprites/vessel_rework/stage_1/rest_kneel/1.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/rest_kneel/2.png"), preload("res://assets/sprites/vessel_rework/stage_1/rest_kneel/3.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/rest_kneel/4.png"),
	],
	"dash": [
		preload("res://assets/sprites/vessel_rework/stage_1/dash/0.png"), preload("res://assets/sprites/vessel_rework/stage_1/dash/1.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/dash/2.png"), preload("res://assets/sprites/vessel_rework/stage_1/dash/3.png"),
	],
	"attack_1": [
		preload("res://assets/sprites/vessel_rework/stage_1/attack_1/0.png"), preload("res://assets/sprites/vessel_rework/stage_1/attack_1/1.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/attack_1/2.png"), preload("res://assets/sprites/vessel_rework/stage_1/attack_1/3.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/attack_1/4.png"), preload("res://assets/sprites/vessel_rework/stage_1/attack_1/5.png"),
	],
	"attack_2": [
		preload("res://assets/sprites/vessel_rework/stage_1/attack_2/0.png"), preload("res://assets/sprites/vessel_rework/stage_1/attack_2/1.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/attack_2/2.png"), preload("res://assets/sprites/vessel_rework/stage_1/attack_2/3.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/attack_2/4.png"),
	],
	"finisher": [
		preload("res://assets/sprites/vessel_rework/stage_1/finisher/0.png"), preload("res://assets/sprites/vessel_rework/stage_1/finisher/1.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/finisher/2.png"), preload("res://assets/sprites/vessel_rework/stage_1/finisher/3.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/finisher/4.png"), preload("res://assets/sprites/vessel_rework/stage_1/finisher/5.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/finisher/6.png"),
	],
	# Guarda alta do parry (animacoes/pixellab, PixelLab a partir do idle):
	# a espada sobe alto em vez de atravessar o corpo — lê um pouco como
	# preparação de ataque, mas em velocidade de jogo passa como guarda.
	"parry": [
		preload("res://assets/sprites/vessel_rework/stage_1/parry/0.png"), preload("res://assets/sprites/vessel_rework/stage_1/parry/1.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/parry/2.png"), preload("res://assets/sprites/vessel_rework/stage_1/parry/3.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/parry/4.png"), preload("res://assets/sprites/vessel_rework/stage_1/parry/5.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/parry/6.png"), preload("res://assets/sprites/vessel_rework/stage_1/parry/7.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/parry/8.png"),
	],
	"hurt": [preload("res://assets/sprites/vessel_rework/stage_1/hurt/0.png"), preload("res://assets/sprites/vessel_rework/stage_1/hurt/1.png"), preload("res://assets/sprites/vessel_rework/stage_1/hurt/2.png")],
	"death": [preload("res://assets/sprites/vessel_rework/stage_1/death/0.png"), preload("res://assets/sprites/vessel_rework/stage_1/death/1.png"), preload("res://assets/sprites/vessel_rework/stage_1/death/2.png")],
	"idle_advanced": [
		preload("res://assets/sprites/vessel_rework/stage_1/idle_advanced/0.png"), preload("res://assets/sprites/vessel_rework/stage_1/idle_advanced/1.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/idle_advanced/2.png"), preload("res://assets/sprites/vessel_rework/stage_1/idle_advanced/3.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/idle_advanced/4.png"), preload("res://assets/sprites/vessel_rework/stage_1/idle_advanced/5.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/idle_advanced/6.png"), preload("res://assets/sprites/vessel_rework/stage_1/idle_advanced/7.png"),
	],
	"stage_2_rite": [
		preload("res://assets/sprites/vessel_rework/stage_1/stage_2_rite/0.png"), preload("res://assets/sprites/vessel_rework/stage_1/stage_2_rite/1.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/stage_2_rite/2.png"), preload("res://assets/sprites/vessel_rework/stage_1/stage_2_rite/3.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/stage_2_rite/4.png"), preload("res://assets/sprites/vessel_rework/stage_1/stage_2_rite/5.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/stage_2_rite/6.png"), preload("res://assets/sprites/vessel_rework/stage_1/stage_2_rite/7.png"),
	],
	"echo_passage": [
		preload("res://assets/sprites/vessel_rework/stage_1/echo_passage/0.png"), preload("res://assets/sprites/vessel_rework/stage_1/echo_passage/1.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/echo_passage/2.png"), preload("res://assets/sprites/vessel_rework/stage_1/echo_passage/3.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/echo_passage/4.png"), preload("res://assets/sprites/vessel_rework/stage_1/echo_passage/5.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/echo_passage/6.png"), preload("res://assets/sprites/vessel_rework/stage_1/echo_passage/7.png"),
	],
	"charged_attack": [
		preload("res://assets/sprites/vessel_rework/stage_1/charged_attack/0.png"), preload("res://assets/sprites/vessel_rework/stage_1/charged_attack/1.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/charged_attack/2.png"), preload("res://assets/sprites/vessel_rework/stage_1/charged_attack/3.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/charged_attack/4.png"), preload("res://assets/sprites/vessel_rework/stage_1/charged_attack/5.png"),
	],
	"titan_jump": [
		preload("res://assets/sprites/vessel_rework/stage_1/titan_jump/0.png"), preload("res://assets/sprites/vessel_rework/stage_1/titan_jump/1.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/titan_jump/2.png"), preload("res://assets/sprites/vessel_rework/stage_1/titan_jump/3.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/titan_jump/4.png"), preload("res://assets/sprites/vessel_rework/stage_1/titan_jump/5.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/titan_jump/6.png"), preload("res://assets/sprites/vessel_rework/stage_1/titan_jump/7.png"),
	],
	"marble_wings": [
		preload("res://assets/sprites/vessel_rework/stage_1/marble_wings/0.png"), preload("res://assets/sprites/vessel_rework/stage_1/marble_wings/1.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/marble_wings/2.png"), preload("res://assets/sprites/vessel_rework/stage_1/marble_wings/3.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/marble_wings/4.png"), preload("res://assets/sprites/vessel_rework/stage_1/marble_wings/5.png"),
		preload("res://assets/sprites/vessel_rework/stage_1/marble_wings/6.png"), preload("res://assets/sprites/vessel_rework/stage_1/marble_wings/7.png"),
	],
}
const AttackTimelineScript := preload("res://godot/scripts/combat/attack_timeline.gd")
## Estados exclusivos do Vaso. O texto `action` é preservado apenas como uma
## leitura amigável para HUDs e inspeção; a regra de gameplay usa este enum.
enum PlayerState { IDLE, WALK, JUMP_START, RISE, FALL, LAND, DASH, ATTACK, PARRY, ECHO_CAST, HURT, DEAD, LOCKED }
const STATE_LABELS := {
	PlayerState.IDLE: "idle",
	PlayerState.WALK: "walk",
	PlayerState.JUMP_START: "jump_start",
	PlayerState.RISE: "rise",
	PlayerState.FALL: "fall",
	PlayerState.LAND: "landing",
	PlayerState.DASH: "dash",
	PlayerState.ATTACK: "attack",
	PlayerState.PARRY: "parry",
	PlayerState.ECHO_CAST: "echo_cast",
	PlayerState.HURT: "hurt",
	PlayerState.DEAD: "dead",
	PlayerState.LOCKED: "locked",
}

@onready var sprite: Sprite2D = $Sprite2D
@onready var camera_director: CameraDirector = $Camera2D
@onready var echo_visuals: Node2D = $EchoVisuals
@onready var vfx_sockets: Node2D = $VFXSockets
@onready var attack_hitbox: CombatHitbox = $AttackHitbox
@onready var echo_front_hitbox: CombatHitbox = $EchoFrontHitbox
@onready var echo_burst_hitbox: CombatHitbox = $EchoBurstHitbox
@onready var divine_manifestation_hitbox: CombatHitbox = $DivineManifestationHitbox
@onready var charge_ready_audio: AudioStreamPlayer = $Audio/ChargeReady
@onready var dash_audio: AudioStreamPlayer = $Audio/Dash
@onready var jump_audio: AudioStreamPlayer = $Audio/Jump
@onready var land_audio: AudioStreamPlayer = $Audio/Land
@onready var attack_swing_audio: AudioStreamPlayer = $Audio/AttackSwing
@onready var combat_impact_audio: AudioStreamPlayer = $Audio/CombatImpact
@onready var hurt_audio: AudioStreamPlayer = $Audio/Hurt
@onready var step_audio: Array[AudioStreamPlayer] = [$Audio/StoneStepA, $Audio/StoneStepB]
@onready var echo_audio: Dictionary = {"Ordem": $Audio/EchoOrder, "Memória": $Audio/EchoMemory, "Liberdade": $Audio/EchoFreedom}
@onready var stone_break_audio: AudioStreamPlayer = $Audio/StoneBreak
@onready var resources = $Components/PlayerVitals
@onready var movement_model = $Components/MovementController
@onready var combat_intent = $Components/CombatController
@onready var ability_rules = $Components/AbilityController
@onready var presentation_clock = $Components/AnimationPresenter
@onready var audio_router = $Components/PlayerAudio

var max_health: int:
	get: return resources.max_health
	set(value): resources.max_health = value
var health: int:
	get: return resources.health
	set(value): resources.health = value
var max_energy: int:
	get: return resources.max_energy
	set(value): resources.max_energy = value
var energy: float:
	get: return resources.energy
	set(value): resources.energy = value
var facing := 1.0
var state := PlayerState.IDLE
var action := "idle"
var action_elapsed := 0.0
var dash_remaining := 0.0
var jump_held := false
var coyote_remaining := 0.0
var jump_buffer_remaining := 0.0
var dash_afterimage_remaining := 0.0
var active_echo := "Nenhum"
var attack_hit_emitted := false
var attack_queued := false
var combo_index := 0
var attack_variant := "basic"
var attack_hold_time := 0.0
var charge_ready_announced := false
var invulnerability: float:
	get: return resources.invulnerability
	set(value): resources.invulnerability = value
var is_dead: bool:
	get: return resources.is_dead
	set(value): resources.is_dead = value
var controls_locked := false
## Exclusivo para salas de desenvolvimento. A campanha nunca habilita esta
## flag até que o desbloqueio narrativo e o mapa definitivo sejam aprovados.
@export var mobility_prototypes_enabled := false
@export var divine_manifestation_enabled := false
var attack_timeline
var _last_published_health := -1
var _last_published_energy := -1
var _last_published_echo := ""
var _charge_indicator: Node2D
var _base_sprite_position := Vector2.ZERO
var _animations: Dictionary = {}
var vessel_stage := 1
var _stage_two_visuals: Node2D
var _stage_rite_elapsed := -1.0
var _echo_passage_active := false
var _echo_cast_name := ""
var _echo_cast_hit_emitted := false
var _mobility_visual := ""
var _marble_wings_spent := false
var _echo_upgrade_rank := 0
var _active_relic := ""
var _passive_relics: Array = []
var _relic_cooldown := 0.0
var _obol_spent := false

func _ready() -> void:
	movement_model.gravity = GRAVITY
	movement_model.fall_gravity = FALL_GRAVITY
	_apply_progression_profile()
	_base_sprite_position = sprite.position
	sprite.scale = Vector2.ONE * VISUAL_SCALE
	_load_rework_animations()
	combat_intent.charge_threshold = CHARGE_THRESHOLD
	presentation_clock.animation_changed.connect(animation_changed.emit)
	presentation_clock.frame_entered.connect(animation_frame_entered.emit)
	presentation_clock.frame_entered.connect(_on_presentation_frame_entered)
	presentation_clock.phase_changed.connect(animation_phase_changed.emit)
	attack_hitbox.connected.connect(_on_attack_connected)
	echo_front_hitbox.connected.connect(_on_echo_front_connected)
	echo_burst_hitbox.connected.connect(_on_echo_burst_connected)
	divine_manifestation_hitbox.connected.connect(_on_divine_manifestation_connected)
	_create_charge_indicator()
	_create_stage_two_visuals()
	_refresh_echo_visuals()
	_publish_vitals(true)

func _load_rework_animations() -> void:
	_animations = VESSEL_ANIMATIONS.duplicate(true)

func _apply_progression_profile() -> void:
	var game_state := get_node_or_null("/root/GameState")
	if game_state == null:
		return
	var upgrades: Dictionary = game_state.profile.get("upgrades", {})
	resources.max_health = 30 + int(upgrades.get("essence", 0)) * 5
	resources.max_energy = 20 + int(upgrades.get("vigor", 0)) * 4
	resources.restore_full()
	_echo_upgrade_rank = int(upgrades.get("echo", 0))
	var equipped: Dictionary = game_state.profile.get("equipped_relics", {})
	_active_relic = str(equipped.get("active", ""))
	_passive_relics = equipped.get("passives", []).duplicate()

func _frames(animation_name: String) -> Array:
	var sequence: Array = _animations.get(animation_name, [])
	assert(not sequence.is_empty(), "Sequência obrigatória do Vaso ausente: %s" % animation_name)
	return sequence

func _create_stage_two_visuals() -> void:
	_stage_two_visuals = Node2D.new()
	_stage_two_visuals.name = "StageTwoDivinity"
	_stage_two_visuals.position = Vector2(0.0, -53.0)
	_stage_two_visuals.z_index = -1
	_stage_two_visuals.visible = false
	add_child(_stage_two_visuals)
	for index in range(5):
		var angle := TAU * float(index) / 5.0
		var shard := Polygon2D.new()
		shard.polygon = PackedVector2Array([
			Vector2(-1.6, -5.5), Vector2(1.4, -3.2),
			Vector2(1.0, 5.4), Vector2(-1.0, 3.1),
		])
		shard.color = Color(0.42, 0.91, 1.0, 0.82)
		shard.position = Vector2.from_angle(angle) * Vector2(17.0, 8.0)
		shard.rotation = angle + PI * 0.5
		_stage_two_visuals.add_child(shard)
	var inner_arc := Line2D.new()
	inner_arc.width = 1.0
	inner_arc.default_color = Color(0.72, 0.95, 1.0, 0.54)
	var points := PackedVector2Array()
	for point_index in range(17):
		var angle := lerpf(-PI * 0.87, PI * 0.12, float(point_index) / 16.0)
		points.append(Vector2(cos(angle) * 12.0, sin(angle) * 6.0))
	inner_arc.points = points
	_stage_two_visuals.add_child(inner_arc)
	var orbit := create_tween().set_loops()
	orbit.tween_property(_stage_two_visuals, "rotation", TAU, 5.6).from(0.0)

func set_vessel_stage(next_stage: int, with_rite: bool = true) -> void:
	var normalized_stage := clampi(next_stage, 1, 2)
	if vessel_stage == normalized_stage:
		return
	vessel_stage = normalized_stage
	_stage_two_visuals.visible = vessel_stage == 2
	if vessel_stage == 2 and with_rite:
		_stage_rite_elapsed = 0.0
		_spawn_stage_two_rite()
	elif vessel_stage == 1:
		_stage_rite_elapsed = -1.0
	vessel_stage_changed.emit(vessel_stage)

func _spawn_stage_two_rite() -> void:
	sprite.modulate = Color(0.7, 0.95, 1.0, 1.0)
	sprite.scale = Vector2(0.88, 1.14) * VISUAL_SCALE
	var return_tween := create_tween().set_parallel(true)
	return_tween.tween_property(sprite, "modulate", Color.WHITE, 0.34)
	return_tween.tween_property(sprite, "scale", Vector2.ONE * VISUAL_SCALE, 0.24)
	for index in range(10):
		var shard := Polygon2D.new()
		var angle := TAU * float(index) / 10.0
		shard.polygon = PackedVector2Array([
			Vector2(-1.5, -5.0), Vector2(1.5, -3.0), Vector2(0.8, 5.0),
		])
		shard.color = Color(0.34, 0.86, 1.0, 0.88)
		shard.position = Vector2(0.0, -38.0)
		shard.z_index = 7
		add_child(shard)
		var flight := create_tween().set_parallel(true)
		flight.tween_property(shard, "position", shard.position + Vector2.from_angle(angle) * 48.0, 0.38)
		flight.tween_property(shard, "modulate:a", 0.0, 0.42)
		flight.chain().tween_callback(shard.queue_free)

func _set_state(next_state: PlayerState) -> void:
	if state == next_state:
		return
	# Sair de ATTACK é uma fronteira transacional: nenhum caminho (salto,
	# dash, dano, descanso ou script de sala) pode carregar hitbox, hold ou
	# combo para o próximo estado. Antes cada chamador limpava uma parte e o
	# salto não possuía um caminho seguro de cancelamento.
	if state == PlayerState.ATTACK and next_state != PlayerState.ATTACK:
		_reset_attack_action()
	if next_state in [PlayerState.HURT, PlayerState.DEAD, PlayerState.LOCKED]:
		# Interrupções fortes encerram todas as janelas ofensivas. A apresentação
		# pode concluir sua reação sem deixar dano ativo depois de o Vaso cair.
		for hitbox in [attack_hitbox, echo_front_hitbox, echo_burst_hitbox, divine_manifestation_hitbox]:
			hitbox.cancel_strike()
	state = next_state
	action = STATE_LABELS.get(state, "idle")
	action_elapsed = 0.0
	if is_instance_valid(_charge_indicator):
		_charge_indicator.visible = false

func _create_charge_indicator() -> void:
	_charge_indicator = Node2D.new()
	_charge_indicator.name = "ChargeIndicator"
	_charge_indicator.z_index = 7
	_charge_indicator.visible = false
	add_child(_charge_indicator)
	var arc := Line2D.new()
	arc.name = "Arc"
	arc.width = 1.5
	arc.default_color = Color(0.78, 0.9, 0.94, 0.88)
	arc.antialiased = false
	_charge_indicator.add_child(arc)
	var core := Polygon2D.new()
	core.name = "Core"
	core.polygon = PackedVector2Array([
		Vector2(0.0, -3.0), Vector2(2.5, 0.0),
		Vector2(0.0, 3.0), Vector2(-2.5, 0.0),
	])
	core.color = Color(0.78, 0.48, 0.2, 0.92)
	_charge_indicator.add_child(core)

func set_echo(echo_name: String) -> void:
	active_echo = echo_name
	# A afinidade altera regras e marcas ao redor da silhueta; ela nunca cria
	# outra espada ou troca o corpo por um PNG concorrente.
	if is_node_ready():
		_refresh_echo_visuals()
		_publish_vitals(true)

func _publish_vitals(force: bool = false) -> void:
	var display_energy := int(round(energy))
	if not force and health == _last_published_health and display_energy == _last_published_energy and active_echo == _last_published_echo:
		return
	_last_published_health = health
	_last_published_energy = display_energy
	_last_published_echo = active_echo
	vitals_changed.emit(health, max_health, display_energy, max_energy, active_echo)

func _refresh_echo_visuals() -> void:
	for child in echo_visuals.get_children():
		child.queue_free()
	if active_echo == "Nenhum":
		return
	match active_echo:
		"Ordem":
			_build_order_marks()
		"Memória":
			_build_memory_marks()
		"Liberdade":
			_build_freedom_marks()

func _build_order_marks() -> void:
	# O brasão autoral é a leitura primária. Fragmentos mínimos preservam a ideia
	# de matéria buscando ordem sem devolver o antigo losango de graybox.
	_add_echo_crest("Ordem")
	for index in range(3):
		var mark := Polygon2D.new()
		var size := 1.15 if index % 2 == 0 else 0.85
		mark.polygon = PackedVector2Array([
			Vector2(0.0, -size * 2.0), Vector2(size, 0.0),
			Vector2(0.0, size * 2.0), Vector2(-size, 0.0),
		])
		mark.color = Color(0.9, 0.66, 0.27, 0.48)
		var angle := TAU * float(index) / 3.0
		mark.position = Vector2(cos(angle) * 17.0, -55.0 + sin(angle) * 9.0)
		echo_visuals.add_child(mark)
		var orbit := mark.create_tween().set_loops()
		orbit.tween_property(mark, "position:y", mark.position.y - 3.0, 0.9 + index * 0.08)
		orbit.tween_property(mark, "position:y", mark.position.y, 0.9 + index * 0.08)

func _build_memory_marks() -> void:
	# Memória é discreta e vertical: o olho rachado substitui o losango vetorial
	# provisório, enquanto pequenos ecos índigo escapam da máscara.
	_add_echo_crest("Memória")
	for index in range(3):
		var mote := Polygon2D.new()
		mote.polygon = PackedVector2Array([Vector2(-1.2, 0.0), Vector2(0.0, -1.2), Vector2(1.2, 0.0), Vector2(0.0, 1.2)])
		mote.color = Color(0.58, 0.5, 0.88, 0.52)
		mote.position = Vector2(-13.0 + index * 13.0, -48.0 - index * 8.0)
		echo_visuals.add_child(mote)
		var drift := mote.create_tween().set_loops()
		drift.tween_property(mote, "position:y", mote.position.y - 6.0, 1.1 + index * 0.16)
		drift.tween_property(mote, "position:y", mote.position.y, 1.1 + index * 0.16)

func _build_freedom_marks() -> void:
	# Liberdade aparece no tecido e no ar atrás do Vaso: traços breves de vento,
	# não asas nem um clone luminoso do personagem.
	_add_echo_crest("Liberdade")
	for index in range(3):
		var wind := Line2D.new()
		wind.width = 1.0
		wind.default_color = Color(0.28, 0.84, 0.91, 0.46)
		wind.points = PackedVector2Array([
			Vector2(-8.0 - index * 4.0, -36.0 - index * 10.0),
			Vector2(-22.0 - index * 8.0, -32.0 - index * 10.0),
			Vector2(-31.0 - index * 8.0, -35.0 - index * 10.0),
		])
		echo_visuals.add_child(wind)
		var flutter := wind.create_tween().set_loops()
		flutter.tween_property(wind, "position:x", -4.0, 0.52 + index * 0.11)
		flutter.tween_property(wind, "position:x", 2.0, 0.52 + index * 0.11)

func _add_echo_crest(echo_name: String) -> void:
	var texture := ECHO_SIGIL_TEXTURES.get(echo_name) as Texture2D
	assert(texture != null, "Brasão autoral do Eco ausente: %s" % echo_name)
	var crest := Sprite2D.new()
	crest.name = "EchoCrest"
	crest.texture = texture
	crest.position = Vector2(0.0, -72.0)
	crest.scale = Vector2.ONE * 0.14
	crest.modulate = Color(1.0, 1.0, 1.0, 0.68)
	crest.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	crest.z_index = 1
	echo_visuals.add_child(crest)
	var hover := crest.create_tween().set_loops()
	hover.set_trans(Tween.TRANS_SINE)
	hover.set_ease(Tween.EASE_IN_OUT)
	hover.tween_property(crest, "position:y", -74.0, 0.86)
	hover.tween_property(crest, "position:y", -72.0, 0.86)

func _physics_process(delta: float) -> void:
	# Facing é estado do personagem, portanto o próprio Vaso alimenta a câmera.
	# Salas controlam limites e impactos, mas não duplicam este vínculo.
	camera_director.set_look_direction(facing)
	if _stage_rite_elapsed >= 0.0:
		_stage_rite_elapsed += delta
		if _stage_rite_elapsed >= 1.2:
			_stage_rite_elapsed = -1.0
	if is_dead:
		_set_state(PlayerState.DEAD)
		action_elapsed += delta
		_apply_gravity(delta)
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 5.0 * delta)
		move_and_slide()
		update_sprite(delta)
		return
	if controls_locked:
		_set_state(PlayerState.LOCKED)
		_apply_gravity(delta)
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 10.0 * delta)
		move_and_slide()
		update_sprite(delta)
		return

	var was_grounded := is_on_floor()
	if was_grounded:
		coyote_remaining = COYOTE_TIME
	else:
		coyote_remaining = maxf(0.0, coyote_remaining - delta)
	var horizontal := EodInput.move_axis()
	if horizontal != 0.0 and state not in [PlayerState.ATTACK, PlayerState.PARRY, PlayerState.ECHO_CAST]:
		facing = horizontal
		camera_director.set_look_direction(facing)

	var wants_jump := EodInput.jump_just_pressed()
	jump_held = EodInput.jump_pressed()
	if wants_jump:
		jump_buffer_remaining = JUMP_BUFFER_TIME
	else:
		jump_buffer_remaining = maxf(0.0, jump_buffer_remaining - delta)
	try_consume_jump_buffer()

	_apply_gravity(delta)
	var dash_pressed := EodInput.dash_just_pressed()
	if dash_pressed and dash_remaining <= 0.0 and state not in [PlayerState.ECHO_CAST, PlayerState.PARRY, PlayerState.HURT] and energy >= 4.0 and (state != PlayerState.ATTACK or (active_echo == "Liberdade" and can_cancel_attack_recovery())):
		start_dash()
	if EodInput.attack_just_pressed() and dash_remaining <= 0.0 and state != PlayerState.HURT:
		request_attack()
	if EodInput.parry_just_pressed() and dash_remaining <= 0.0 and state in [PlayerState.IDLE, PlayerState.WALK, PlayerState.LAND]:
		_set_state(PlayerState.PARRY)
	if EodInput.echo_just_pressed() and energy >= 5.0 and state not in [PlayerState.ATTACK, PlayerState.PARRY, PlayerState.ECHO_CAST] and dash_remaining <= 0.0:
		use_echo_ability()
	if mobility_prototypes_enabled and EodInput.mobility_prototype_just_pressed():
		request_mobility_prototype()
	if divine_manifestation_enabled and EodInput.divine_manifestation_just_pressed():
		request_divine_manifestation()
	if EodInput.relic_just_pressed():
		request_active_relic()

	if dash_remaining > 0.0:
		action_elapsed += delta
		dash_remaining -= delta
		dash_afterimage_remaining -= delta
		velocity.x = facing * DASH_SPEED
		if dash_afterimage_remaining <= 0.0:
			_spawn_afterimage()
			dash_afterimage_remaining = 0.045
		if dash_remaining <= 0.0:
			_echo_passage_active = false
	elif state == PlayerState.ECHO_CAST:
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 13.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, horizontal * SPEED, SPEED * 10.0 * delta)

	_update_attack_state(delta)
	_update_echo_cast_state(delta)
	# Landing tem uma janela curta própria. Antes esta ação era criada e apagada
	# no mesmo tick por esta seleção genérica, tornando o pouso sem peso visual.
	if state == PlayerState.HURT:
		action_elapsed += delta
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 7.0 * delta)
		if action_elapsed >= HURT_TIME:
			_set_state(PlayerState.IDLE)
	elif state == PlayerState.PARRY:
		action_elapsed += delta
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 10.0 * delta)
		if action_elapsed >= PARRY_TIME:
			_set_state(PlayerState.IDLE)
	elif state == PlayerState.JUMP_START:
		action_elapsed += delta
		if action_elapsed >= JUMP_START_TIME:
			_set_state(PlayerState.RISE)
	elif state == PlayerState.LAND:
		action_elapsed += delta
		if action_elapsed >= LANDING_TIME:
			_set_state(PlayerState.IDLE)
	elif state not in [PlayerState.ATTACK, PlayerState.PARRY, PlayerState.ECHO_CAST, PlayerState.HURT] and dash_remaining <= 0.0:
		if not was_grounded:
			_set_state(PlayerState.RISE if velocity.y < 0.0 else PlayerState.FALL)
		elif absf(velocity.x) > 20.0:
			_set_state(PlayerState.WALK)
		else:
			_set_state(PlayerState.IDLE)
		action_elapsed += delta
	resources.tick(delta, 2.4)
	_relic_cooldown = maxf(0.0, _relic_cooldown - delta)
	var was_falling := velocity.y > 0.0
	var fall_speed := velocity.y
	move_and_slide()
	if not was_grounded and is_on_floor() and was_falling:
		_on_landed(fall_speed)
	update_sprite(delta)
	_publish_vitals()

func _apply_gravity(delta: float) -> void:
	velocity.y += movement_model.vertical_acceleration(velocity.y, jump_held, is_on_floor()) * delta

func request_mobility_prototype() -> bool:
	if is_dead or controls_locked or state in [PlayerState.ATTACK, PlayerState.PARRY, PlayerState.ECHO_CAST, PlayerState.HURT, PlayerState.LOCKED]:
		return false
	if is_on_floor():
		if not resources.spend(ability_rules.TITAN_JUMP_COST):
			return false
		velocity.y = -TITAN_JUMP_FORCE
		coyote_remaining = 0.0
		jump_buffer_remaining = 0.0
		_mobility_visual = "titan_jump"
		_set_state(PlayerState.RISE)
		_play_local_audio(jump_audio)
		_publish_vitals(true)
		return true
	if _marble_wings_spent or not resources.spend(ability_rules.MARBLE_WINGS_COST):
		return false
	velocity.y = -MARBLE_WINGS_FORCE
	_marble_wings_spent = true
	_mobility_visual = "marble_wings"
	_set_state(PlayerState.RISE)
	_spawn_marble_wing_dust()
	_publish_vitals(true)
	return true

func _spawn_marble_wing_dust() -> void:
	var burst := Node2D.new()
	burst.position = Vector2(0.0, -38.0)
	burst.z_index = 6
	add_child(burst)
	for index in range(8):
		var chip := Polygon2D.new()
		var side := -1.0 if index < 4 else 1.0
		chip.polygon = PackedVector2Array([Vector2(-2, -1), Vector2(2, 0), Vector2(-1, 2)])
		chip.color = Color(0.68, 0.76, 0.78, 0.78)
		burst.add_child(chip)
		var flight := burst.create_tween().set_parallel(true)
		flight.tween_property(chip, "position", Vector2(side * (20.0 + index % 4 * 8.0), 12.0 + index % 3 * 5.0), 0.24)
		flight.tween_property(chip, "modulate:a", 0.0, 0.28)
	var cleanup := burst.create_tween()
	cleanup.tween_interval(0.3)
	cleanup.tween_callback(burst.queue_free)

func _update_attack_state(delta: float) -> void:
	if state != PlayerState.ATTACK:
		return
	advance_attack_intent(delta, EodInput.attack_pressed())
	_update_charge_indicator()
	var events: Dictionary = attack_timeline.advance(delta)
	action_elapsed = attack_timeline.elapsed
	# O corpo não congela enquanto a espada se move. Cada golpe compromete uma
	# distância pequena e previsível; o terceiro e o carregado avançam mais,
	# criando alcance percebido sem ampliar silenciosamente a hitbox.
	var braking := SPEED * (5.5 if attack_timeline.active_started and not attack_timeline.active_finished else 9.0)
	velocity.x = move_toward(velocity.x, 0.0, braking * delta)
	if events.active_started and not attack_hit_emitted:
		combat_intent.close_charge_branch()
		_charge_indicator.visible = false
		attack_hit_emitted = true
		var damage: int = ATTACK_DAMAGE[combo_index]
		var active_time: float = ATTACK_ACTIVE_TIMES[combo_index]
		var hit_offset := Vector2(64.0, -34.0)
		var effect_offset := Vector2(54.0 * facing, -56.0)
		var attack_id := StringName("vessel_combo_%d" % (combo_index + 1))
		var attack_tags := PackedStringArray(["melee", "weapon", "combo"])
		attack_hitbox.scale = Vector2.ONE
		if attack_variant == "heavy":
			damage = ability_rules.order_heavy_damage()
			active_time = 0.16
			hit_offset = Vector2(78.0, -36.0)
			attack_hitbox.scale = Vector2(1.28, 1.12)
			velocity.x = facing * ability_rules.order_heavy_knockback()
			attack_id = &"vessel_charged"
			attack_tags = PackedStringArray(["melee", "weapon", "charged", "heavy"])
		elif attack_variant == "air":
			damage = 3
			active_time = 0.2
			hit_offset = Vector2(24.0, 2.0)
			effect_offset = Vector2(28.0 * facing, -24.0)
			attack_hitbox.scale = Vector2(1.08, 1.28)
			velocity.y = maxf(velocity.y, 620.0)
			attack_id = &"vessel_air_execution"
			attack_tags = PackedStringArray(["melee", "weapon", "air", "descending"])
		else:
			velocity.x = facing * ATTACK_ROOT_SPEEDS[combo_index]
		# Todas as variantes compartilham o mesmo contrato físico e de
		# apresentação. Antes, esta região estava acidentalmente dentro do ramo
		# básico: carregado e execução aérea animavam, mas não acertavam nem
		# publicavam o corte para áudio/VFX.
		audio_router.play_attack_swing(attack_swing_audio, attack_variant, combo_index)
		attack_active.emit(global_position, facing, damage)
		attack_hitbox.begin_strike(self, damage, facing, active_time, hit_offset, attack_id, attack_tags)
		# Com o Eco da Ordem, o pesado carregado vira o verbo da Ordem: o
		# decreto dourado acompanha o golpe (a disponibilidade do pesado NÃO
		# é travada pelo Eco — o prólogo ensina o ataque carregado, §9.2).
		if attack_variant == "heavy" and EchoOrder.can_use_heavy(active_echo):
			EchoOrder.spawn_heavy_burst(self, effect_offset, facing)
		# Nenhum ataque do Vaso pode reintroduzir a textura ritual legada.
		# O mergulho recebe um impacto geométrico independente no contato.
		if attack_variant == "air":
			_spawn_air_execution_impact(effect_offset)
	if not events.finished:
		return
	if attack_variant == "basic" and combat_intent.consume_combo_buffer() and combo_index < ATTACK_TIMES.size() - 1:
		combo_index += 1
		_begin_attack_timeline()
		attack_hit_emitted = false
		return
	_set_state(PlayerState.IDLE)

func request_attack() -> void:
	if state == PlayerState.ATTACK:
		combat_intent.buffer_combo()
		return
	if state in [PlayerState.DASH, PlayerState.PARRY, PlayerState.ECHO_CAST, PlayerState.HURT, PlayerState.LOCKED]:
		return
	if not is_on_floor():
		start_air_attack()
		return
	_begin_primary_attack_intent()

func _begin_primary_attack_intent() -> void:
	attack_hold_time = 0.0
	charge_ready_announced = false
	start_attack(false)
	combat_intent.begin_primary()
	_charge_indicator.visible = true

## Avança somente a interpretação press/hold. Este ponto de entrada explícito
## mantém a mesma regra no runtime, nos testes e em futuras fontes de input.
func advance_attack_intent(delta: float, attack_held: bool) -> void:
	if state != PlayerState.ATTACK or combat_intent == null:
		return
	var branch_to_heavy: bool = combat_intent.advance(delta, attack_held)
	attack_hold_time = combat_intent.hold_elapsed
	if branch_to_heavy and attack_variant == "basic" and combo_index == 0 and not attack_timeline.active_started:
		_branch_primary_into_heavy()

func _branch_primary_into_heavy() -> void:
	attack_variant = "heavy"
	combo_index = 2
	attack_hit_emitted = false
	attack_timeline = AttackTimelineScript.new(0.28, 0.16, 0.58)
	action_elapsed = 0.0
	charge_ready_announced = true
	_play_local_audio(charge_ready_audio)

func can_cancel_attack_recovery() -> bool:
	return state == PlayerState.ATTACK and attack_timeline != null and attack_timeline.active_finished

## Consome o buffer apenas em estados que podem iniciar um salto. A recuperação
## ofensiva torna-se cancelável depois do fim físico do golpe; startup/active,
## hitstun, conjuração e dash continuam comprometidos. O retorno explícito
## permite testar a política sem sintetizar eventos de teclado.
func try_consume_jump_buffer() -> bool:
	if jump_buffer_remaining <= 0.0 or coyote_remaining <= 0.0:
		return false
	var can_jump_now := state in [PlayerState.IDLE, PlayerState.WALK, PlayerState.LAND]
	if state == PlayerState.ATTACK:
		can_jump_now = can_cancel_attack_recovery()
	if not can_jump_now:
		return false
	velocity.y = -JUMP_FORCE
	jump_buffer_remaining = 0.0
	coyote_remaining = 0.0
	_set_state(PlayerState.JUMP_START)
	_play_local_audio(jump_audio)
	return true

func _reset_attack_action() -> void:
	attack_hitbox.cancel_strike()
	attack_hitbox.scale = Vector2.ONE
	attack_variant = "basic"
	combo_index = 0
	attack_hit_emitted = false
	attack_queued = false
	attack_timeline = null
	combat_intent.reset()
	if is_instance_valid(_charge_indicator):
		_charge_indicator.visible = false

func _update_charge_indicator() -> void:
	var progress := clampf(attack_hold_time / CHARGE_THRESHOLD, 0.0, 1.0)
	_charge_indicator.position = Vector2(39.0 * facing, -43.0)
	var arc := _charge_indicator.get_node("Arc") as Line2D
	var points := PackedVector2Array()
	var segments := maxi(3, int(16.0 * progress))
	for index in range(segments + 1):
		var angle := -PI * 0.5 + TAU * float(index) / 16.0
		points.append(Vector2(cos(angle), sin(angle)) * 10.0)
	arc.points = points
	arc.default_color = Color(0.78, 0.9, 0.94, 0.34 + progress * 0.54)
	var pulse := 1.0 + sin(Time.get_ticks_msec() * 0.018) * 0.12 if progress >= 1.0 else 0.7 + progress * 0.3
	_charge_indicator.scale = Vector2(pulse, pulse)

func start_air_attack() -> void:
	combat_intent.reset()
	attack_variant = "air"
	_set_state(PlayerState.ATTACK)
	combo_index = 2
	attack_hit_emitted = false
	attack_queued = false
	velocity.y = maxf(velocity.y, 180.0)
	attack_timeline = AttackTimelineScript.new(0.12, 0.20, 0.28)
	action_elapsed = 0.0

func start_attack(heavy: bool = false) -> void:
	if state == PlayerState.ATTACK:
		attack_queued = true
		return
	if state in [PlayerState.DASH, PlayerState.PARRY, PlayerState.ECHO_CAST, PlayerState.HURT, PlayerState.LOCKED]:
		return
	attack_variant = "heavy" if heavy else "basic"
	_set_state(PlayerState.ATTACK)
	combo_index = 2 if heavy else 0
	attack_hit_emitted = false
	attack_queued = false
	combat_intent.reset()
	if heavy:
		attack_timeline = AttackTimelineScript.new(0.28, 0.16, 0.58)
		action_elapsed = 0.0
	else:
		_begin_attack_timeline()

func _begin_attack_timeline() -> void:
	var startup: float = ATTACK_HIT_TIMES[combo_index]
	var active: float = ATTACK_ACTIVE_TIMES[combo_index]
	var recovery: float = maxf(0.0, ATTACK_TIMES[combo_index] - startup - active)
	attack_timeline = AttackTimelineScript.new(startup, active, recovery)
	action_elapsed = 0.0

func _on_attack_connected(target: Node2D, damage: int) -> void:
	_resolve_contact_feedback(target, damage, Color(0.76, 0.9, 0.96))
	audio_router.play_combat_impact(combat_impact_audio, "weapon", damage)
	attack_connected.emit(damage)

func _on_echo_front_connected(target: Node2D, damage: int) -> void:
	if target.has_method("apply_order_pressure"):
		target.call("apply_order_pressure", 4.0, facing)
	_resolve_contact_feedback(target, damage + 1, Color(0.95, 0.7, 0.26))
	audio_router.play_combat_impact(combat_impact_audio, "Ordem", damage)
	echo_connected.emit("Ordem", damage)

func _on_echo_burst_connected(target: Node2D, damage: int) -> void:
	if target.has_method("apply_memory_mark"):
		target.call("apply_memory_mark", 2 + _echo_upgrade_rank, facing, 0.72)
	_resolve_contact_feedback(target, damage + 1, Color(0.62, 0.48, 0.9))
	audio_router.play_combat_impact(combat_impact_audio, "Memória", damage)
	echo_connected.emit("Memória", damage)

func _on_divine_manifestation_connected(target: Node2D, damage: int) -> void:
	# A Manifestação é um verbo próprio: não herda a marca de Memória só por
	# também ser radial. Isso mantém feedback, telemetria e reação do chefe fiéis.
	_resolve_contact_feedback(target, damage + 2, Color(0.62, 0.92, 1.0))
	audio_router.play_combat_impact(combat_impact_audio, "Divindade", damage)
	echo_connected.emit("Divindade", damage)

func _resolve_contact_feedback(target: Node2D, impact: int, color: Color) -> void:
	var duration := 0.038 + minf(float(impact), 4.0) * 0.012
	get_node("/root/FeedbackDirector").hit_stop(duration, 0.055)
	var burst := Node2D.new()
	burst.global_position = global_position.lerp(target.global_position, 0.62) + Vector2(0.0, -38.0)
	burst.z_index = 8
	get_parent().add_child(burst)
	for index in range(7):
		var shard := Line2D.new()
		var angle := TAU * float(index) / 7.0 + 0.18
		var length := 7.0 + float((index * 5) % 9) + impact * 1.4
		shard.width = 1.5 if index % 2 == 0 else 1.0
		shard.default_color = color
		shard.points = PackedVector2Array([
			Vector2(cos(angle), sin(angle)) * 2.0,
			Vector2(cos(angle), sin(angle)) * length,
		])
		burst.add_child(shard)
		var shard_tween := create_tween().set_parallel(true)
		shard_tween.tween_property(shard, "scale", Vector2(1.42, 1.42), 0.12)
		shard_tween.tween_property(shard, "modulate:a", 0.0, 0.14)
	var core := Polygon2D.new()
	var core_size := 4.0 + impact
	core.polygon = PackedVector2Array([
		Vector2(-core_size, 0.0), Vector2(0.0, -core_size * 0.6),
		Vector2(core_size, 0.0), Vector2(0.0, core_size * 0.6),
	])
	core.color = color.lightened(0.28)
	burst.add_child(core)
	var cleanup := create_tween()
	cleanup.tween_property(core, "scale", Vector2(1.8, 1.8), 0.08)
	cleanup.parallel().tween_property(core, "modulate:a", 0.0, 0.12)
	cleanup.tween_callback(burst.queue_free)

func use_echo_ability() -> void:
	# Guarda: sem Eco, não há habilidade de Eco (o Eco da Ordem só existe
	# depois de derrotar o Último Arauto). Sem ela, o match abaixo caía no
	# ramo "Ordem" e lançava a Ruptura antes do jogador possuir o Eco.
	if not ability_rules.can_use_echo(active_echo):
		return
	var echo_cost: float = ability_rules.echo_cost(active_echo)
	if not resources.spend(echo_cost):
		return
	_publish_vitals()
	ability_committed.emit(active_echo, echo_cost)
	if echo_audio.has(active_echo):
		_play_local_audio(echo_audio[active_echo])
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.has_method("react_to_echo"):
			enemy.call("react_to_echo", active_echo)
	match active_echo:
		"Memória":
			_start_echo_cast("Memória")
		"Liberdade":
			start_dash(0.0, true)
		"Ordem", _:
			_start_echo_cast("Ordem")

func _start_echo_cast(echo_name: String) -> void:
	_echo_cast_name = echo_name
	_echo_cast_hit_emitted = false
	_set_state(PlayerState.ECHO_CAST)
	velocity.x = move_toward(velocity.x, 0.0, SPEED * 0.55)

func _update_echo_cast_state(delta: float) -> void:
	if state != PlayerState.ECHO_CAST:
		return
	action_elapsed += delta
	velocity.x = move_toward(velocity.x, 0.0, SPEED * 13.0 * delta)
	var hit_time := DIVINE_MANIFESTATION_HIT_TIME if _echo_cast_name == "Divindade" else ECHO_CAST_HIT_TIME
	var cast_time := DIVINE_MANIFESTATION_CAST_TIME if _echo_cast_name == "Divindade" else ECHO_CAST_TIME
	if not _echo_cast_hit_emitted and action_elapsed >= hit_time:
		_echo_cast_hit_emitted = true
		_release_echo_cast()
	if action_elapsed < cast_time:
		return
	_echo_cast_name = ""
	_set_state(PlayerState.IDLE)

func _release_echo_cast() -> void:
	if _echo_cast_name == "Divindade":
		divine_manifestation_hitbox.begin_strike(
			self,
			DIVINE_MANIFESTATION_DAMAGE,
			facing,
			DIVINE_MANIFESTATION_ACTIVE_TIME,
			Vector2.ZERO,
			&"divine_manifestation",
			PackedStringArray(["echo", "area", "ultimate", "manifestation"])
		)
		_spawn_divine_manifestation()
		divine_manifestation_released.emit(global_position, DIVINE_MANIFESTATION_DAMAGE)
		return
	if _echo_cast_name == "Prometeu":
		_play_local_audio(stone_break_audio)
		echo_front_hitbox.scale = Vector2(1.55, 1.18)
		echo_front_hitbox.begin_strike(self, 4 + _echo_upgrade_rank, facing, 0.2, Vector2(92.0, -34.0), &"prometheus_flame", PackedStringArray(["relic", "echo", "front"]))
		_spawn_order_decree()
		var relic_reset := echo_front_hitbox.create_tween()
		relic_reset.tween_interval(0.21)
		relic_reset.tween_callback(func(): echo_front_hitbox.scale = Vector2.ONE)
		return
	if _echo_cast_name == "Memória":
		echo_burst_hitbox.begin_strike(self, 1 + _echo_upgrade_rank, facing, 0.18, Vector2(0.0, -42.0), &"memory_revelation", PackedStringArray(["echo", "memory", "area"]))
		_spawn_memory_revelation()
		return
	echo_front_hitbox.begin_strike(self, ability_rules.rupture_damage(_echo_upgrade_rank), facing, EchoOrder.RUPTURE_ACTIVE_TIME, Vector2(82.0, -36.0), &"order_rupture", PackedStringArray(["echo", "order", "front"]))
	_spawn_order_decree()

func request_divine_manifestation() -> bool:
	if not divine_manifestation_enabled or vessel_stage < 2 or not resources.can_spend(ability_rules.DIVINE_MANIFESTATION_COST):
		return false
	if is_dead or controls_locked or state in [PlayerState.ATTACK, PlayerState.PARRY, PlayerState.ECHO_CAST, PlayerState.HURT, PlayerState.LOCKED] or dash_remaining > 0.0:
		return false
	resources.spend(ability_rules.DIVINE_MANIFESTATION_COST)
	ability_committed.emit("Divindade", ability_rules.DIVINE_MANIFESTATION_COST)
	_echo_cast_name = "Divindade"
	_echo_cast_hit_emitted = false
	_set_state(PlayerState.ECHO_CAST)
	velocity = Vector2.ZERO
	_publish_vitals(true)
	return true

func request_active_relic() -> bool:
	if _active_relic != "prometheus_heart" or _relic_cooldown > 0.0 or not resources.can_spend(8.0):
		return false
	if is_dead or controls_locked or state in [PlayerState.ATTACK, PlayerState.PARRY, PlayerState.ECHO_CAST, PlayerState.HURT, PlayerState.LOCKED] or dash_remaining > 0.0:
		return false
	resources.spend(8.0)
	ability_committed.emit("Prometeu", 8.0)
	_relic_cooldown = 5.0
	_start_echo_cast("Prometeu")
	_publish_vitals(true)
	return true

func _spawn_divine_manifestation() -> void:
	# VFX procedural e limitado: o GIF de referência anima uma folha completa e
	# jamais entra como textura runtime. Dezoito raios + dois anéis é o teto.
	var manifestation := Node2D.new()
	manifestation.name = "DivineManifestation"
	manifestation.position = Vector2(0.0, -42.0)
	manifestation.z_index = 9
	add_child(manifestation)
	for index in range(18):
		var ray := Line2D.new()
		var angle := TAU * float(index) / 18.0
		var inner := 18.0 + float(index % 3) * 3.0
		var outer := 74.0 + float(index % 4) * 9.0
		ray.width = 2.0 if index % 3 == 0 else 1.0
		ray.default_color = Color(0.48, 0.93, 1.0, 0.86) if index % 2 == 0 else Color(0.95, 0.7, 0.25, 0.82)
		ray.points = PackedVector2Array([Vector2.from_angle(angle) * inner, Vector2.from_angle(angle) * outer])
		manifestation.add_child(ray)
	for radius in [30.0, 57.0]:
		var ring := Line2D.new()
		ring.width = 1.5
		ring.default_color = Color(0.72, 0.93, 1.0, 0.72)
		var points := PackedVector2Array()
		for point_index in range(25):
			points.append(Vector2.from_angle(TAU * float(point_index) / 24.0) * radius)
		ring.points = points
		manifestation.add_child(ring)
	var release := manifestation.create_tween().set_parallel(true)
	release.tween_property(manifestation, "scale", Vector2(1.36, 1.36), 0.22).from(Vector2(0.55, 0.55))
	release.tween_property(manifestation, "modulate:a", 0.0, 0.34).set_delay(0.12)
	release.chain().tween_callback(manifestation.queue_free)

func _spawn_order_decree() -> void:
	var decree := Node2D.new()
	decree.position = Vector2(50.0 * facing, -48.0)
	decree.z_index = 8
	add_child(decree)
	var color := Color(0.96, 0.69, 0.24, 0.92)
	for index in range(5):
		var stroke := Line2D.new()
		stroke.width = 2.0 if index == 2 else 1.0
		stroke.default_color = color
		var x := float(index - 2) * 7.0 * facing
		stroke.points = PackedVector2Array([
			Vector2(x, -18.0 + absf(index - 2) * 3.0),
			Vector2(x + 11.0 * facing, 1.0),
			Vector2(x, 18.0 - absf(index - 2) * 3.0),
		])
		decree.add_child(stroke)
	var seal := Polygon2D.new()
	seal.polygon = PackedVector2Array([
		Vector2(0.0, -8.0), Vector2(8.0, 0.0),
		Vector2(0.0, 8.0), Vector2(-8.0, 0.0),
	])
	seal.color = color.lightened(0.24)
	decree.add_child(seal)
	decree.scale = Vector2(0.42, 0.9)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(decree, "scale", Vector2(1.35, 1.05), 0.16)
	tween.tween_property(decree, "position:x", decree.position.x + 34.0 * facing, 0.18)
	tween.tween_property(decree, "modulate:a", 0.0, 0.25).set_delay(0.08)
	tween.chain().tween_callback(decree.queue_free)

func _spawn_memory_revelation() -> void:
	var revelation := Node2D.new()
	revelation.position = Vector2(0.0, -45.0)
	revelation.z_index = 8
	add_child(revelation)
	for index in range(3):
		var ring := Line2D.new()
		ring.width = 1.5
		ring.default_color = Color(0.62, 0.48, 0.9, 0.82 - index * 0.16)
		var points := PackedVector2Array()
		for point_index in range(17):
			var angle := TAU * float(point_index) / 16.0
			points.append(Vector2(cos(angle) * (12.0 + index * 9.0), sin(angle) * (7.0 + index * 5.0)))
		ring.points = points
		revelation.add_child(ring)
		var ring_tween := create_tween().set_parallel(true)
		ring.scale = Vector2(0.25, 0.25)
		ring_tween.tween_property(ring, "scale", Vector2(1.35, 1.35), 0.2 + index * 0.035)
		ring_tween.tween_property(ring, "modulate:a", 0.0, 0.24 + index * 0.035)
	var cleanup := create_tween()
	cleanup.tween_interval(0.38)
	cleanup.tween_callback(revelation.queue_free)

func take_damage(
	amount: int,
	source_direction: float,
	attack_id: StringName = &"environment",
	tags: PackedStringArray = PackedStringArray(["environment"]),
	source_kind: String = "environment"
) -> bool:
	# Parry (animacoes/pixellab): na janela ativa da guarda alta o golpe é
	# negado antes de qualquer outra regra — nem o óbulo de Caronte é
	# consumido por um acerto aparado. Sem riposte por enquanto: o retorno é
	# só a negação, o clarão dourado e o hit stop; atordoar o agressor é
	# decisão futura, quando houver quadros de resposta.
	if state == PlayerState.PARRY and action_elapsed >= PARRY_ACTIVE_START and action_elapsed <= PARRY_ACTIVE_END:
		parried.emit(attack_id)
		invulnerability = 0.6
		get_node("/root/FeedbackDirector").hit_stop(0.05, 0.03)
		sprite.modulate = Color(1.0, 0.85, 0.4)
		var parry_flash := create_tween()
		parry_flash.tween_property(sprite, "modulate", Color.WHITE, 0.2)
		return false
	if amount >= health and _passive_relics.has("charon_obol") and not _obol_spent and invulnerability <= 0.0:
		_obol_spent = true
		health = 1
		invulnerability = 1.0
		damage_received.emit(amount)
		combat_damage_received.emit(amount, attack_id, tags, source_kind)
		audio_router.play_hurt(hurt_audio, amount)
		_set_state(PlayerState.HURT)
		return true
	if not resources.receive_damage(amount):
		return false
	get_node("/root/FeedbackDirector").hit_stop(0.06 + minf(float(amount), 6.0) * 0.006, 0.045)
	_publish_vitals()
	damage_received.emit(amount)
	combat_damage_received.emit(amount, attack_id, tags, source_kind)
	audio_router.play_hurt(hurt_audio, amount)
	if is_dead:
		velocity = Vector2.ZERO
		_set_state(PlayerState.DEAD)
		died.emit()
		return true
	invulnerability = 0.55
	velocity.x = source_direction * 210.0
	_set_state(PlayerState.HURT)
	sprite.modulate = Color(1.0, 0.38, 0.55)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.16)
	return true

func resolve_combat_hit(request: CombatHitRequest) -> CombatHitResult:
	var source_kind := "unknown"
	if request.source != null:
		if not request.source.scene_file_path.is_empty():
			source_kind = request.source.scene_file_path.get_file().trim_suffix(".tscn")
		elif request.source.get_script() != null:
			source_kind = str(request.source.get_script().resource_path).get_file().trim_suffix(".gd")
	return CombatHitResultScript.hit(request.damage) if take_damage(
		request.damage,
		request.direction,
		request.attack_id,
		request.tags,
		source_kind
	) else CombatHitResultScript.ignored()

func respawn(at_position: Vector2) -> void:
	global_position = at_position
	velocity = Vector2.ZERO
	resources.restore_full(1.0)
	_obol_spent = false
	_set_state(PlayerState.IDLE)
	sprite.modulate = Color.WHITE
	_publish_vitals(true)

func rest_at_checkpoint() -> void:
	# Descanso não é morte: preserva posição e identidade, mas encerra qualquer
	# ação transitória e restaura o contrato de recursos para a próxima rota.
	velocity = Vector2.ZERO
	resources.restore_full(0.2)
	_obol_spent = false
	_set_state(PlayerState.IDLE)
	sprite.modulate = Color.WHITE
	_publish_vitals(true)

func start_dash(cost: float = 4.0, use_echo_passage: bool = false) -> void:
	if not resources.spend(cost):
		return
	_publish_vitals()
	_echo_passage_active = use_echo_passage
	dash_remaining = DASH_TIME
	invulnerability = maxf(invulnerability, DASH_TIME + 0.04)
	dash_afterimage_remaining = 0.0
	_set_state(PlayerState.DASH)
	_play_local_audio(dash_audio)

func _spawn_air_execution_impact(offset: Vector2) -> void:
	var impact := Node2D.new()
	impact.position = offset
	impact.z_index = 8
	add_child(impact)
	for index in range(7):
		var shard := Line2D.new()
		var spread := lerpf(-1.08, 0.18, float(index) / 6.0)
		var direction := Vector2(cos(spread) * facing, sin(spread))
		shard.width = 1.5 if index % 2 == 0 else 1.0
		shard.default_color = Color(0.48, 0.91, 1.0, 0.88)
		shard.points = PackedVector2Array([Vector2.ZERO, direction * (12.0 + index * 3.0)])
		impact.add_child(shard)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(impact, "scale", Vector2(1.55, 1.18), 0.13)
	tween.tween_property(impact, "modulate:a", 0.0, 0.2).set_delay(0.05)
	tween.chain().tween_callback(impact.queue_free)

func _on_landed(fall_speed: float = 0.0) -> void:
	_mobility_visual = ""
	_marble_wings_spent = false
	_set_state(PlayerState.LAND)
	_play_local_audio(land_audio)
	# O peso do pouso escala com a velocidade da queda (Fase 2/assets):
	# quedas curtas mal marcam; quedas longas afundam mais, soltam mais poeira
	# e avisam mais forte quem escuta o sinal `landed`. LANDING_TIME não muda.
	var landing_weight := clampf((fall_speed - 240.0) / 700.0, 0.0, 1.0)
	var impact_intensity := 4.0 + landing_weight * 5.0
	landed.emit(global_position, impact_intensity)
	_spawn_landing_dust(landing_weight)
	var squash := create_tween()
	sprite.scale = Vector2(1.12 + landing_weight * 0.05, 0.86 - landing_weight * 0.06) * VISUAL_SCALE
	squash.tween_property(sprite, "scale", Vector2.ONE * VISUAL_SCALE, 0.12)

func _play_local_audio(audio_player: AudioStreamPlayer) -> void:
	audio_router.play_one_shot(audio_player)

func _on_presentation_frame_entered(animation_name: StringName, frame_index: int) -> void:
	audio_router.on_frame_entered(self, animation_name, frame_index, step_audio)

func _spawn_afterimage() -> void:
	var ghost := Sprite2D.new()
	ghost.texture = sprite.texture
	ghost.global_position = sprite.global_position
	ghost.flip_h = sprite.flip_h
	ghost.scale = sprite.scale
	ghost.modulate = Color(0.28, 0.88, 1.0, 0.42)
	ghost.z_index = sprite.z_index - 1
	ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	get_parent().add_child(ghost)
	var fade := create_tween()
	fade.tween_property(ghost, "modulate:a", 0.0, 0.16)
	fade.tween_callback(ghost.queue_free)

func _spawn_landing_dust(landing_weight: float = 0.0) -> void:
	var dust := Node2D.new()
	dust.global_position = global_position + Vector2(0.0, -2.0)
	dust.z_index = -1
	get_parent().add_child(dust)
	var chip_count := 5 + int(landing_weight * 6.0)
	var spread := 24.0 + landing_weight * 22.0
	for index in range(chip_count):
		var chip := Polygon2D.new()
		var size := randf_range(1.2, 3.4)
		chip.polygon = PackedVector2Array([Vector2(-size, 0.0), Vector2(0.0, -size), Vector2(size, 0.0)])
		chip.color = Color(0.48, 0.62, 0.63, 0.75)
		chip.position = Vector2(randf_range(-11.0, 11.0), randf_range(-2.0, 3.0))
		dust.add_child(chip)
		var tween := create_tween().set_parallel(true)
		tween.tween_property(chip, "position", chip.position + Vector2(randf_range(-spread, spread), randf_range(-7.0, -18.0)), 0.22)
		tween.tween_property(chip, "modulate:a", 0.0, 0.24)
	var cleanup := create_tween()
	cleanup.tween_interval(0.28)
	cleanup.tween_callback(dust.queue_free)

func spawn_effect(texture: Texture2D, offset: Vector2, effect_scale: Vector2, lifetime: float) -> void:
	var effect := Sprite2D.new()
	effect.texture = texture
	effect.position = offset
	effect.scale = effect_scale
	effect.flip_h = facing < 0.0
	effect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(effect)
	var tween := create_tween()
	tween.tween_property(effect, "scale", effect_scale * 1.22, lifetime)
	tween.parallel().tween_property(effect, "modulate:a", 0.0, lifetime)
	tween.tween_callback(effect.queue_free)

func update_sprite(delta: float) -> void:
	presentation_clock.update(self, delta)

func get_vfx_socket(socket_name: StringName) -> Marker2D:
	return vfx_sockets.get_node_or_null(String(socket_name)) as Marker2D

func _current_attack_frames() -> Array:
	return presentation_clock.current_attack_frames(self)

func _attack_frame_index() -> int:
	return presentation_clock.attack_frame_index(self)

func _attack_pose_profile() -> Dictionary:
	return presentation_clock.attack_pose_profile(self)
