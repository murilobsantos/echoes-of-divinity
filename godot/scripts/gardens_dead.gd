extends Node2D

@onready var player: CharacterBody2D = $World/Player
@onready var return_gate: Area2D = $World/ReturnGate
@onready var shrine: Area2D = $World/GardenShrine
@onready var hint: Label = $CanvasLayer/HUD/Hint
@onready var game_state: Node = get_node("/root/GameState")

var is_respawning := false

func _ready() -> void:
	var saved_profile: Dictionary = game_state.get("profile")
	player.set_echo(str(saved_profile.get("echo", "Nenhum")))
	player.global_position = game_state.call("get_checkpoint", scene_file_path, Vector2(108.0, 240.0))
	$World/Player/Camera2D.limit_right = 1600
	return_gate.body_entered.connect(_on_return_gate_entered)
	shrine.body_entered.connect(_on_shrine_entered)
	player.died.connect(_on_player_died)

func _on_return_gate_entered(body: Node2D) -> void:
	if body != player:
		return
	game_state.call("set_checkpoint", "res://godot/scenes/vertical_slice.tscn", Vector2(1120.0, 240.0))
	get_tree().change_scene_to_file("res://godot/scenes/vertical_slice.tscn")

func _on_shrine_entered(body: Node2D) -> void:
	if body != player:
		return
	game_state.call("set_checkpoint", scene_file_path, Vector2(690.0, 240.0))
	hint.text = "A raiz recorda seu nome. Checkpoint salvo."

func _on_player_died() -> void:
	if is_respawning:
		return
	is_respawning = true
	hint.text = "As raízes recolhem o Vaso..."
	await get_tree().create_timer(1.0).timeout
	player.respawn(game_state.call("get_checkpoint", scene_file_path, Vector2(108.0, 240.0)))
	hint.text = "Jardins Mortos · retorne à esquerda quando desejar"
	is_respawning = false
