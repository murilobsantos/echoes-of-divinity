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
	"eod_parry": [KEY_S],
	"eod_interact": [KEY_E],
	"eod_pause": [KEY_ESCAPE],
	"eod_map": [KEY_M, KEY_TAB],
	"eod_relic": [KEY_C],
	"eod_mobility_prototype": [KEY_R],
	"eod_divine_manifestation": [KEY_T],
	"eod_choice_order": [KEY_1],
	"eod_choice_memory": [KEY_2],
	"eod_choice_freedom": [KEY_3],
}
const JOYPAD_BUTTONS := {
	"eod_jump": [JOY_BUTTON_A],
	"eod_attack": [JOY_BUTTON_X],
	"eod_echo": [JOY_BUTTON_Y],
	"eod_dash": [JOY_BUTTON_RIGHT_SHOULDER],
	"eod_parry": [JOY_BUTTON_DPAD_DOWN],
	"eod_interact": [JOY_BUTTON_B],
	"eod_pause": [JOY_BUTTON_START],
	"eod_map": [JOY_BUTTON_BACK],
	"eod_relic": [JOY_BUTTON_LEFT_SHOULDER],
	"eod_mobility_prototype": [JOY_BUTTON_LEFT_SHOULDER],
	"eod_divine_manifestation": [JOY_BUTTON_RIGHT_STICK],
	"eod_choice_order": [JOY_BUTTON_DPAD_LEFT],
	"eod_choice_memory": [JOY_BUTTON_DPAD_UP],
	"eod_choice_freedom": [JOY_BUTTON_DPAD_RIGHT],
}

func _ready() -> void:
	for action_name in ACTIONS:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		for keycode in ACTIONS[action_name]:
			var event := InputEventKey.new()
			event.keycode = keycode
			_add_event_once(action_name, event)
	for action_name in JOYPAD_BUTTONS:
		for button_index in JOYPAD_BUTTONS[action_name]:
			var event := InputEventJoypadButton.new()
			event.button_index = button_index
			_add_event_once(action_name, event)
	_add_movement_axis("eod_move_left", -1.0)
	_add_movement_axis("eod_move_right", 1.0)

func _add_movement_axis(action_name: String, axis_value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = JOY_AXIS_LEFT_X
	event.axis_value = axis_value
	_add_event_once(action_name, event)

func _add_event_once(action_name: StringName, event: InputEvent) -> void:
	if not InputMap.action_has_event(action_name, event):
		InputMap.action_add_event(action_name, event)

static func move_axis() -> float:
	return Input.get_axis("eod_move_left", "eod_move_right")

static func jump_pressed() -> bool:
	return Input.is_action_pressed("eod_jump")

static func jump_just_pressed() -> bool:
	return Input.is_action_just_pressed("eod_jump")

static func attack_just_pressed() -> bool:
	return Input.is_action_just_pressed("eod_attack")

static func attack_pressed() -> bool:
	return Input.is_action_pressed("eod_attack")

static func attack_just_released() -> bool:
	return Input.is_action_just_released("eod_attack")

static func echo_just_pressed() -> bool:
	return Input.is_action_just_pressed("eod_echo")

static func dash_just_pressed() -> bool:
	return Input.is_action_just_pressed("eod_dash")

static func parry_just_pressed() -> bool:
	return Input.is_action_just_pressed("eod_parry")

static func interact_just_pressed() -> bool:
	return Input.is_action_just_pressed("eod_interact")

static func mobility_prototype_just_pressed() -> bool:
	return Input.is_action_just_pressed("eod_mobility_prototype")

static func divine_manifestation_just_pressed() -> bool:
	return Input.is_action_just_pressed("eod_divine_manifestation")

static func relic_just_pressed() -> bool:
	return Input.is_action_just_pressed("eod_relic")

static func selected_echo() -> String:
	if Input.is_action_just_pressed("eod_choice_order"):
		return "Ordem"
	if Input.is_action_just_pressed("eod_choice_memory"):
		return "Memória"
	if Input.is_action_just_pressed("eod_choice_freedom"):
		return "Liberdade"
	return ""
