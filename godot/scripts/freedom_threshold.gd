extends Node2D

## Limiar — quinta sala da Catedral da Ordem.
##
## Tema: contemplação pós-chefe. Depois do Santuário, o templo respira: uma
## ponte votiva sobre o vazio, pêndulos de Prometeu marcando o ritmo da
## travessia, vento e poeira violeta. Poucos inimigos (uma Harpia de Mármore),
## um relicário opcional no mirante e o portão selado para as regiões futuras.
## A porta ocidental retorna ao Santuário. O Eco da Liberdade concede dash
## extra (sem custo de energia) nesta área; os demais Ecos gerenciam energia.

const SANCTUARY_SCENE := "res://godot/scenes/sanctuary_final.tscn"
const ROOM_ID := "limiar"

@onready var player: CharacterBody2D = $World/Player
@onready var hud: GameHud = $CanvasLayer/GameHUD
@onready var return_gate: Area2D = $World/ReturnGate
@onready var future_gate: Area2D = $World/FutureGate
@onready var shrine: Area2D = $World/ThresholdShrine
@onready var wind_area: Area2D = $World/WindArea
@onready var order_passage: OrderSealBridge = $World/LowerOrderPassage
@onready var optional_reward: Area2D = $World/OptionalReward
@onready var fall_zone: Area2D = $World/FallZone
@onready var dialogue: Control = $CanvasLayer/Dialogue
@onready var dialogue_text: Label = $CanvasLayer/Dialogue/Text
@onready var camera: CameraDirector = $World/Player/Camera2D
@onready var ambient: AudioStreamPlayer = $Audio/WindAmbient
@onready var world_impact: AudioStreamPlayer = $Audio/WorldImpact
@onready var game_state: Node = get_node("/root/GameState")

var is_respawning := false
var near_reward := false
var wind_active := false
var dash_cooldown_reduction := false

const OPTIONAL_COLLECTIBLE_ID := "freedom_wind_relic"

func _ready() -> void:
	game_state.visit_room(ROOM_ID)
	RenderingServer.set_default_clear_color(Color("0c0a18"))
	camera.limit_left = 0
	camera.limit_top = -80
	camera.limit_right = 1280
	camera.limit_bottom = 440

	player.set_echo(str(game_state.profile.get("echo", "Nenhum")))
	hud.bind_player(player)
	hud.set_area("Limiar")

	# Entrada vinda do Arquivo (pela esquerda)
	player.global_position = game_state.get_checkpoint(scene_file_path, Vector2(80.0, 298.0))

	# Se já coletou, remove
	if game_state.has_collectible(OPTIONAL_COLLECTIBLE_ID):
		optional_reward.queue_free()

	# Eco da Liberdade: dash sem custo de energia neste limiar
	if str(game_state.profile.get("echo", "Nenhum")) == "Liberdade":
		dash_cooldown_reduction = true

	# Conecta sinais
	return_gate.body_entered.connect(_on_return_gate_entered)
	future_gate.body_entered.connect(_on_future_gate_entered)
	shrine.body_entered.connect(_on_shrine_entered)
	wind_area.body_entered.connect(_on_wind_entered)
	wind_area.body_exited.connect(_on_wind_exited)
	optional_reward.body_entered.connect(_on_reward_entered)
	optional_reward.body_exited.connect(_on_reward_exited)
	fall_zone.body_entered.connect(_on_fall_zone_entered)

	player.attack_connected.connect(func(_damage): camera.add_impact(3.0))
	player.echo_connected.connect(func(_echo, _damage): camera.add_impact(5.0))
	player.damage_received.connect(func(_amount): camera.add_impact(4.0))
	player.landed.connect(func(_position, intensity): camera.add_impact(intensity))
	player.died.connect(_on_player_died)

	# Poeira de vento e fragmentos de pedra
	_spawn_wind_ambience()

	if DisplayServer.get_name() != "headless":
		ambient.play()
	if order_passage.is_materialized:
		hud.set_prompt("ORDEM · o selo recompôs a passagem inferior")
	else:
		hud.set_prompt("Limiar · o templo respira além do santuário")

func _exit_tree() -> void:
	for audio_player in [ambient, world_impact]:
		audio_player.stop()
		audio_player.stream = null

func _process(_delta: float) -> void:

	if near_reward and EodInput.interact_just_pressed():
		_collect_reward()

	# Vento altera a física do dash (empurra)
	if wind_active and player.dash_remaining <= 0.0:
		# Vento leve empurrando o jogador para a direita
		if absf(player.velocity.x) > 10.0:
			var wind_force := Vector2(18.0, -4.0)
			player.velocity += wind_force

