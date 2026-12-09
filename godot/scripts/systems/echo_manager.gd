class_name EchoManager
extends Node

## Gerencia os Ecos em runtime (Bíblia §3, §6.9/Vol. IV Cap. 22).
## Autoload; a persistência continua no GameState — este manager não salva
## nada em disco. O GameState é a fonte da verdade sobre qual Eco está ativo;
## o manager aplica esse Eco ao jogador e registra afinidade.
##
## Dois momentos distintos, não confundir:
## - absorb_echo(): o momento narrativo da absorção — o Eco reage, resiste e
##   só então escolhe o portador (Bíblia §3.4, Vol. XIV Cap. 15). Persiste no
##   GameState, aplica ao jogador e emite echo_absorbed + progression_event
##   "echo_absorbed". Chamado pelo BossController após a derrota do chefe
##   (a recompensa por derrotar um chefe é um Eco — Vol. V, Cap. 21).
## - apply_echo(): (re)aplicação do Eco ativo ao jogador — usada ao carregar
##   uma cena, ao trocar de Eco e dentro de absorb_echo(). Emite echo_applied.
##
## Afinidade (Bíblia §3.3, Vol. XXI Cap. 6): "Quanto mais um Eco é utilizado.
## Mais ele cresce. Não por XP. Por comportamento." Por enquanto só existe o
## contador de uso por Eco, sem nenhum efeito de gameplay — é só registro, em
## memória (não persistido). Fase 2 liga o contador aos usos reais (casts do
## Eco em combate) e decide se a afinidade vai para o perfil salvo.

signal echo_absorbed(echo_name: String)
signal echo_applied(echo_name: String)

var _affinity: Dictionary = {"Ordem": 0, "Memória": 0, "Liberdade": 0}

func _game_state() -> Node:
	return get_node_or_null("/root/GameState")

## Eco ativo segundo o perfil salvo ("Nenhum" se nenhum).
func current_echo() -> String:
	var game_state := _game_state()
	if game_state == null:
		return "Nenhum"
	return str(game_state.profile.get("echo", "Nenhum"))

## Aplica um Eco ao jogador em cena e registra um uso de afinidade.
## Não persiste nada: a persistência é feita por GameState.set_echo() (ou por
## absorb_echo(), que faz as duas coisas). Retorna false se o Eco for
## desconhecido. Se não houver jogador em cena, registra e emite mesmo assim
## (o GameState continua sendo a fonte da verdade) e avisa no log.
func apply_echo(echo_name: String) -> bool:
	var game_state := _game_state()
	if game_state == null:
		push_warning("EchoManager sem GameState; Eco não aplicado: %s." % echo_name)
		return false
	if echo_name not in game_state.VALID_ECHOES:
		push_warning("Eco desconhecido ignorado: %s." % echo_name)
		return false
	var player := get_tree().get_first_node_in_group("player")
	if player != null:
		player.call("set_echo", echo_name)
	else:
		push_warning("EchoManager sem jogador em cena; Eco registrado sem aplicação visual: %s." % echo_name)
	record_echo_use(echo_name)
	echo_applied.emit(echo_name)
	return true

## Absorve um Eco: persiste no GameState, aplica ao jogador e emite os
## eventos de absorção. Retorna false se o Eco for desconhecido.
func absorb_echo(echo_name: String) -> bool:
	var game_state := _game_state()
	if game_state == null:
		push_warning("EchoManager sem GameState; Eco não absorvido: %s." % echo_name)
		return false
	if echo_name not in game_state.VALID_ECHOES or echo_name == "Nenhum":
		push_warning("Eco inválido para absorção: %s." % echo_name)
		return false
	game_state.set_echo(echo_name)
	apply_echo(echo_name)
	echo_absorbed.emit(echo_name)
	game_state.progression_event.emit(GameState.EVENT_ECHO_ABSORBED, {"echo": echo_name})
	return true

## Registra um uso de um Eco para a afinidade. Por enquanto, aplicar o Eco
## conta como um uso; a Fase 2 deve chamar isto a cada cast real do Eco em
## combate, em vez de contar só a aplicação.
func record_echo_use(echo_name: String) -> void:
	if echo_name == "Nenhum" or not _affinity.has(echo_name):
		return
	_affinity[echo_name] = int(_affinity[echo_name]) + 1

## Quantas vezes um Eco foi usado nesta sessão (0 se nunca).
func get_affinity(echo_name: String) -> int:
	return int(_affinity.get(echo_name, 0))

## Eco mais usado nesta sessão, ou "Nenhum" se nenhum uso foi registrado.
## Em caso de empate, vence o primeiro na ordem Ordem → Memória → Liberdade.
func get_dominant_echo() -> String:
	var dominant := "Nenhum"
	var best := 0
	for echo_name in ["Ordem", "Memória", "Liberdade"]:
		var uses := int(_affinity.get(echo_name, 0))
		if uses > best:
			best = uses
			dominant = echo_name
	return dominant
