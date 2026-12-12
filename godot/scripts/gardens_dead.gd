extends Node2D

## Nave das Colunas — segunda sala da Catedral da Ordem.
##
## Tema: colunas infinitas, mármore branco, correntes douradas. Exploração e
## combate: um Hoplita guarda o meio da nave, a Sentinela de Mármore — elite,
## mini-chefe da região — vigia a passagem oriental para o Santuário, e um
## Portador de Estela sustenta a retaguarda. O portal central sobe para o
## Scriptorium da Ordem; a porta ocidental retorna à Entrada.

const SANCTUARY_SCENE := "res://godot/scenes/sanctuary_final.tscn"
const ENTRADA_SCENE := "res://godot/scenes/vertical_slice.tscn"
const ROOM_ID := "nave"

@onready var player: CharacterBody2D = $World/Player
@onready var return_gate: Area2D = $World/ReturnGate
@onready var shrine: Area2D = $World/GardenShrine
@onready var sanctuary_gate: Area2D = $World/SanctuaryGate
@onready var hud: GameHud = $CanvasLayer/GameHUD
@onready var sentinel: CharacterBody2D = $World/MarbleSentinel
@onready var camera = $World/Player/Camera2D
@onready var foreground_west: Sprite2D = $World/ForegroundRuinWest
@onready var foreground_east: Sprite2D = get_node_or_null("World/ForegroundRuinEast")

var _foreground_base_x := {}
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
	sentinel_cleared = game_state.is_boss_defeated("sentinela_marmore")
	game_state.visit_room(ROOM_ID)
	var saved_profile: Dictionary = game_state.get("profile")
	player.set_echo(str(saved_profile.get("echo", "Nenhum")))
	hud.bind_player(player)
	hud.set_area("Nave das Colunas")
	hud.set_prompt("Nave das Colunas · retorne à esquerda quando desejar")
	var spawn_position: Vector2 = game_state.call("get_checkpoint", scene_file_path, Vector2(108.0, 298.0))
	# Checkpoints antigos salvavam o protagonista no centro visual do relicário. Um
	# retorno nunca deve começar com personagem e landmark ocupando a mesma
	# silhueta; normalizamos também perfis já existentes.
	if spawn_position.distance_to(Vector2(690.0, 298.0)) < 90.0:
		spawn_position = Vector2(580.0, 298.0)
	player.global_position = spawn_position
	$World/Player/Camera2D.limit_left = 0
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
	sentinel.attack_executed.connect(_on_sentinel_execution)
	sentinel.roared.connect(_on_sentinel_roar)
	player.died.connect(_on_player_died)
	player.landed.connect(_on_player_landed)
	_foreground_base_x = {"west": foreground_west.position.x, "east": foreground_east.position.x if foreground_east else 0.0}
	_spawn_garden_ambience()
	_prepare_memory_shard()
	_prepare_echo_child()

func _process(_delta: float) -> void:
	# Rede de segurança contra quedas para fora da sala (mesmo padrão da
	# Entrada, fix 3a6bf5b): com as paredes laterais o chão não tem mais
	# brecha, mas se o receptáculo passar de y 420 ele volta ao checkpoint
	# em vez de cair para sempre fora da tela.
	if not is_respawning and player.global_position.y > 420.0:
		_on_player_died()
		return
	# Rugido de abertura (animacoes/pixellab): a Sentinela só desperta quando
	# o Vaso entra na arena, antes do primeiro ataque, e só uma vez. O gatilho
	# vive na sala, não na IA, para o teste da Sentinela não ver o rugido.
	if not sentinel_cleared and sentinel.attack_count == 0 and not sentinel.has_roared and sentinel.state in ["idle", "walk"] and absf(player.global_position.x - sentinel.global_position.x) < 380.0:
		sentinel.play_roar()
	# Ruinas de primeiro plano passam na frente do protagonista e deslizam um pouco
	# mais rapido que o mundo: profundidade sem tocar em colisao.
	var camera_x: float = camera.global_position.x
	foreground_west.position.x = float(_foreground_base_x["west"]) - (camera_x - 320.0) * 0.12
	if foreground_east:
		foreground_east.position.x = float(_foreground_base_x["east"]) - (camera_x - 320.0) * 0.12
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
	game_state.call("set_checkpoint", ENTRADA_SCENE, Vector2(875.0, 298.0))
	game_state.transition_to("entrada", ROOM_ID, ENTRADA_SCENE)

