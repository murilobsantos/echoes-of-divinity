extends Node2D

## Abertura pública da vertical slice. O chefe continua na Câmara de QA até o
## Santuário Final ter sua própria cena; tutorial e clímax não dividem mais o
## mesmo fluxo jogável.

const GARDENS_SCENE := "res://godot/scenes/gardens_dead.tscn"
const ROOM_ID := "chamber"

@onready var player: CharacterBody2D = $World/Player
@onready var hud: GameHud = $CanvasLayer/GameHUD
@onready var altar: Area2D = $World/EchoAltar
@onready var exit_gate: Area2D = $World/GardensExit
@onready var memory_shard: Area2D = $World/MemoryShard
@onready var oath_seal: BreakableOathSeal = $World/OathSeal
@onready var dialogue: Control = $CanvasLayer/Dialogue
@onready var dialogue_text: Label = $CanvasLayer/Dialogue/Text
@onready var intro: Control = $CanvasLayer/Intro
@onready var camera: CameraDirector = $World/Player/Camera2D
@onready var backdrop: Sprite2D = $Backdrop
@onready var ambient: AudioStreamPlayer = $Audio/Ambient
@onready var world_impact: AudioStreamPlayer = $Audio/WorldImpact
@onready var game_state: Node = get_node("/root/GameState")

var near_altar := false
var dialogue_open := false
var is_respawning := false
var near_memory_shard := false
const MEMORY_SHARD_ID := "chamber_crown_memory"
const OATH_SEAL_ID := "chamber_broken_oath_seal"

func _ready() -> void:
	game_state.visit_room(ROOM_ID)
	RenderingServer.set_default_clear_color(Color("080b18"))
	# Centralização explícita: o fundo recomposto (*-framed-640) cobre a faixa
	# jogável e nunca revela o clear color quando a câmera acompanha o Vaso
	# rumo aos Jardins. A porta âmbar do fundo fica dentro do alcance da
	# câmera (mundo x 987..1101, limite direito 1120).
	backdrop.position = Vector2(559.5, 0.0)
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
	oath_seal.broken.connect(_on_oath_seal_broken)
	get_node("/root/Accessibility").input_device_changed.connect(_on_input_device_changed)
	player.attack_connected.connect(func(_damage): camera.add_impact(3.0))
	player.echo_connected.connect(func(_echo, _damage): camera.add_impact(5.0))
	player.damage_received.connect(func(_amount): camera.add_impact(4.0))
	player.landed.connect(func(_position, intensity): camera.add_impact(intensity))
	player.died.connect(_on_player_died)
	player.set_echo(str(game_state.profile.get("echo", "Nenhum")))
	hud.bind_player(player)
	hud.set_area("Câmara do Despertar")
	player.global_position = game_state.get_checkpoint(scene_file_path, Vector2(130.0, 298.0))
	if game_state.has_collectible(MEMORY_SHARD_ID):
		memory_shard.queue_free()
	else:
		_animate_memory_shard()
	if game_state.has_collectible(OATH_SEAL_ID):
		oath_seal.disable_from_save()
	# O driver de áudio dummy do modo headless mantém o playback OGG vivo ao
	# encerrar `--quit-after`; smoke tests validam cena, não mixagem.
	if DisplayServer.get_name() != "headless":
		ambient.play()
	_spawn_chamber_ambience()
	player.controls_locked = true
	call_deferred("_play_opening")

func _animate_memory_shard() -> void:
	var relic := memory_shard.get_node("Relic") as Sprite2D
	# A relíquia permanece encaixada na ruína. Nenhum círculo flutuante a marca:
	# a própria coroa recebe uma variação mínima de luz material.
	var pulse := memory_shard.create_tween().set_loops()
	pulse.tween_property(relic, "modulate", Color(0.83, 0.8, 0.72, 0.96), 1.15).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(relic, "modulate", Color(1.0, 0.94, 0.76, 1.0), 1.15).set_trans(Tween.TRANS_SINE)

func _spawn_chamber_ambience() -> void:
	var ambience := Node2D.new()
	ambience.name = "ChamberAsh"
	ambience.z_index = 3
	$World.add_child(ambience)
	for index in range(28):
		var mote := Polygon2D.new()
		var size := randf_range(0.35, 0.9)
		mote.polygon = PackedVector2Array([
			Vector2(-size, 0.0), Vector2(0.0, -size),
			Vector2(size, 0.0), Vector2(0.0, size),
		])
		var is_amber := index % 7 == 0
		mote.color = Color(0.68, 0.48, 0.24, randf_range(0.12, 0.26)) if is_amber else Color(0.55, 0.58, 0.61, randf_range(0.09, 0.2))
		mote.position = Vector2(randf_range(22.0, 1098.0), randf_range(54.0, 282.0))
		ambience.add_child(mote)
		var drift := Vector2(randf_range(-22.0, 24.0), randf_range(-18.0, -6.0))
		var motion := create_tween().set_loops()
		motion.tween_property(mote, "position", mote.position + drift, randf_range(4.0, 7.0))
		motion.tween_property(mote, "position", mote.position, randf_range(4.0, 7.0))

