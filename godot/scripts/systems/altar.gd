class_name Altar
extends Area2D

## Altar de descanso da Catedral da Ordem (reescrita Bíblia/Steam).
## Prefab: res://godot/scenes/world/progression_altar.tscn.
##
## Bíblia §6.4 (Vol. II, Cap. 21): "Os altares não são apenas pontos de
## salvamento. Eles representam Ecos estabilizados. Ao descansar: salva
## progresso; recupera vida; reaparecem inimigos comuns; o protagonista realiza
## uma breve animação ritual; o ambiente responde (luz, partículas, som)."
## O que este prefab faz hoje: salva o checkpoint, restaura vida/energia do
## jogador e emite os eventos. O que fica para a Fase 2 (a Bíblia define o
## efeito, mas não o mecanismo neste projeto): animação ritual de ajoelhar,
## câmera aproximando, música mudando, reaparecimento de inimigos comuns ao
## descansar e menu de opções de descanso (a Bíblia não lista as opções —
## Vol. XIX, Cap. 20).
##
## Interação: proximidade (Area2D, grupo "player") + ação "eod_interact"
## (tecla E / botão B do gamepad), a mesma ação centralizada pelo InputManager
## (EodInput.interact_just_pressed). A cura usa o caminho que o player.gd
## atual já oferece: rest_at_checkpoint() — restaura vida e energia, zera a
## velocidade e devolve o jogador ao estado IDLE.
##
## Checkpoint: a posição gravada é a do altar (global_position), não a do
## jogador — o reaparecimento acontece no altar, como santuário. Isso difere
## do altar antigo, que gravava a posição do jogador.

signal rested(altar_id: String)

## Identificador estável do altar (ex.: "catedral_entrada"). Vai no evento
## altar_rested para o playtest saber onde o jogador descansou.
@export var altar_id: String = "catedral_entrada"
## Restaura vida/energia do jogador ao descansar (Bíblia §6.4).
@export var heal_on_rest: bool = true

var _player: CharacterBody2D
var _near := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(_delta: float) -> void:
	if not _near:
		return
	if EodInput.interact_just_pressed():
		rest()

## Descansa no altar: cura o jogador, grava o checkpoint nesta cena e emite
## os eventos. Pode ser chamado diretamente (testes, cutscenes) sem depender
## de proximidade; a cura só acontece se houver jogador válido em cena.
func rest() -> void:
	var game_state := get_node_or_null("/root/GameState")
	if game_state == null:
		push_warning("Altar sem GameState; descanso ignorado: %s." % altar_id)
		return
	var current_scene := get_tree().current_scene
	if current_scene == null or current_scene.scene_file_path.is_empty():
		push_warning("Altar fora de uma cena salva; descanso ignorado: %s." % altar_id)
		return
	if heal_on_rest and is_instance_valid(_player):
		_player.call("rest_at_checkpoint")
	game_state.set_checkpoint(current_scene.scene_file_path, global_position)
	rested.emit(altar_id)
	game_state.progression_event.emit(GameState.EVENT_ALTAR_RESTED, {
		"scene": current_scene.scene_file_path.get_file().trim_suffix(".tscn"),
		"altar": altar_id,
	})

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	_player = body as CharacterBody2D
	_near = true
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud != null:
		hud.call("set_prompt", "{interact} · descansar no altar")

func _on_body_exited(body: Node2D) -> void:
	if body != _player:
		return
	_near = false
	_player = null
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud != null:
		hud.call("set_prompt", "")
