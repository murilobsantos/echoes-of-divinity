class_name EodInput
extends Node

## Única porta de entrada para comandos de jogo.
## Volume X da Game Design Bible: Player, UI e inimigos não interpretam teclado
## diretamente. A camada de binding nasce aqui e pode ganhar remapeamento e
## gamepad sem reescrever os sistemas consumidores.

const ACTIONS := {
	"eod_move_left": [KEY_A, KEY_LEFT],
	"eod_move_right": [KEY_D, KEY_RIGHT],
	"eod_jump": [KEY_SPACE, KEY_W, KEY_UP],
	"eod_attack": [KEY_F],
	"eod_echo": [KEY_Q],
	"eod_dash": [KEY_SHIFT],
	"eod_interact": [KEY_E],
	"eod_choice_order": [KEY_1],
	"eod_choice_memory": [KEY_2],
	"eod_choice_freedom": [KEY_3],
}

func _ready() -> void:
	for action_name in ACTIONS:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		for keycode in ACTIONS[action_name]:
			var event := InputEventKey.new()
			event.keycode = keycode
			InputMap.action_add_event(action_name, event)

static func move_axis() -> float:
	return Input.get_axis("eod_move_left", "eod_move_right")

static func jump_pressed() -> bool:
	return Input.is_action_pressed("eod_jump")

static func jump_just_pressed() -> bool:
	return Input.is_action_just_pressed("eod_jump")

static func attack_just_pressed() -> bool:
	return Input.is_action_just_pressed("eod_attack")

static func echo_just_pressed() -> bool:
	return Input.is_action_just_pressed("eod_echo")

static func dash_just_pressed() -> bool:
	return Input.is_action_just_pressed("eod_dash")

static func interact_just_pressed() -> bool:
	return Input.is_action_just_pressed("eod_interact")

static func selected_echo() -> String:
	if Input.is_action_just_pressed("eod_choice_order"):
		return "Ordem"
	if Input.is_action_just_pressed("eod_choice_memory"):
		return "Memória"
	if Input.is_action_just_pressed("eod_choice_freedom"):
		return "Liberdade"
	return ""
