extends Node2D

## Entrada da Catedral — primeira sala da Catedral da Ordem (demo Steam).
##
## O receptáculo desperta onde os deuses caíram. A sala ensina movimento e
## ataque sem tutorial escrito (Bíblia Vol. VI, Cap. 5): a oração da porta
## guarda um momento de lore (sem conceder Eco), a coroa guarda uma memória
## e a porta oriental leva à Nave das Colunas. O Peregrino se abriga aqui —
## ponto de spawn marcado como "PilgrimSpawn" na cena (NPC a ser adicionado
## por outro agente).

const NAVE_SCENE := "res://godot/scenes/gardens_dead.tscn"
const ROOM_ID := "entrada"

@onready var player: CharacterBody2D = $World/Player
@onready var hud: GameHud = $CanvasLayer/GameHUD
@onready var door_lore: Area2D = $World/DoorLore
@onready var exit_gate: Area2D = $World/GardensExit
@onready var memory_shard: Area2D = $World/MemoryShard
@onready var oath_seal: BreakableOathSeal = $World/OathSeal
@onready var mural_lore: Area2D = $World/MuralLore
@onready var statue_lore: Area2D = $World/StatueLore
@onready var priest_lore: Area2D = $World/PriestLore
@onready var dialogue: Control = $CanvasLayer/Dialogue
@onready var dialogue_text: Label = $CanvasLayer/Dialogue/Text
@onready var intro: Control = $CanvasLayer/Intro
@onready var camera: CameraDirector = $World/Player/Camera2D
@onready var backdrop: Sprite2D = $Backdrop
@onready var ambient: AudioStreamPlayer = $Audio/Ambient
@onready var world_impact: AudioStreamPlayer = $Audio/WorldImpact
@onready var game_state: Node = get_node("/root/GameState")

var near_door_lore := false
var dialogue_open := false
var is_respawning := false
var near_memory_shard := false
var near_mural := false
var near_statue := false
var near_priest := false
const MEMORY_SHARD_ID := "chamber_crown_memory"
const OATH_SEAL_ID := "chamber_broken_oath_seal"

func _ready() -> void:
	game_state.visit_room(ROOM_ID)
	RenderingServer.set_default_clear_color(Color("080b18"))
	# Enquadramento da pintura nova (cenário refeito do zero, pixel art):
	# o fundo 640x360 em escala 1.0 cobre mundo x 530..1170; a porta dourada
	# pintada (img x 403..487) cai em mundo x 933..1017 e a GardensExit foi
	# movida para (975, 220) para coincidir com ela. O topo do piso pintado
	# (linha ~312 da imagem) encontra o piso real (298).
	backdrop.position = Vector2(850, 31.0)
	# A Entrada é deliberadamente curta: câmera e saída terminam antes do antigo
	# corredor de chefe, que não participa desta experiência pública.
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 1120
	camera.limit_bottom = 360
	door_lore.body_entered.connect(_on_door_lore_body_entered)
	door_lore.body_exited.connect(_on_door_lore_body_exited)
	exit_gate.body_entered.connect(_on_exit_gate_entered)
	memory_shard.body_entered.connect(_on_memory_shard_entered)
	memory_shard.body_exited.connect(_on_memory_shard_exited)
	mural_lore.body_entered.connect(_on_mural_body_entered)
	mural_lore.body_exited.connect(_on_mural_body_exited)
	statue_lore.body_entered.connect(_on_statue_body_entered)
	statue_lore.body_exited.connect(_on_statue_body_exited)
	priest_lore.body_entered.connect(_on_priest_body_entered)
	priest_lore.body_exited.connect(_on_priest_body_exited)
	oath_seal.broken.connect(_on_oath_seal_broken)
	player.attack_connected.connect(func(_damage): camera.add_impact(3.0))
	player.echo_connected.connect(func(_echo, _damage): camera.add_impact(5.0))
	player.damage_received.connect(func(_amount): camera.add_impact(4.0))
	player.landed.connect(func(_position, intensity): camera.add_impact(intensity))
	player.died.connect(_on_player_died)
	player.set_echo(str(game_state.profile.get("echo", "Nenhum")))
	hud.bind_player(player)
	hud.set_area("Entrada da Catedral")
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
	# Poeira dourada no feixe da porta e da coroa (Fase 2): o despertar tem
	# uma direção — a luz quente entra pela saída da Nave e pousa no altar.
	# São os mesmos losangos do ambiente geral, só que concentrados e quentes.
	for index in range(10):
		var gold_mote := Polygon2D.new()
		var gold_size := randf_range(0.4, 0.9)
		gold_mote.polygon = PackedVector2Array([
			Vector2(-gold_size, 0.0), Vector2(0.0, -gold_size),
			Vector2(gold_size, 0.0), Vector2(0.0, gold_size),
		])
		gold_mote.color = Color(0.95, 0.72, 0.3, randf_range(0.18, 0.34))
		gold_mote.position = Vector2(randf_range(450.0, 1080.0), randf_range(120.0, 280.0))
		ambience.add_child(gold_mote)
		var gold_drift := Vector2(randf_range(-14.0, 14.0), randf_range(-26.0, -10.0))
		var gold_motion := create_tween().set_loops()
		gold_motion.tween_property(gold_mote, "position", gold_mote.position + gold_drift, randf_range(5.0, 8.0))
		gold_motion.tween_property(gold_mote, "position", gold_mote.position, randf_range(5.0, 8.0))

func _play_opening() -> void:
	await get_tree().create_timer(0.8).timeout
	var fade := create_tween()
	fade.tween_property(intro, "modulate:a", 0.0, 1.1)
	await fade.finished
	intro.visible = false
	player.controls_locked = false
	hud.set_prompt("A/D ou LS mover · {jump} pular · atravesse a entrada da Catedral")

