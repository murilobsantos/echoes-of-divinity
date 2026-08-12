extends Node

signal settings_changed
signal input_device_changed(is_gamepad: bool)

const DEFAULT_SETTINGS_PATH := "user://echoes_of_divinity_settings.cfg"

var settings_path := DEFAULT_SETTINGS_PATH

var hud_scale := 1.0
var shake_intensity := 1.0
var reduce_flashes := false
var high_contrast := false
var last_input_is_gamepad := false

const BINDING_TOKENS := {
	"{jump}": &"eod_jump",
	"{attack}": &"eod_attack",
	"{echo}": &"eod_echo",
	"{dash}": &"eod_dash",
	"{interact}": &"eod_interact",
	"{map}": &"eod_map",
	"{relic}": &"eod_relic",
	"{manifestation}": &"eod_divine_manifestation",
	"{choice_order}": &"eod_choice_order",
	"{choice_memory}": &"eod_choice_memory",
	"{choice_freedom}": &"eod_choice_freedom",
}

func _ready() -> void:
	load_settings()

func _input(event: InputEvent) -> void:
	var next_is_gamepad := last_input_is_gamepad
	var recognized := false
	if event is InputEventJoypadButton:
		next_is_gamepad = true
		recognized = true
	elif event is InputEventJoypadMotion and absf(event.axis_value) >= 0.5:
		# Drift de analógico não deve substituir um prompt de teclado.
		next_is_gamepad = true
		recognized = true
	elif event is InputEventKey or event is InputEventMouseButton:
		next_is_gamepad = false
		recognized = true
	if recognized and next_is_gamepad != last_input_is_gamepad:
		last_input_is_gamepad = next_is_gamepad
		input_device_changed.emit(last_input_is_gamepad)

func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(settings_path) != OK:
		return
	hud_scale = clampf(float(config.get_value("accessibility", "hud_scale", 1.0)), 0.75, 1.35)
	shake_intensity = clampf(float(config.get_value("accessibility", "shake_intensity", 1.0)), 0.0, 1.0)
	reduce_flashes = bool(config.get_value("accessibility", "reduce_flashes", false))
	high_contrast = bool(config.get_value("accessibility", "high_contrast", false))
	if config.has_section("bindings"):
		for action_name in config.get_section_keys("bindings"):
			if not InputMap.has_action(action_name):
				continue
			var stored_binding = config.get_value("bindings", action_name, 0)
			if stored_binding is Dictionary:
				var keycode := int(stored_binding.get("keyboard", 0))
				var joy_button := int(stored_binding.get("joypad", -1))
				if keycode > 0:
					_rebind_keyboard(action_name, keycode)
				if joy_button >= 0:
					_rebind_joypad(action_name, joy_button)
			else:
				# Compatibilidade com o formato v1, que armazenava apenas um inteiro.
				var legacy_keycode := int(stored_binding)
				if legacy_keycode > 0:
					_rebind_keyboard(action_name, legacy_keycode)

func save_settings() -> void:
	var config := ConfigFile.new()
	config.load(settings_path)
	config.set_value("accessibility", "hud_scale", hud_scale)
	config.set_value("accessibility", "shake_intensity", shake_intensity)
	config.set_value("accessibility", "reduce_flashes", reduce_flashes)
	config.set_value("accessibility", "high_contrast", high_contrast)
	config.save(settings_path)
	settings_changed.emit()

func rebind_action(action_name: StringName, event: InputEvent) -> bool:
	if not InputMap.has_action(action_name) or not (event is InputEventKey or event is InputEventJoypadButton):
		return false
	if event is InputEventKey:
		_rebind_keyboard(action_name, event.physical_keycode if event.physical_keycode > 0 else event.keycode)
	else:
		_rebind_joypad(action_name, (event as InputEventJoypadButton).button_index)
	_persist_binding(action_name)
	settings_changed.emit()
	return true

func _rebind_keyboard(action_name: StringName, keycode: int) -> void:
	for old_event in InputMap.action_get_events(action_name):
		if old_event is InputEventKey:
			InputMap.action_erase_event(action_name, old_event)
	var replacement := InputEventKey.new()
	replacement.physical_keycode = keycode
	InputMap.action_add_event(action_name, replacement)

func _rebind_joypad(action_name: StringName, button_index: int) -> void:
	for old_event in InputMap.action_get_events(action_name):
		if old_event is InputEventJoypadButton:
			InputMap.action_erase_event(action_name, old_event)
	var replacement := InputEventJoypadButton.new()
	replacement.button_index = button_index
	InputMap.action_add_event(action_name, replacement)

func _persist_binding(action_name: StringName) -> void:
	var keyboard := 0
	var joypad := -1
	for input_event in InputMap.action_get_events(action_name):
		if input_event is InputEventKey and keyboard == 0:
			keyboard = input_event.physical_keycode if input_event.physical_keycode > 0 else input_event.keycode
		elif input_event is InputEventJoypadButton and joypad < 0:
			joypad = input_event.button_index
	var config := ConfigFile.new()
	config.load(settings_path)
	config.set_value("bindings", action_name, {"keyboard": keyboard, "joypad": joypad})
	var save_error := config.save(settings_path)
	if save_error != OK:
		push_warning("Não foi possível persistir o binding %s: erro %s" % [action_name, save_error])

func binding_label(action_name: StringName) -> String:
	var events := InputMap.action_get_events(action_name)
	if last_input_is_gamepad:
		for event in events:
			if event is InputEventJoypadButton:
				return _joy_label(event.button_index)
	for event in events:
		if event is InputEventKey:
			return OS.get_keycode_string(event.physical_keycode if event.physical_keycode > 0 else event.keycode)
	for event in events:
		if event is InputEventJoypadButton:
			return _joy_label(event.button_index)
	return "—"

func format_binding_tokens(text: String) -> String:
	var formatted := text
	for token in BINDING_TOKENS:
		formatted = formatted.replace(token, binding_label(BINDING_TOKENS[token]))
	return formatted

func contains_binding_token(text: String) -> bool:
	for token in BINDING_TOKENS:
		if token in text:
			return true
	return false

func _joy_label(button: int) -> String:
	var names := {
		JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y",
		JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB",
		JOY_BUTTON_START: "MENU", JOY_BUTTON_BACK: "SELECT", JOY_BUTTON_RIGHT_STICK: "R3",
		JOY_BUTTON_DPAD_UP: "↑", JOY_BUTTON_DPAD_DOWN: "↓",
		JOY_BUTTON_DPAD_LEFT: "←", JOY_BUTTON_DPAD_RIGHT: "→",
	}
	return str(names.get(button, "BOTÃO %d" % button))
