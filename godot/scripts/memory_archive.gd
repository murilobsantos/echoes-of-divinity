extends Node2D

## Scriptorium da Ordem — terceira sala da Catedral da Ordem.
##
## Tema: conhecimento guardado pela Ordem. A sala é vertical, com plataformas
## em alturas diferentes, uma parede falsa que revela uma memória e um códice
## da Ordem com decisão (absorver/destruir/ignorar) ao final. O códice é a
## Descoberta da região; decidi-lo abre o atalho superior de volta à Entrada.
##
## Eco da Memória revela a parede falsa automaticamente. Sem ele, a memória
## atrás da parede permanece selada (conteúdo opcional, não bloqueia o avanço).

const NAVE_SCENE := "res://godot/scenes/gardens_dead.tscn"
const ENTRADA_SCENE := "res://godot/scenes/vertical_slice.tscn"
const ROOM_ID := "scriptorium"

@onready var player: CharacterBody2D = $World/Player
@onready var hud: GameHud = $CanvasLayer/GameHUD
@onready var return_gate: Area2D = $World/ReturnGate
@onready var forward_gate: Area2D = $World/ForwardGate
@onready var shrine: Area2D = $World/ArchiveShrine
@onready var echo_altar: Area2D = $World/EchoAltar
@onready var false_wall: StaticBody2D = $World/FalseWall
@onready var false_wall_hint: Area2D = $World/FalseWallHint
@onready var memory_reveal: Area2D = $World/MemoryReveal
@onready var pilgrim: Area2D = $World/Pilgrim
@onready var dialogue: Control = $CanvasLayer/Dialogue
@onready var dialogue_text: Label = $CanvasLayer/Dialogue/Text
@onready var camera: CameraDirector = $World/Player/Camera2D
@onready var ambient: AudioStreamPlayer = $Audio/Ambient
@onready var world_impact: AudioStreamPlayer = $Audio/WorldImpact
@onready var game_state: Node = get_node("/root/GameState")

var is_respawning := false
var near_altar := false
var dialogue_open := false
var false_wall_revealed := false
var near_memory := false
var memory_collected := false
var echo_decision_made := false
var near_pilgrim := false
var pilgrim_line := 0

const MEMORY_ID := "archive_false_wall_memory"

func _ready() -> void:
	game_state.visit_room(ROOM_ID)
	RenderingServer.set_default_clear_color(Color("0a0715"))
	camera.limit_left = -1500
	camera.limit_top = -80
	camera.limit_right = 640
	camera.limit_bottom = 360

	player.set_echo(str(game_state.profile.get("echo", "Nenhum")))
	hud.bind_player(player)
	hud.set_area("Scriptorium da Ordem")

	# Entrada vinda da Câmara (pela esquerda)
	player.global_position = game_state.get_checkpoint(scene_file_path, Vector2(-1400.0, 298.0))
	echo_decision_made = not str(game_state.profile.get("archive_decision", "")).is_empty()

	# Se a memória já foi coletada, remove o trigger
	if game_state.has_collectible(MEMORY_ID):
		memory_reveal.queue_free()
		memory_collected = true

	# Conecta sinais
	return_gate.body_entered.connect(_on_return_gate_entered)
	forward_gate.body_entered.connect(_on_forward_gate_entered)
	shrine.body_entered.connect(_on_shrine_entered)
	echo_altar.body_entered.connect(_on_altar_body_entered)
	echo_altar.body_exited.connect(_on_altar_body_exited)
	false_wall_hint.body_entered.connect(_on_false_wall_hint_entered)
	false_wall_hint.body_exited.connect(_on_false_wall_hint_exited)
	memory_reveal.body_entered.connect(_on_memory_entered)
	memory_reveal.body_exited.connect(_on_memory_exited)
	pilgrim.body_entered.connect(_on_pilgrim_entered)
	pilgrim.body_exited.connect(_on_pilgrim_exited)

	player.attack_connected.connect(func(_damage): camera.add_impact(3.0))
	player.echo_connected.connect(func(_echo, _damage): camera.add_impact(5.0))
	player.damage_received.connect(func(_amount): camera.add_impact(4.0))
	player.landed.connect(func(_position, intensity): camera.add_impact(intensity))
	player.died.connect(_on_player_died)

	# Verifica se Eco da Memória revela parede falsa automaticamente
	if str(game_state.profile.get("echo", "Nenhum")) == "Memória":
		_reveal_false_wall()

	# Poeira de conhecimento — partículas lentas de tinta e pergaminho
	_spawn_archive_ambience()

	if DisplayServer.get_name() != "headless":
		ambient.play()
	hud.set_prompt("Scriptorium da Ordem · suba pelas galerias de mármore")

