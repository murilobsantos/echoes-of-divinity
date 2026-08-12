extends SceneTree

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _run() -> void:
	var accessibility = get_root().get_node("Accessibility")
	var original_shake: float = accessibility.shake_intensity
	accessibility.shake_intensity = 0.0
	var camera := CameraDirector.new()
	get_root().add_child(camera)
	camera.add_impact(9.0)
	_expect(camera._impact_remaining == 0.0, "tremor zero ainda move câmera")
	accessibility.shake_intensity = original_shake
	for action_name in [&"eod_jump", &"eod_attack", &"eod_echo", &"eod_dash", &"eod_interact", &"eod_map", &"eod_relic", &"eod_divine_manifestation"]:
		_expect(not accessibility.binding_label(action_name).is_empty(), "ação sem glifo adaptativo: %s" % action_name)
	var original_device: bool = accessibility.last_input_is_gamepad
	accessibility.last_input_is_gamepad = false
	var keyboard_interact: String = accessibility.binding_label(&"eod_interact")
	_expect(
		accessibility.format_binding_tokens("{interact} · ouvir") == "%s · ouvir" % keyboard_interact,
		"token de interação não resolve o binding de teclado corrente"
	)
	var drift := InputEventJoypadMotion.new()
	drift.axis = JOY_AXIS_LEFT_X
	drift.axis_value = 0.1
	accessibility._input(drift)
	_expect(not accessibility.last_input_is_gamepad, "drift analógico substitui glifo de teclado")
	var hud := (load("res://godot/scenes/ui/game_hud.tscn") as PackedScene).instantiate() as GameHud
	get_root().add_child(hud)
	await process_frame
	hud.set_prompt("{interact} · ouvir")
	_expect(hud.prompt.text.begins_with(keyboard_interact), "HUD não renderiza binding de teclado")
	var joy_input := InputEventJoypadButton.new()
	joy_input.button_index = JOY_BUTTON_B
	joy_input.pressed = true
	accessibility._input(joy_input)
	_expect(hud.prompt.text == "B · ouvir", "HUD não troca o prompt ao detectar gamepad")
	_expect(
		accessibility.format_binding_tokens("{choice_order}/{choice_memory}/{choice_freedom}") == "←/↑/→",
		"escolhas de Eco não usam direcional legível no gamepad"
	)
	var keyboard_input := InputEventKey.new()
	keyboard_input.physical_keycode = KEY_E
	keyboard_input.pressed = true
	accessibility._input(keyboard_input)
	_expect(hud.prompt.text.begins_with(keyboard_interact), "HUD não retorna ao binding remapeado do teclado")
	for prompt_source_path in [
		"res://godot/scripts/chamber_awaken.gd",
		"res://godot/scripts/gardens_dead.gd",
		"res://godot/scripts/memory_archive.gd",
		"res://godot/scripts/freedom_threshold.gd",
		"res://godot/scripts/combat_lab.gd",
		"res://godot/scripts/world/echo_child_reencounter.gd",
	]:
		var prompt_source := FileAccess.get_file_as_string(prompt_source_path)
		_expect(not "E/B" in prompt_source and not "F/X" in prompt_source and not "Q/Y" in prompt_source, "prompt público conserva binding fixo: %s" % prompt_source_path)
	hud.queue_free()
	accessibility.last_input_is_gamepad = original_device
	var binding_test_path := "user://accessibility-binding-contract.cfg"
	var binding_test_absolute := ProjectSettings.globalize_path(binding_test_path)
	if FileAccess.file_exists(binding_test_path):
		DirAccess.remove_absolute(binding_test_absolute)
	var binding_test_action := &"eod_accessibility_contract"
	InputMap.add_action(binding_test_action)
	var default_key := InputEventKey.new()
	default_key.physical_keycode = KEY_K
	InputMap.action_add_event(binding_test_action, default_key)
	var default_button := InputEventJoypadButton.new()
	default_button.button_index = JOY_BUTTON_A
	InputMap.action_add_event(binding_test_action, default_button)
	var isolated_accessibility = load("res://godot/scripts/accessibility_settings.gd").new()
	isolated_accessibility.settings_path = binding_test_path
	var replacement_key := InputEventKey.new()
	replacement_key.physical_keycode = KEY_P
	_expect(isolated_accessibility.rebind_action(binding_test_action, replacement_key), "remap de teclado foi rejeitado")
	var replacement_button := InputEventJoypadButton.new()
	replacement_button.button_index = JOY_BUTTON_Y
	_expect(isolated_accessibility.rebind_action(binding_test_action, replacement_button), "remap de controle foi rejeitado")
	var binding_config := ConfigFile.new()
	_expect(binding_config.load(binding_test_path) == OK, "bindings não foram persistidos")
	var stored_binding = binding_config.get_value("bindings", binding_test_action, {})
	_expect(
		stored_binding is Dictionary
			and int(stored_binding.get("keyboard", 0)) == KEY_P
			and int(stored_binding.get("joypad", -1)) == JOY_BUTTON_Y,
		"persistência não conserva teclado e controle na mesma ação"
	)
	InputMap.action_erase_events(binding_test_action)
	InputMap.action_add_event(binding_test_action, default_key)
	InputMap.action_add_event(binding_test_action, default_button)
	isolated_accessibility.load_settings()
	isolated_accessibility.last_input_is_gamepad = false
	_expect(isolated_accessibility.binding_label(binding_test_action) == "P", "binding de teclado não sobrevive ao reload")
	isolated_accessibility.last_input_is_gamepad = true
	_expect(isolated_accessibility.binding_label(binding_test_action) == "Y", "binding de controle não sobrevive ao reload")
	var legacy_config := ConfigFile.new()
	legacy_config.set_value("bindings", binding_test_action, KEY_L)
	_expect(legacy_config.save(binding_test_path) == OK, "fixture de binding legado não foi criada")
	isolated_accessibility.load_settings()
	isolated_accessibility.last_input_is_gamepad = false
	_expect(isolated_accessibility.binding_label(binding_test_action) == "L", "binding numérico legado não foi migrado em memória")
	isolated_accessibility.last_input_is_gamepad = true
	_expect(isolated_accessibility.binding_label(binding_test_action) == "Y", "migração legada apagou binding de controle existente")
	InputMap.erase_action(binding_test_action)
	isolated_accessibility.free()
	if FileAccess.file_exists(binding_test_path):
		DirAccess.remove_absolute(binding_test_absolute)
	var pause = get_root().get_node("PauseMenu")
	_expect(pause.remap_buttons.size() == 8, "menu não expõe remapeamento dos verbos principais")
	_expect(pause.remap_buttons.has(&"eod_divine_manifestation"), "Manifestação pública ficou fora do remapeamento")
	await process_frame
	var controls_rect: Rect2 = pause.controls_content.get_global_rect().grow(0.5)
	for remap_button in pause.remap_buttons.values():
		_expect(
			controls_rect.encloses((remap_button as Control).get_global_rect()),
			"oitava ação extrapola o painel de controles 640x360"
		)
	_expect(pause.audio_content != null and pause.accessibility_content != null, "configuração não separa áudio/vídeo de acessibilidade")
	for slider in [pause.volume_slider, pause.music_slider, pause.sfx_slider, pause.ambience_slider]:
		_expect(slider != null, "mix separado não está exposto ao jogador")
	var audio_display = get_root().get_node("AudioDisplay")
	for channel in ["master", "music", "sfx", "ambience"]:
		_expect(audio_display.level(channel) >= 0.0, "canal sem configuração persistente: %s" % channel)
	var pause_source := FileAccess.get_file_as_string("res://godot/scripts/ui/pause_menu.gd")
	_expect(pause_source.contains("SLOT ÚNICO"), "política de slots permanece implícita")
	_expect(pause_source.contains("REDUZIR FLASHES") and pause_source.contains("ALTO CONTRASTE"), "opções visuais não estão no menu")
	var altar := (load("res://godot/scenes/world/progression_altar.tscn") as PackedScene).instantiate()
	var altar_panel := altar.get_node("ShopLayer/Panel") as Control
	_expect(altar_panel.offset_left >= 0.0 and altar_panel.offset_top >= 0.0 and altar_panel.offset_right <= 640.0 and altar_panel.offset_bottom <= 360.0, "painel do altar extrapola o viewport lógico 640x360")
	var altar_source := FileAccess.get_file_as_string("res://godot/scripts/world/progression_altar.gd")
	_expect(altar_source.contains("eod_choice_order") and altar_source.contains("binding_label"), "altar ainda comunica teclas fixas em vez de glifos adaptativos")
	altar.free()
	camera.queue_free()
	await process_frame
	if failures.is_empty():
		print("PASS accessibility_contract_test: remap, glifos e redução sensorial")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL accessibility_contract_test: %s" % failure)
	quit(1)