func _on_return_gate_entered(body: Node2D) -> void:
	if body != player:
		return
	game_state.set_checkpoint(SANCTUARY_SCENE, Vector2(1150.0, 298.0))
	game_state.transition_to("santuario", ROOM_ID, SANCTUARY_SCENE)

func _on_future_gate_entered(body: Node2D) -> void:
	if body != player:
		return
	# Saída para regiões futuras (Biblioteca, Jardins...): selada nesta demo.
	# O portão existe como promessa de expansão, não como transição.
	hud.set_prompt("Além do Limiar, o templo ainda dorme. As próximas regiões aguardam.")

func _on_shrine_entered(body: Node2D) -> void:
	if body != player:
		return
	game_state.set_checkpoint(scene_file_path, player.global_position)
	hud.set_prompt("O vento reconhece você. Checkpoint salvo.")

func _on_wind_entered(body: Node2D) -> void:
	if body == player:
		wind_active = true
		var echo := str(game_state.profile.get("echo", "Nenhum"))
		if echo == "Liberdade":
			hud.set_prompt("O vento obedece ao Eco da Liberdade. Seu dash é gratuito aqui.")
		elif echo == "Ordem":
			hud.set_prompt("A geometria reconhece a Ordem. A passagem inferior está estável.")
		else:
			hud.set_prompt("O vento desloca seu arco. Avance entre os pêndulos; o dash amplia a margem.")

func _on_wind_exited(body: Node2D) -> void:
	if body == player:
		wind_active = false

func _on_reward_entered(body: Node2D) -> void:
	if body == player:
		near_reward = true
		hud.set_prompt("{interact} · recolher o fragmento na ruína")

func _on_reward_exited(body: Node2D) -> void:
	if body == player:
		near_reward = false

func _collect_reward() -> void:
	if not game_state.collect(OPTIONAL_COLLECTIBLE_ID):
		return
	near_reward = false
	_play_world_impact(3.0)
	camera.add_impact(3.0)
	hud.set_prompt("RELÍQUIA · ‘Asa de Hermes — um fragmento de mensageiro divino, leve como promessa.’")
	optional_reward.queue_free()

func _play_world_impact(weight: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	world_impact.pitch_scale = clampf(1.08 - weight * 0.035, 0.8, 1.04)
	world_impact.play()

func _on_fall_zone_entered(body: Node2D) -> void:
	if body != player or is_respawning:
		return
	player.take_damage(
		player.health,
		0.0,
		&"freedom_fall_zone",
		PackedStringArray(["hazard", "fall", "fatal"]),
		"freedom_threshold"
	)

func _spawn_wind_ambience() -> void:
	# Partículas de vento invisível: traços brancos-azulados cruzando a tela
	for index in range(12):
		var streak := Line2D.new()
		streak.width = randf_range(0.5, 1.2)
		var alpha := randf_range(0.08, 0.22)
		streak.default_color = Color(0.68, 0.82, 0.92, alpha)
		var start_x := randf_range(0.0, 1280.0)
		var start_y := randf_range(40.0, 400.0)
		var length := randf_range(40.0, 120.0)
		streak.points = PackedVector2Array([
			Vector2(start_x, start_y),
			Vector2(start_x + length, start_y - randf_range(4.0, 16.0)),
		])
		streak.z_index = -3
		$World.add_child(streak)
		var move_tween := create_tween().set_loops()
		move_tween.tween_property(streak, "position", Vector2(-1280.0, 0.0), randf_range(3.0, 6.0))
		move_tween.tween_property(streak, "position", Vector2(1280.0, 0.0), 0.0)

	# Poeira violeta do Eco da Liberdade viaja com o vento, na mesma direcao
	# dos tracos: a cor comunica o Eco da sala sem tocar em gameplay.
	for index in range(10):
		var mote := Polygon2D.new()
		var size := randf_range(0.6, 1.4)
		mote.polygon = PackedVector2Array([
			Vector2(-size, 0.0), Vector2(0.0, -size),
			Vector2(size, 0.0), Vector2(0.0, size),
		])
		mote.color = Color(0.6, 0.5, 0.85, randf_range(0.14, 0.3)) if index % 2 else Color(0.55, 0.48, 0.78, randf_range(0.1, 0.22))
		mote.position = Vector2(randf_range(0.0, 1280.0), randf_range(60.0, 380.0))
		mote.z_index = -3
		$World.add_child(mote)
		var wind_tween := create_tween().set_loops()
		wind_tween.tween_property(mote, "position:x", -100.0, randf_range(4.0, 7.0))
		wind_tween.tween_property(mote, "position:x", 1380.0, 0.0)

func _on_player_died() -> void:
	if is_respawning:
		return
	is_respawning = true
	player.controls_locked = true
	hud.set_prompt("O vento leva você de volta...")
	await get_tree().create_timer(1.0).timeout
	game_state.return_to_checkpoint()