func _process(_delta: float) -> void:
	# Rede de segurança contra quedas para fora da sala: se o receptáculo
	# passar do fundo da sala (y 420, abaixo do limite da câmera e do chão),
	# ele volta ao checkpoint em vez de cair para sempre fora da tela.
	# Reaproveita o fluxo de morte existente (guarda is_respawning inclusa).
	if not is_respawning and player.global_position.y > 420.0:
		_on_player_died()
		return
	if dialogue_open:
		if EodInput.interact_just_pressed():
			_close_altar_lore()
		return
	if near_door_lore and EodInput.interact_just_pressed():
		_open_altar_lore()
	elif near_memory_shard and EodInput.interact_just_pressed():
		_collect_memory_shard()
	elif near_mural and EodInput.interact_just_pressed():
		_open_lore_fragment(
			"O mural mostra os deuses subindo uma escadaria que não termina. Um deles olha para trás. Abaixo, em tinta mais recente, alguém escreveu: 'Eles não subiram. Eles foram apagados.'"
		)
	elif near_statue and EodInput.interact_just_pressed():
		_open_lore_fragment(
			"Aqui jaz o rosto de quem jurou pela Ordem. O rosto foi retirado quando o juramento foi quebrado. Não pergunte quem quebrou. Pergunte por que a estátua continua de pé."
		)
	elif near_priest and EodInput.interact_just_pressed():
		_open_lore_fragment(
			"Dia 4.112 sem resposta. As velas continuam acesas. Eu continuo acendendo. Se os deuses voltarem, encontrarão a casa arrumada. Se não voltarem, ao menos ninguém poderá dizer que a deixamos suja."
		)

func _exit_tree() -> void:
	# Smoke tests e trocas de cena devem encerrar playbacks antes de liberar os
	# recursos OGG. Isso mantém o Output limpo e evita que teardown artificial
	# pareça vazamento real de gameplay.
	for audio_player in [ambient, world_impact]:
		if is_instance_valid(audio_player):
			audio_player.stop()
			audio_player.stream = null

func _on_door_lore_body_entered(body: Node2D) -> void:
	if body == player:
		near_door_lore = true
		hud.set_prompt("{interact} · ouvir a oração da porta")

func _on_door_lore_body_exited(body: Node2D) -> void:
	if body == player:
		near_door_lore = false
		if not dialogue_open:
			hud.set_prompt("{attack} atacar · {interact} altar")

# A Entrada NÃO concede Eco (decisão de integração): o Eco da Ordem só vem
# após derrotar o Último Arauto. A oração no limiar da porta é só um momento
# de lore, sem escolha e sem concessão. (O antigo altar do Eco, prop duplicado
# do altar de save, saiu na redistribuição de 2026-12-12.)
func _open_altar_lore() -> void:
	dialogue_open = true
	player.controls_locked = true
	dialogue.visible = true
	dialogue_text.text = (
		"Que a porta se abra apenas para quem carrega um juramento. Que o mármore reconheça os passos dos que ainda creem. Que a Ordem nos guarde — mesmo agora que não há mais ninguém para guardá-la."
	)
	hud.set_prompt("{interact} · guardar o silêncio")

func _open_lore_fragment(text: String) -> void:
	dialogue_open = true
	player.controls_locked = true
	dialogue.visible = true
	dialogue_text.text = text
	hud.set_prompt("{interact} · guardar o silêncio")

func _close_altar_lore() -> void:
	dialogue_open = false
	dialogue.visible = false
	player.controls_locked = false
	hud.set_prompt("{attack} atacar · {interact} altar")

func _on_exit_gate_entered(body: Node2D) -> void:
	if body != player:
		return
	# A saída não exige Eco: o jogador chega à Nave — e ao Arauto — sem Eco.
	game_state.set_checkpoint(NAVE_SCENE, Vector2(108.0, 298.0))
	game_state.transition_to("nave", ROOM_ID, NAVE_SCENE)

func _on_memory_shard_entered(body: Node2D) -> void:
	if body == player:
		near_memory_shard = true
		hud.set_prompt("{interact} · tocar a inscrição no mármore")

func _on_memory_shard_exited(body: Node2D) -> void:
	if body == player:
		near_memory_shard = false
		if not dialogue_open:
			hud.set_prompt("{attack} atacar · {interact} altar")

func _on_mural_body_entered(body: Node2D) -> void:
	if body == player:
		near_mural = true
		hud.set_prompt("{interact} · ler o mural")

func _on_mural_body_exited(body: Node2D) -> void:
	if body == player:
		near_mural = false
		if not dialogue_open:
			hud.set_prompt("{attack} atacar · {interact} altar")

func _on_statue_body_entered(body: Node2D) -> void:
	if body == player:
		near_statue = true
		hud.set_prompt("{interact} · ler a inscrição")

func _on_statue_body_exited(body: Node2D) -> void:
	if body == player:
		near_statue = false
		if not dialogue_open:
			hud.set_prompt("{attack} atacar · {interact} altar")

func _on_priest_body_entered(body: Node2D) -> void:
	if body == player:
		near_priest = true
		hud.set_prompt("{interact} · ler o relatório do sacerdote")

func _on_priest_body_exited(body: Node2D) -> void:
	if body == player:
		near_priest = false
		if not dialogue_open:
			hud.set_prompt("{attack} atacar · {interact} altar")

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
	hud.set_prompt("O Eco se dispersa... O altar chama de volta...")
	await get_tree().create_timer(1.15).timeout
	game_state.return_to_checkpoint()
