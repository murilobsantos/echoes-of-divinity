extends Node2D

@onready var player: CharacterBody2D = $World/Player
@onready var return_gate: Area2D = $World/ReturnGate
@onready var shrine: Area2D = $World/GardenShrine
@onready var hint: Label = $CanvasLayer/HUD/Hint
@onready var sentinel: CharacterBody2D = $World/MarbleSentinel
@onready var camera: Camera2D = $World/Player/Camera2D
@onready var game_state: Node = get_node("/root/GameState")

var is_respawning := false
var shake_strength := 0.0

func _ready() -> void:
	var saved_profile: Dictionary = game_state.get("profile")
	player.set_echo(str(saved_profile.get("echo", "Nenhum")))
	player.global_position = game_state.call("get_checkpoint", scene_file_path, Vector2(108.0, 240.0))
	$World/Player/Camera2D.limit_right = 1600
	return_gate.body_entered.connect(_on_return_gate_entered)
	shrine.body_entered.connect(_on_shrine_entered)
	player.attack_active.connect(_resolve_player_attack)
	player.echo_ability_active.connect(_resolve_echo_ability)
	player.damage_received.connect(_on_player_damage_received)
	sentinel.defeated.connect(_on_sentinel_defeated)
	sentinel.attack_telegraphed.connect(_on_sentinel_telegraph)
	sentinel.attack_landed.connect(_on_sentinel_impact)
	player.died.connect(_on_player_died)
	player.landed.connect(_on_player_landed)
	_spawn_garden_ambience()

func _process(delta: float) -> void:
	if shake_strength > 0.0:
		camera.offset = Vector2(randf_range(-shake_strength, shake_strength), randf_range(-shake_strength, shake_strength))
		shake_strength = move_toward(shake_strength, 0.0, 36.0 * delta)
	else:
		camera.offset = Vector2.ZERO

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

func _resolve_player_attack(origin: Vector2, facing: float, damage: int) -> void:
	_resolve_damage(origin, facing, damage, 124.0, false)

func _resolve_echo_ability(origin: Vector2, facing: float, _echo_name: String, damage: int, reach: float, hit_behind: bool) -> void:
	_resolve_damage(origin, facing, damage, reach, hit_behind)

func _resolve_damage(origin: Vector2, facing: float, damage: int, reach: float, hit_behind: bool) -> void:
	for enemy_node in get_tree().get_nodes_in_group("enemies"):
		var enemy := enemy_node as Node2D
		if enemy == null or bool(enemy.get("is_defeated")):
			continue
		var distance_x := enemy.global_position.x - origin.x
		var in_front := distance_x * facing > -8.0
		if (hit_behind or in_front) and absf(distance_x) < reach and absf(enemy.global_position.y - origin.y) < 110.0:
			enemy.call("take_hit", facing, damage)

func _on_sentinel_defeated(_sentinel: CharacterBody2D) -> void:
	hint.text = "A Sentinela de Mármore silencia. As raízes se abrem adiante."
	_shake_camera(5.0)

func _on_sentinel_telegraph() -> void:
	hint.text = "A Sentinela ergue o punho. Afaste-se."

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
	shake_strength = maxf(shake_strength, strength)

func _on_player_died() -> void:
	if is_respawning:
		return
	is_respawning = true
	hint.text = "As raízes recolhem o Vaso..."
	await get_tree().create_timer(1.0).timeout
	player.respawn(game_state.call("get_checkpoint", scene_file_path, Vector2(108.0, 240.0)))
	hint.text = "Jardins Mortos · retorne à esquerda quando desejar"
	is_respawning = false
