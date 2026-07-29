extends Node2D

## Abertura pública da vertical slice. O chefe continua na Câmara de QA até o
## Santuário Final ter sua própria cena; tutorial e clímax não dividem mais o
## mesmo fluxo jogável.

const GARDENS_SCENE := "res://godot/scenes/gardens_dead.tscn"

@onready var player: CharacterBody2D = $World/Player
@onready var hud: GameHud = $CanvasLayer/GameHUD
@onready var altar: Area2D = $World/EchoAltar
@onready var exit_gate: Area2D = $World/GardensExit
@onready var memory_shard: Area2D = $World/MemoryShard
@onready var dialogue: Control = $CanvasLayer/Dialogue
@onready var dialogue_text: Label = $CanvasLayer/Dialogue/Text
@onready var intro: Control = $CanvasLayer/Intro
@onready var camera: CameraDirector = $World/Player/Camera2D
@onready var ambient: AudioStreamPlayer = $Audio/Ambient
@onready var swing: AudioStreamPlayer = $Audio/Swing
@onready var impact: AudioStreamPlayer = $Audio/Impact
@onready var hurt: AudioStreamPlayer = $Audio/Hurt
@onready var game_state: Node = get_node("/root/GameState")

var near_altar := false
var dialogue_open := false
var is_respawning := false
var near_memory_shard := false
const MEMORY_SHARD_ID := "chamber_crown_memory"

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("080b18"))
	# A Câmara é deliberadamente curta: câmera e saída terminam antes do antigo
	# corredor de chefe, que não participa desta experiência pública.
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 1120
	camera.limit_bottom = 360
	altar.body_entered.connect(_on_altar_body_entered)
	altar.body_exited.connect(_on_altar_body_exited)
	exit_gate.body_entered.connect(_on_exit_gate_entered)
	memory_shard.body_entered.connect(_on_memory_shard_entered)
	memory_shard.body_exited.connect(_on_memory_shard_exited)
	player.attack_active.connect(func(_o, _f, _d): swing.play())
	player.attack_connected.connect(func(_damage): _impact(3.0))
	player.echo_connected.connect(func(_echo, _damage): _impact(5.0))
	player.damage_received.connect(func(_amount): hurt.play(); camera.add_impact(4.0))
	player.landed.connect(func(_position, intensity): camera.add_impact(intensity))
	player.died.connect(_on_player_died)
	player.set_echo(str(game_state.profile.get("echo", "Nenhum")))
	hud.bind_player(player)
	hud.set_area("Câmara do Despertar")
	player.global_position = game_state.get_checkpoint(scene_file_path, Vector2(130.0, 240.0))
	if game_state.has_collectible(MEMORY_SHARD_ID):
		memory_shard.queue_free()
	ambient.play()
	player.controls_locked = true
	call_deferred("_play_opening")

func _play_opening() -> void:
	await get_tree().create_timer(0.8).timeout
	var fade := create_tween()
	fade.tween_property(intro, "modulate:a", 0.0, 1.1)
	await fade.finished
	intro.visible = false
	player.controls_locked = false
	hud.set_prompt("A/D mover · Espaço pular · atravesse a ruína")

func _process(_delta: float) -> void:
	camera.set_look_direction(player.facing)
	if dialogue_open:
		var choice := EodInput.selected_echo()
		if not choice.is_empty():
			_choose_echo(choice)
		return
	if near_altar and EodInput.interact_just_pressed():
		_open_altar()
	elif near_memory_shard and EodInput.interact_just_pressed():
		_collect_memory_shard()

func _on_altar_body_entered(body: Node2D) -> void:
	if body == player:
		near_altar = true
		hud.set_prompt("E · ouvir o Eco preso no altar")

func _on_altar_body_exited(body: Node2D) -> void:
	if body == player:
		near_altar = false
		if not dialogue_open:
			hud.set_prompt("F atacar · E no altar · Q usa o Eco escolhido")

func _open_altar() -> void:
	dialogue_open = true
	player.controls_locked = true
	dialogue.visible = true
	dialogue_text.text = "A coroa não tem dono. O Vaso pode carregar apenas um Eco.\n\n[1] ORDEM — ruptura frontal e peso\n[2] MEMÓRIA — revelação em área\n[3] LIBERDADE — dash e vento\n\nEscolha o que responde à máscara."
	hud.set_prompt("1 · Ordem     2 · Memória     3 · Liberdade")

func _choose_echo(echo_name: String) -> void:
	player.set_echo(echo_name)
	game_state.set_echo(echo_name)
	game_state.set_checkpoint(scene_file_path, altar.global_position + Vector2(-78.0, 0.0))
	dialogue_open = false
	dialogue.visible = false
	player.controls_locked = false
	hud.set_prompt("Eco de %s aceito · siga a luz para os Jardins Mortos" % echo_name)
	impact.play()
	camera.add_impact(3.0)

func _on_exit_gate_entered(body: Node2D) -> void:
	if body != player:
		return
	if str(game_state.profile.get("echo", "Nenhum")) == "Nenhum":
		hud.set_prompt("A passagem não reconhece um Vaso vazio.")
		return
	game_state.set_checkpoint(GARDENS_SCENE, Vector2(108.0, 240.0))
	get_tree().change_scene_to_file(GARDENS_SCENE)

func _on_memory_shard_entered(body: Node2D) -> void:
	if body == player:
		near_memory_shard = true
		hud.set_prompt("E · tocar a inscrição no mármore")

func _on_memory_shard_exited(body: Node2D) -> void:
	if body == player:
		near_memory_shard = false
		if not dialogue_open:
			hud.set_prompt("F atacar · E no altar · Q usa o Eco escolhido")

func _collect_memory_shard() -> void:
	if not game_state.collect(MEMORY_SHARD_ID):
		return
	near_memory_shard = false
	impact.play()
	camera.add_impact(2.0)
	hud.set_prompt("MEMÓRIA: ‘A coroa nunca teve dono.’")
	memory_shard.queue_free()

func _impact(strength: float) -> void:
	impact.play()
	camera.add_impact(strength)

func _on_player_died() -> void:
	if is_respawning:
		return
	is_respawning = true
	hud.set_prompt("O Vaso se desfaz. O altar chama de volta...")
	await get_tree().create_timer(1.15).timeout
	player.respawn(game_state.get_checkpoint(scene_file_path, Vector2(130.0, 240.0)))
	hud.set_prompt("A/D mover · Espaço pular · F atacar · E no altar")
	is_respawning = false
