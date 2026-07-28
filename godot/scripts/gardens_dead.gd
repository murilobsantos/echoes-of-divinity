extends Node2D

@onready var player: CharacterBody2D = $World/Player
@onready var return_gate: Area2D = $World/ReturnGate
@onready var shrine: Area2D = $World/GardenShrine
@onready var sanctuary_gate: Area2D = $World/SanctuaryGate
@onready var hud: GameHud = $CanvasLayer/GameHUD
@onready var sentinel: CharacterBody2D = $World/MarbleSentinel
@onready var camera = $World/Player/Camera2D
@onready var game_state: Node = get_node("/root/GameState")

var is_respawning := false
var sentinel_cleared := false

func _ready() -> void:
	var saved_profile: Dictionary = game_state.get("profile")
	player.set_echo(str(saved_profile.get("echo", "Nenhum")))
	hud.bind_player(player)
	hud.set_area("Jardins Mortos")
	hud.set_prompt("Jardins Mortos · retorne à esquerda quando desejar")
	player.global_position = game_state.call("get_checkpoint", scene_file_path, Vector2(108.0, 240.0))
	$World/Player/Camera2D.limit_right = 1600
	return_gate.body_entered.connect(_on_return_gate_entered)
	shrine.body_entered.connect(_on_shrine_entered)
	sanctuary_gate.body_entered.connect(_on_sanctuary_gate_entered)
	player.attack_connected.connect(_on_player_attack_connected)
	player.echo_connected.connect(_on_echo_connected)
	player.damage_received.connect(_on_player_damage_received)
	sentinel.defeated.connect(_on_sentinel_defeated)
	sentinel.attack_telegraphed.connect(_on_sentinel_telegraph)
	sentinel.attack_landed.connect(_on_sentinel_impact)
	player.died.connect(_on_player_died)
	player.landed.connect(_on_player_landed)
	_spawn_garden_ambience()

func _process(_delta: float) -> void:
	camera.set_look_direction(player.facing)

func _on_return_gate_entered(body: Node2D) -> void:
	if body != player:
		return
	game_state.call("set_checkpoint", "res://godot/scenes/vertical_slice.tscn", Vector2(1120.0, 240.0))
	get_tree().change_scene_to_file("res://godot/scenes/vertical_slice.tscn")

func _on_shrine_entered(body: Node2D) -> void:
	if body != player:
		return
	game_state.call("set_checkpoint", scene_file_path, Vector2(690.0, 240.0))
	hud.set_prompt("A raiz recorda seu nome. Checkpoint salvo.")

func _on_sanctuary_gate_entered(body: Node2D) -> void:
	if body != player:
		return
	if not sentinel_cleared:
		hud.set_prompt("As raízes não cedem enquanto a Sentinela vigia.")
		return
	game_state.call("set_checkpoint", "res://godot/scenes/sanctuary_final.tscn", Vector2(150.0, 240.0))
	get_tree().change_scene_to_file("res://godot/scenes/sanctuary_final.tscn")

func _on_player_attack_connected(damage: int) -> void:
	_shake_camera(3.0 if damage == 1 else 5.0)

func _on_echo_connected(echo_name: String, _damage: int) -> void:
	_shake_camera(5.0 if echo_name == "Ordem" else 3.0)

func _on_sentinel_defeated(_sentinel: CharacterBody2D) -> void:
	sentinel_cleared = true
	hud.set_prompt("A Sentinela de Mármore silencia. As raízes se abrem adiante.")
	_shake_camera(5.0)

func _on_sentinel_telegraph() -> void:
	hud.set_prompt("A Sentinela ergue o punho. Afaste-se.")

func _on_sentinel_impact() -> void:
	_shake_camera(4.0)

func _on_player_damage_received(_damage: int) -> void:
	_shake_camera(4.0)

func _on_player_landed(_position: Vector2, intensity: float) -> void:
	_shake_camera(intensity)

func _spawn_garden_ambience() -> void:
	# Motas ciano-violeta viajam lentamente entre as ruínas. São leves e não
	# participam da física; a cena não fica morta mesmo quando o Vaso está parado.
	for index in range(30):
		var mote := Polygon2D.new()
		var size := randf_range(0.7, 1.6)
		mote.polygon = PackedVector2Array([
			Vector2(-size, 0.0), Vector2(0.0, -size),
			Vector2(size, 0.0), Vector2(0.0, size),
		])
		mote.color = Color(0.38, 0.91, 0.84, randf_range(0.24, 0.62)) if index % 3 else Color(0.69, 0.48, 0.94, randf_range(0.18, 0.46))
		mote.position = Vector2(randf_range(0.0, 1600.0), randf_range(42.0, 284.0))
		mote.z_index = -2
		$World.add_child(mote)
		var drift := Vector2(randf_range(-80.0, 80.0), randf_range(-34.0, 28.0))
		var travel_time := randf_range(4.0, 8.0)
		var drift_tween := create_tween().set_loops()
		drift_tween.tween_property(mote, "position", mote.position + drift, travel_time)
		drift_tween.tween_property(mote, "position", mote.position, travel_time)

func _shake_camera(strength: float) -> void:
	camera.add_impact(strength)

func _on_player_died() -> void:
	if is_respawning:
		return
	is_respawning = true
	hud.set_prompt("As raízes recolhem o Vaso...")
	await get_tree().create_timer(1.0).timeout
	player.respawn(game_state.call("get_checkpoint", scene_file_path, Vector2(108.0, 240.0)))
	hud.set_prompt("Jardins Mortos · retorne à esquerda quando desejar")
	is_respawning = false