func _play_opening() -> void:
	await get_tree().create_timer(0.8).timeout
	var fade := create_tween()
	fade.tween_property(intro, "modulate:a", 0.0, 1.1)
	await fade.finished
	intro.visible = false
	player.controls_locked = false
	hud.set_prompt("A/D ou LS mover · {jump} pular · atravesse a ruína")

func _process(_delta: float) -> void:
	if dialogue_open:
		var choice := EodInput.selected_echo()
		if not choice.is_empty():
			_choose_echo(choice)
		return
	if near_altar and EodInput.interact_just_pressed():
		_open_altar()
	elif near_memory_shard and EodInput.interact_just_pressed():
		_collect_memory_shard()

func _exit_tree() -> void:
	# Smoke tests e trocas de cena devem encerrar playbacks antes de liberar os
	# recursos OGG. Isso mantém o Output limpo e evita que teardown artificial
	# pareça vazamento real de gameplay.
	for audio_player in [ambient, world_impact]:
		if is_instance_valid(audio_player):
			audio_player.stop()
			audio_player.stream = null

func _on_altar_body_entered(body: Node2D) -> void:
	if body == player:
		near_altar = true
		hud.set_prompt("{interact} · ouvir o Eco preso no altar")

func _on_altar_body_exited(body: Node2D) -> void:
	if body == player:
		near_altar = false
		if not dialogue_open:
			hud.set_prompt("{attack} atacar · {interact} altar · {echo} Eco")

func _open_altar() -> void:
	dialogue_open = true
	player.controls_locked = true
	dialogue.visible = true
	_refresh_altar_bindings()
	hud.set_prompt("{choice_order} Ordem · {choice_memory} Memória · {choice_freedom} Liberdade")

func _on_input_device_changed(_is_gamepad: bool) -> void:
	if dialogue_open:
		_refresh_altar_bindings()

func _refresh_altar_bindings() -> void:
	dialogue_text.text = get_node("/root/Accessibility").format_binding_tokens(
		"A coroa não tem dono. O Vaso pode carregar apenas um Eco.\n\n[{choice_order}] ORDEM — ruptura frontal e peso\n[{choice_memory}] MEMÓRIA — revelação em área\n[{choice_freedom}] LIBERDADE — dash e vento\n\nEscolha o que responde à máscara."
	)

func _choose_echo(echo_name: String) -> void:
	player.set_echo(echo_name)
	game_state.set_echo(echo_name)
	game_state.set_checkpoint(scene_file_path, Vector2(altar.global_position.x - 78.0, 298.0))
	dialogue_open = false
	dialogue.visible = false
	player.controls_locked = false
	hud.set_prompt("Eco de %s aceito · siga a luz para os Jardins Mortos" % echo_name)
	_play_world_impact(3.0)
	camera.add_impact(3.0)

func _on_exit_gate_entered(body: Node2D) -> void:
	if body != player:
		return
	if str(game_state.profile.get("echo", "Nenhum")) == "Nenhum":
		hud.set_prompt("A passagem não reconhece um Vaso vazio.")
		return
	game_state.set_checkpoint(GARDENS_SCENE, Vector2(108.0, 298.0))
	game_state.transition_to("gardens", ROOM_ID, GARDENS_SCENE)

func _on_memory_shard_entered(body: Node2D) -> void:
	if body == player:
		near_memory_shard = true
		hud.set_prompt("{interact} · tocar a inscrição no mármore")

func _on_memory_shard_exited(body: Node2D) -> void:
	if body == player:
		near_memory_shard = false
		if not dialogue_open:
			hud.set_prompt("{attack} atacar · {interact} altar · {echo} Eco")

func _on_oath_seal_broken() -> void:
	game_state.collect(OATH_SEAL_ID)
	_play_world_impact(4.5)
	camera.add_impact(4.5)
	hud.set_prompt("O juramento se parte. O caminho recorda o peso da lâmina.")

func _collect_memory_shard() -> void:
	if not game_state.collect(MEMORY_SHARD_ID):
		return
	near_memory_shard = false
	_play_world_impact(2.0)
	camera.add_impact(2.0)
	hud.set_prompt("MEMÓRIA: ‘A coroa nunca teve dono.’")
	memory_shard.queue_free()

func _play_world_impact(weight: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	world_impact.pitch_scale = clampf(1.08 - weight * 0.035, 0.8, 1.04)
	world_impact.play()

func _on_player_died() -> void:
	if is_respawning:
		return
	is_respawning = true
	player.controls_locked = true
	hud.set_prompt("O Vaso se desfaz. O altar chama de volta...")
	await get_tree().create_timer(1.15).timeout
	game_state.return_to_checkpoint()
