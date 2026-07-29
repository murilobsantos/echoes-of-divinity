extends Node2D

@onready var player: CharacterBody2D = $World/Player
@onready var return_gate: Area2D = $World/ReturnGate
@onready var shrine: Area2D = $World/GardenShrine
@onready var sanctuary_gate: Area2D = $World/SanctuaryGate
@onready var hud: GameHud = $CanvasLayer/GameHUD
@onready var sentinel: CharacterBody2D = $World/MarbleSentinel
@onready var camera = $World/Player/Camera2D
@onready var game_state: Node = get_node("/root/GameState")
@onready var memory_shard: Area2D = $World/MemoryShard
@onready var echo_child: Area2D = $World/EchoChild
@onready var child_dialogue: Control = $CanvasLayer/NpcDialogue
@onready var child_dialogue_text: Label = $CanvasLayer/NpcDialogue/Text

var is_respawning := false
var sentinel_cleared := false
var near_memory_shard := false
var near_echo_child := false
var child_dialogue_open := false
const MEMORY_SHARD_ID := "gardens_root_memory"
const ECHO_CHILD_ID := "gardens_echo_child"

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
	memory_shard.body_entered.connect(_on_memory_shard_entered)
	memory_shard.body_exited.connect(_on_memory_shard_exited)
	echo_child.body_entered.connect(_on_echo_child_entered)
	echo_child.body_exited.connect(_on_echo_child_exited)
	player.attack_connected.connect(_on_player_attack_connected)
	player.echo_connected.connect(_on_echo_connected)
	player.damage_received.connect(_on_player_damage_received)
	sentinel.defeated.connect(_on_sentinel_defeated)
	sentinel.attack_telegraphed.connect(_on_sentinel_telegraph)
	sentinel.attack_landed.connect(_on_sentinel_impact)
	player.died.connect(_on_player_died)
	player.landed.connect(_on_player_landed)
	_spawn_garden_ambience()
	_prepare_memory_shard()
	_prepare_echo_child()

func _process(_delta: float) -> void:
	camera.set_look_direction(player.facing)
	if child_dialogue_open:
		if EodInput.interact_just_pressed():
			_close_echo_child_dialogue()
		return
	if near_echo_child and EodInput.interact_just_pressed():
		_open_echo_child_dialogue()
	elif near_memory_shard and EodInput.interact_just_pressed():
		_collect_memory_shard()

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

func _prepare_memory_shard() -> void:
	# A recompensa escondida entre raízes é narrativa e persistente: não infla
	# números, mas torna a exploração parte da memória do Vaso.
	if game_state.call("has_collectible", MEMORY_SHARD_ID):
		memory_shard.queue_free()
		return
	var pulse := create_tween().set_loops()
	pulse.tween_property(memory_shard, "scale", Vector2(1.18, 1.18), 0.72)
	pulse.tween_property(memory_shard, "scale", Vector2.ONE, 0.72)

func _prepare_echo_child() -> void:
	# NPC de uma fala: ele não explica o mundo, só devolve a escolha do Eco ao
	# jogador. O pequeno movimento confirma que é uma presença, não um prop.
	var bob := create_tween().set_loops()
	bob.tween_property(echo_child, "position:y", echo_child.position.y - 3.0, 1.5)
	bob.tween_property(echo_child, "position:y", echo_child.position.y, 1.5)
	if game_state.call("has_collectible", ECHO_CHILD_ID):
		echo_child.modulate = Color(0.7, 0.8, 0.8, 0.82)

func _on_memory_shard_entered(body: Node2D) -> void:
	if body != player:
		return
	near_memory_shard = true
	hud.set_prompt("E · ouvir a raiz presa no mármore")

func _on_memory_shard_exited(body: Node2D) -> void:
	if body != player:
		return
	near_memory_shard = false
	if not game_state.call("has_collectible", MEMORY_SHARD_ID):
		hud.set_prompt("Jardins Mortos · a Sentinela guarda a passagem oriental")

func _on_echo_child_entered(body: Node2D) -> void:
	if body != player:
		return
	near_echo_child = true
	hud.set_prompt("E · falar com a Criança dos Ecos")

func _on_echo_child_exited(body: Node2D) -> void:
	if body != player:
		return
	near_echo_child = false
	if not child_dialogue_open:
		hud.set_prompt("Jardins Mortos · o santuário repousa entre as raízes")

func _open_echo_child_dialogue() -> void:
	child_dialogue_open = true
	player.controls_locked = true
	child_dialogue.visible = true
	var echo_name := str(game_state.profile.get("echo", "Nenhum"))
	var line := "\"Você ainda escuta o vazio entre um passo e outro.\""
	match echo_name:
		"Ordem":
			line = "\"Não chame de dever aquilo que você teme soltar.\""
		"Memória":
			line = "\"Toda lembrança quer vestir a sua máscara.\""
		"Liberdade":
			line = "\"Correr não é o mesmo que escolher um caminho.\""
	child_dialogue_text.text = "CRIANÇA DOS ECOS\n\n%s\n\n[E] guardar a voz" % line
	hud.set_prompt("E · guardar a voz")

func _close_echo_child_dialogue() -> void:
	game_state.call("collect", ECHO_CHILD_ID)
	child_dialogue_open = false
	child_dialogue.visible = false
	player.controls_locked = false
	echo_child.modulate = Color(0.7, 0.8, 0.8, 0.82)
	hud.set_prompt("A criança volta ao silêncio. A Sentinela guarda o leste.")

func _collect_memory_shard() -> void:
	if not game_state.call("collect", MEMORY_SHARD_ID):
		return
	near_memory_shard = false
	hud.set_prompt("MEMÓRIA · ‘As raízes cresceram para dentro do mármore.’")
	_shake_camera(2.0)
	var fade := create_tween()
	fade.tween_property(memory_shard, "modulate:a", 0.0, 0.3)
	fade.tween_callback(memory_shard.queue_free)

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