func _on_shrine_entered(body: Node2D) -> void:
	if body != player:
		return
	game_state.call("set_checkpoint", scene_file_path, Vector2(580.0, 298.0))
	hud.set_prompt("O mármore recorda seu peso. Checkpoint salvo.")

func _prepare_memory_shard() -> void:
	# A recompensa escondida entre as colunas é narrativa e persistente: não infla
	# números, mas torna a exploração parte da memória do receptáculo.
	if game_state.call("has_collectible", MEMORY_SHARD_ID):
		memory_shard.queue_free()
		return
	# O relicário é parte do terreno. Só sua luz interna muda; a base autoral
	# permanece imóvel e claramente apoiada na cornija superior.
	var animator := memory_shard.get_node("FrameAnimator") as PropFrameAnimator
	animator.set_playing(true)

func _prepare_echo_child() -> void:
	# NPC de uma fala: ele não explica o mundo, só devolve a escolha do Eco ao
	# jogador. O pequeno movimento confirma que é uma presença, não um prop.
	var bob := echo_child.create_tween().set_loops()
	bob.tween_property(echo_child, "position:y", echo_child.position.y - 3.0, 1.5)
	bob.tween_property(echo_child, "position:y", echo_child.position.y, 1.5)
	if game_state.call("has_collectible", ECHO_CHILD_ID):
		echo_child.modulate = Color(0.7, 0.8, 0.8, 0.82)

func _on_memory_shard_entered(body: Node2D) -> void:
	if body != player:
		return
	near_memory_shard = true
	hud.set_prompt("{interact} · ouvir a raiz presa no mármore")

func _on_memory_shard_exited(body: Node2D) -> void:
	if body != player:
		return
	near_memory_shard = false
	if not game_state.call("has_collectible", MEMORY_SHARD_ID):
		hud.set_prompt("Nave das Colunas · a Sentinela guarda a passagem oriental")

func _on_echo_child_entered(body: Node2D) -> void:
	if body != player:
		return
	near_echo_child = true
	hud.set_prompt("{interact} · falar com a Criança dos Ecos")

func _on_echo_child_exited(body: Node2D) -> void:
	if body != player:
		return
	near_echo_child = false
	if not child_dialogue_open:
		hud.set_prompt("Nave das Colunas · o santuário repousa além das colunas")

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
	child_dialogue_text.text = "CRIANÇA DOS ECOS\n\n%s" % line
	hud.set_prompt("{interact} · guardar a voz")

func _close_echo_child_dialogue() -> void:
	game_state.call("collect", ECHO_CHILD_ID)
	child_dialogue_open = false
	child_dialogue.visible = false
	player.controls_locked = false
	echo_child.modulate = Color(0.7, 0.8, 0.8, 0.82)
	hud.set_prompt("A criança volta ao silêncio. A Sentinela guarda o leste.")

func _collect_memory_shard() -> void:
	# Input, body_exited e callback do tween podem compartilhar o mesmo frame.
	# A coleta precisa ser segura mesmo quando o nó já está pendente de remoção.
	if memory_shard == null or not is_instance_valid(memory_shard) or memory_shard.is_queued_for_deletion():
		near_memory_shard = false
		return
	if not game_state.call("collect", MEMORY_SHARD_ID):
		near_memory_shard = false
		return
	near_memory_shard = false
	hud.set_prompt("MEMÓRIA · ‘As colunas lembram cada passo que já sustentaram.’")
	_shake_camera(2.0)
	var fade := memory_shard.create_tween()
	fade.tween_property(memory_shard, "modulate:a", 0.0, 0.3)
	fade.tween_callback(memory_shard.queue_free)

func _on_sanctuary_gate_entered(body: Node2D) -> void:
	if body != player:
		return
	if not sentinel_cleared:
		hud.set_prompt("As colunas não cedem enquanto a Sentinela vigia.")
		return
	game_state.call("set_checkpoint", SANCTUARY_SCENE, Vector2(150.0, 298.0))
	game_state.transition_to("santuario", ROOM_ID, SANCTUARY_SCENE)

func _on_player_attack_connected(damage: int) -> void:
	_shake_camera(3.0 if damage == 1 else 5.0)

func _on_echo_connected(echo_name: String, _damage: int) -> void:
	_shake_camera(5.0 if echo_name == "Ordem" else 3.0)