func _exit_tree() -> void:
	for audio_player in [ambient, world_impact]:
		audio_player.stop()
		audio_player.stream = null

func _process(_delta: float) -> void:

	if dialogue_open:
		var echo_choice := EodInput.selected_echo()
		if not echo_choice.is_empty():
			_make_echo_decision(echo_choice)
		elif EodInput.interact_just_pressed():
			_close_dialogue()
		return

	if near_altar and EodInput.interact_just_pressed() and not echo_decision_made:
		_open_echo_altar()
	elif near_memory and EodInput.interact_just_pressed() and not memory_collected:
		_collect_memory()
	elif near_pilgrim and EodInput.interact_just_pressed():
		_open_pilgrim_dialogue()
	elif false_wall_revealed and false_wall != null and is_instance_valid(false_wall):
		# Verifica se o player colidiu com a parede falsa
		var player_rect := Rect2(player.global_position - Vector2(16, 32), Vector2(32, 64))
		var wall_pos := false_wall.global_position
		var wall_rect := Rect2(wall_pos - Vector2(16, 64), Vector2(32, 128))
		if player_rect.intersects(wall_rect):
			_false_wall_collapse()

func _on_return_gate_entered(body: Node2D) -> void:
	if body != player:
		return
	game_state.set_checkpoint(NAVE_SCENE, Vector2(950.0, 298.0))
	game_state.transition_to("nave", ROOM_ID, NAVE_SCENE)

func _on_forward_gate_entered(body: Node2D) -> void:
	if body != player:
		return
	if not echo_decision_made:
		hud.set_prompt("O códice da Ordem ainda pulsa. Volte e decida seu destino.")
		return
	# Atalho da região (Vol. XVI, Cap. 5): a passagem superior devolve à
	# Entrada, sem passar pela Nave. A condição é a decisão do códice.
	game_state.set_checkpoint(ENTRADA_SCENE, Vector2(960.0, 298.0))
	game_state.transition_to("entrada", ROOM_ID, ENTRADA_SCENE)

func _on_shrine_entered(body: Node2D) -> void:
	if body != player:
		return
	game_state.set_checkpoint(scene_file_path, player.global_position)
	hud.set_prompt("As estantes reconhecem você. Checkpoint salvo.")

func _on_altar_body_entered(body: Node2D) -> void:
	if body == player and not echo_decision_made:
		near_altar = true
		hud.set_prompt("{interact} · ouvir o Eco preso no scriptorium")

func _on_altar_body_exited(body: Node2D) -> void:
	if body == player:
		near_altar = false
		if not dialogue_open:
			hud.set_prompt("Scriptorium da Ordem · suba e encontre a saída superior")

func _open_echo_altar() -> void:
	dialogue_open = true
	player.controls_locked = true
	dialogue.visible = true
	var echo_name := str(game_state.profile.get("echo", "Nenhum"))
	dialogue_text.text = (
		"Um códice da Ordem pulsa com luz dourada. Dentro dele, um fragmento de juramento se contorce.\n\n"
		+ "O que fazer com este fragmento da Ordem?\n\n"
		+ "[1] ABSORVER — incorporar o fragmento, fortalecer seu caminho atual\n"
		+ "[2] DESTRUIR — despedaçar o fragmento, ganhar Fragmentos de realidade\n"
		+ "[3] IGNORAR — deixar o fragmento selado, o mundo permanece como está\n\n"
		+ "Eco atual: %s" % echo_name
	)
	hud.set_prompt("{choice_order} Absorver · {choice_memory} Destruir · {choice_freedom} Ignorar · {interact} recuar")

func _make_echo_decision(choice: String) -> void:
	echo_decision_made = true
	dialogue_open = false
	dialogue.visible = false
	player.controls_locked = false

	match choice:
		"Ordem":  # ABSORVER
			_absorb_fragment()
		"Memória":  # DESTRUIR
			_destroy_fragment()
		"Liberdade":  # IGNORAR
			_ignore_fragment()

	game_state.save_profile()