func _on_sentinel_defeated(_sentinel: CharacterBody2D) -> void:
	# Mini-chefe da região (Bíblia Vol. XVI, Cap. 5): a Sentinela de Mármore
	# é a elite que guarda o Santuário. Não há vars exportadas de HP/dano em
	# marble_sentinel.gd (HP 14 e dano 4 fixos no script) — a condição de elite
	# aqui é posicional e narrativa, não numérica.
	sentinel_cleared = true
	game_state.mark_boss_defeated("sentinela_marmore")
	hud.set_prompt("A Sentinela de Mármore silencia. As colunas se abrem adiante.")
	_shake_camera(5.0)

func _on_sentinel_telegraph() -> void:
	hud.set_prompt("A Sentinela ergue o punho. Afaste-se.")

func _on_sentinel_roar() -> void:
	hud.set_prompt("A Sentinela desperta. O mármore range.")
	_shake_camera(1.5)

func _on_sentinel_execution() -> void:
	# O deslocamento do punho tem peso próprio, porém impacto forte pertence ao
	# `damage_received` do protagonista. Assim uma esquiva limpa não parece um acerto.
	# O tremor subiu de 1.6 para 2.5 quando o ataque passou a ser por código
	# (sentinela/ataque-codigo): o passo de pedra precisa de peso na câmera.
	# Com os quadros PixelLab o peso varia com o golpe: o esmagamento treme
	# mais que o soco, o jab rápido quase não treme.
	match sentinel.attack_kind:
		"attack_slam":
			_shake_camera(4.0)
		"attack_sweep":
			_shake_camera(1.5)
		_:
			_shake_camera(2.5)

func _on_player_damage_received(_damage: int) -> void:
	_shake_camera(4.0)

func _on_player_landed(_position: Vector2, intensity: float) -> void:
	_shake_camera(intensity)

func _spawn_garden_ambience() -> void:
	# Cinza, pó de mármore e poucas fagulhas de bronze ocupam o ar. A atmosfera
	# nasce da nave colossal, sem transformar a Catedral em um campo de neon.
	for index in range(24):
		var mote := Polygon2D.new()
		var size := randf_range(0.7, 1.6)
		mote.polygon = PackedVector2Array([
			Vector2(-size, 0.0), Vector2(0.0, -size),
			Vector2(size, 0.0), Vector2(0.0, size),
		])
		mote.color = Color(0.63, 0.66, 0.67, randf_range(0.13, 0.34)) if index % 4 else Color(0.45, 0.68, 0.78, randf_range(0.12, 0.28))
		mote.position = Vector2(randf_range(0.0, 1600.0), randf_range(42.0, 284.0))
		mote.z_index = -2
		$World.add_child(mote)
		var drift := Vector2(randf_range(-80.0, 80.0), randf_range(-34.0, 28.0))
		var travel_time := randf_range(4.0, 8.0)
		var drift_tween := create_tween().set_loops()
		drift_tween.tween_property(mote, "position", mote.position + drift, travel_time)
		drift_tween.tween_property(mote, "position", mote.position, travel_time)
	# Poeira de bronze ao redor do santuário (Fase 2): as correntes douradas
	# da Catedral soltam fagulhas quentes sobre o mármore frio — o ponto
	# quente da Nave fica no checkpoint, não no colosso.
	for index in range(8):
		var ember := Polygon2D.new()
		var ember_size := randf_range(0.6, 1.3)
		ember.polygon = PackedVector2Array([
			Vector2(-ember_size, 0.0), Vector2(0.0, -ember_size),
			Vector2(ember_size, 0.0), Vector2(0.0, ember_size),
		])
		ember.color = Color(0.9, 0.62, 0.25, randf_range(0.16, 0.32))
		ember.position = Vector2(randf_range(600.0, 820.0), randf_range(140.0, 280.0))
		ember.z_index = -2
		$World.add_child(ember)
		var ember_drift := Vector2(randf_range(-30.0, 30.0), randf_range(-22.0, 8.0))
		var ember_time := randf_range(5.0, 9.0)
		var ember_tween := create_tween().set_loops()
		ember_tween.tween_property(ember, "position", ember.position + ember_drift, ember_time)
		ember_tween.tween_property(ember, "position", ember.position, ember_time)

func _shake_camera(strength: float) -> void:
	camera.add_impact(strength)

func _on_player_died() -> void:
	if is_respawning:
		return
	is_respawning = true
	player.controls_locked = true
	hud.set_prompt("As colunas recolhem você...")
	await get_tree().create_timer(1.0).timeout
	game_state.return_to_checkpoint()