func _absorb_fragment() -> void:
	if not game_state.commit_archive_decision("absorver", 10):
		return
	var current_echo := str(game_state.profile.get("echo", "Nenhum"))
	_play_world_impact(6.0)
	camera.add_impact(5.0)
	var line := "O Eco se desfaz em luz e entra em você."
	if current_echo == "Memória":
		line = "O Eco da Memória recebe o fragmento. O arquivo ao redor brilha com mais intensidade."
	hud.set_prompt("ABSORVIDO · %s +10 Fragmentos" % line)
	_spawn_absorption_vfx()

func _destroy_fragment() -> void:
	if not game_state.commit_archive_decision("destruir", 20):
		return
	_play_world_impact(7.0)
	camera.add_impact(6.0)
	hud.set_prompt("DESTRUÍDO · O fragmento se despedaça em pó de realidade. +20 Fragmentos")
	_spawn_destruction_vfx()

func _ignore_fragment() -> void:
	if not game_state.commit_archive_decision("ignorar", 5):
		return
	_play_world_impact(3.0)
	camera.add_impact(2.0)
	hud.set_prompt("IGNORADO · O Eco permanece selado. O mundo continua como está. +5 Fragmentos")

func _close_dialogue() -> void:
	dialogue_open = false
	dialogue.visible = false
	player.controls_locked = false
	hud.set_prompt("Scriptorium da Ordem · suba pelas galerias de mármore")

## Peregrino (GameLab, 2026-12-11) — NPC do Scriptorium. As falas vêm do
## pacote de lore aprovado (lore-conteudo-demo.md §4); as duas últimas só
## aparecem depois que o Vaso carrega o Eco da Ordem. O Peregrino fica no
## Scriptorium por enquanto — o abrigo dele na Entrada é trabalho da
## montagem da Entrada, que está bloqueado. Cada conversa avança uma linha.
func _open_pilgrim_dialogue() -> void:
	var lines: Array[String] = [
		"Peregrino: Você também escuta as pedras?",
		"Peregrino: Eu escuto há tanto tempo que já não sei se são as pedras ou eu.",
		"Peregrino: Já sonhou com um deus morto? Eu sonho toda noite. Ele nunca fala.",
		"Peregrino: Seu corpo parece... vazio. É por isso que a porta te deixou entrar.",
	]
	if str(game_state.profile.get("echo", "Nenhum")) == "Ordem":
		lines.append("Peregrino: Você brilha agora. Dourado. A Ordem te escolheu.")
		lines.append("Peregrino: Herdeiro... me diga uma coisa: quando você carrega um deus nos ombros, ele pesa?")
	dialogue_open = true
	dialogue.visible = true
	player.controls_locked = true
	dialogue_text.text = lines[pilgrim_line % lines.size()]
	pilgrim_line += 1
	hud.set_prompt("{interact} · continuar")

func _on_pilgrim_entered(body: Node2D) -> void:
	if body == player:
		near_pilgrim = true
		if not dialogue_open:
			hud.set_prompt("{interact} · falar com o Peregrino")

func _on_pilgrim_exited(body: Node2D) -> void:
	if body == player:
		near_pilgrim = false
		if not dialogue_open:
			hud.set_prompt("Scriptorium da Ordem · suba pelas galerias de mármore")

func _on_false_wall_hint_entered(body: Node2D) -> void:
	if body == player and not false_wall_revealed:
		var echo := str(game_state.profile.get("echo", "Nenhum"))
		if echo == "Memória":
			hud.set_prompt("O Eco da Memória revela uma fissura na parede. O mármore é oco.")
			_reveal_false_wall()
		else:
			hud.set_prompt("Esta parede soa oca. Talvez outro Eco pudesse abri-la.")

func _on_false_wall_hint_exited(body: Node2D) -> void:
	if body == player:
		pass  # Não reseta prompt para não confundir

func _reveal_false_wall() -> void:
	if false_wall_revealed:
		return
	false_wall_revealed = true
	false_wall.get_node("CollisionShape2D").set_deferred("disabled", true)
	var seal := false_wall.get_node("Seal") as Polygon2D
	seal.modulate = Color(0.48, 0.38, 0.68, 0.38)
	hud.set_prompt("A parede falsa se revela. Atravesse-a para encontrar uma memória.")

func _false_wall_collapse() -> void:
	if false_wall == null or not is_instance_valid(false_wall):
		return
	false_wall.queue_free()
	_play_world_impact(6.0)
	camera.add_impact(5.0)
	hud.set_prompt("A parede desaba. Um corredor secreto se abre.")

func _on_memory_entered(body: Node2D) -> void:
	if body == player and not memory_collected:
		near_memory = true
		hud.set_prompt("{interact} · tocar a memória gravada no mármore")

func _on_memory_exited(body: Node2D) -> void:
	if body == player:
		near_memory = false

func _collect_memory() -> void:
	if not game_state.collect(MEMORY_ID):
		return
	memory_collected = true
	near_memory = false
	_play_world_impact(3.0)
	camera.add_impact(3.0)
	hud.set_prompt("MEMÓRIA · ‘Os escribas gravaram verdades na pedra por medo de esquecê-las. Depois, esqueceram que gravaram.’")
	memory_reveal.queue_free()

func _play_world_impact(weight: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	world_impact.pitch_scale = clampf(1.08 - weight * 0.035, 0.8, 1.04)
	world_impact.play()

func _spawn_archive_ambience() -> void:
	for index in range(18):
		var mote := Polygon2D.new()
		var size := randf_range(0.5, 1.2)
		mote.polygon = PackedVector2Array([
			Vector2(-size, 0.0), Vector2(0.0, -size),
			Vector2(size, 0.0), Vector2(0.0, size),
		])
		mote.color = Color(0.45, 0.65, 0.78, randf_range(0.12, 0.28)) if index % 3 else Color(0.7, 0.78, 0.85, randf_range(0.08, 0.18))
		mote.position = Vector2(randf_range(32.0, 608.0), randf_range(-200.0, 340.0))
		mote.z_index = -2
		$World.add_child(mote)
		var drift := Vector2(randf_range(-30.0, 30.0), randf_range(-20.0, 20.0))
		var motion := create_tween().set_loops()
		motion.tween_property(mote, "position", mote.position + drift, randf_range(5.0, 9.0))
		motion.tween_property(mote, "position", mote.position, randf_range(5.0, 9.0))

func _spawn_absorption_vfx() -> void:
	var burst := Node2D.new()
	burst.name = "AbsorptionVFX"
	burst.z_index = 6
	$World.add_child(burst)
	for index in range(12):
		var mote := Polygon2D.new()
		var size := randf_range(1.0, 3.0)
		mote.polygon = PackedVector2Array([Vector2(0, -size), Vector2(size * 0.5, size * 0.5), Vector2(-size * 0.5, size * 0.5)])
		mote.color = Color(0.95, 0.72, 0.25, 1.0)
		mote.position = echo_altar.global_position + Vector2(randf_range(-20.0, 20.0), randf_range(-20.0, 20.0))
		burst.add_child(mote)
		var travel := Vector2(randf_range(-40.0, 40.0), randf_range(-60.0, -20.0))
		var mote_tween := create_tween().set_parallel(true)
		mote_tween.tween_property(mote, "position", mote.position + travel, randf_range(0.3, 0.6))
		mote_tween.tween_property(mote, "modulate:a", 0.0, 0.5)
	var cleanup := create_tween()
	cleanup.tween_interval(0.7)
	cleanup.tween_callback(burst.queue_free)

func _spawn_destruction_vfx() -> void:
	var burst := Node2D.new()
	burst.name = "DestructionVFX"
	burst.z_index = 6
	$World.add_child(burst)
	for index in range(18):
		var shard := Polygon2D.new()
		var size := randf_range(1.5, 4.0)
		shard.polygon = PackedVector2Array([
			Vector2(-size, 0.0), Vector2(0.0, -size),
			Vector2(size, 0.0), Vector2(0.0, size),
		])
		shard.color = Color(randf_range(0.4, 0.8), randf_range(0.2, 0.5), randf_range(0.6, 0.9), 1.0)
		shard.position = echo_altar.global_position + Vector2(randf_range(-30.0, 30.0), randf_range(-30.0, 30.0))
		burst.add_child(shard)
		var travel := Vector2(randf_range(-80.0, 80.0), randf_range(-100.0, 80.0))
		var shard_tween := create_tween().set_parallel(true)
		shard_tween.tween_property(shard, "position", shard.position + travel, randf_range(0.2, 0.5))
		shard_tween.tween_property(shard, "rotation", randf_range(-4.0, 4.0), 0.4)
		shard_tween.tween_property(shard, "modulate:a", 0.0, 0.45)
	var cleanup := create_tween()
	cleanup.tween_interval(0.6)
	cleanup.tween_callback(burst.queue_free)

func _on_player_died() -> void:
	if is_respawning:
		return
	is_respawning = true
	player.controls_locked = true
	hud.set_prompt("O Eco se dispersa... As prateleiras de pedra chamam de volta...")
	await get_tree().create_timer(1.0).timeout
	game_state.return_to_checkpoint()
