extends CanvasLayer

const MAIN_MENU := "res://godot/scenes/ui/main_menu.tscn"
const UI_FOCUS := preload("res://assets/audio/ui-focus.wav")
const UI_SELECT := preload("res://assets/audio/ui-select.wav")

var veil: ColorRect
var panel: PanelContainer
var resume_button: Button
var restart_button: Button
var title_button: Button
var volume_slider: HSlider
var music_slider: HSlider
var sfx_slider: HSlider
var ambience_slider: HSlider
var focus_audio: AudioStreamPlayer
var select_audio: AudioStreamPlayer
var main_content: VBoxContainer
var settings_content: VBoxContainer
var audio_content: VBoxContainer
var accessibility_content: VBoxContainer
var controls_content: VBoxContainer
var remap_buttons: Dictionary = {}
var awaiting_action: StringName = &""

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_interface()
	_build_audio()
	get_node("/root/Accessibility").input_device_changed.connect(_on_input_device_changed)
	hide()

func _on_input_device_changed(_is_gamepad: bool) -> void:
	if visible and controls_content != null and controls_content.visible and awaiting_action.is_empty():
		_refresh_remap_buttons()

func _unhandled_input(event: InputEvent) -> void:
	if not awaiting_action.is_empty() and event.is_pressed():
		if event is InputEventKey and event.keycode == KEY_ESCAPE:
			awaiting_action = &""
			_refresh_remap_buttons()
		elif event is InputEventKey or event is InputEventJoypadButton:
			get_node("/root/Accessibility").rebind_action(awaiting_action, event)
			awaiting_action = &""
			_refresh_remap_buttons()
		get_viewport().set_input_as_handled()
		return
	if not event.is_action_pressed("eod_pause"):
		return
	var world_map := get_node("/root/WorldMap")
	if world_map.map_open:
		world_map.set_map_open(false)
		get_viewport().set_input_as_handled()
		return
	if not visible and not _can_pause_current_scene():
		return
	get_viewport().set_input_as_handled()
	if visible:
		resume()
	else:
		pause()

func _can_pause_current_scene() -> bool:
	var current := get_tree().current_scene
	return is_instance_valid(current) and current.scene_file_path != MAIN_MENU

func pause() -> void:
	if not _can_pause_current_scene():
		return
	# Pausa é um estado absoluto de UX, não a continuação de um freeze-frame.
	# Limpar antes de pausar impede menu/transição em time_scale residual.
	get_node("/root/FeedbackDirector").cancel_hit_stop()
	show()
	_show_page(main_content)
	get_tree().paused = true
	resume_button.grab_focus()

func resume() -> void:
	hide()
	get_tree().paused = false

func _restart_checkpoint() -> void:
	var scene_path: String = get_node("/root/GameState").get_continue_scene()
	resume()
	get_node("/root/GameState").request_scene(scene_path)

func _return_to_title() -> void:
	resume()
	get_node("/root/GameState").request_scene(MAIN_MENU)

func _build_interface() -> void:
	veil = ColorRect.new()
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.color = Color(0.008, 0.01, 0.018, 0.86)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(veil)

	panel = PanelContainer.new()
	panel.position = Vector2(150.0, 20.0)
	panel.size = Vector2(340.0, 320.0)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.025, 0.028, 0.045, 0.98)
	panel_style.border_color = Color(0.34, 0.25, 0.17, 0.9)
	panel_style.set_border_width_all(1)
	panel_style.corner_radius_top_left = 3
	panel_style.corner_radius_top_right = 3
	panel_style.corner_radius_bottom_left = 3
	panel_style.corner_radius_bottom_right = 3
	panel.add_theme_stylebox_override("panel", panel_style)
	add_child(panel)

	var margins := MarginContainer.new()
	for side in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		margins.add_theme_constant_override(side, 18)
	panel.add_child(margins)

	var pages := Control.new()
	pages.custom_minimum_size = Vector2(304, 284)
	margins.add_child(pages)
	main_content = VBoxContainer.new()
	main_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	main_content.add_theme_constant_override("separation", 10)
	pages.add_child(main_content)

	var kicker := Label.new()
	kicker.text = "O TEMPO NÃO ESCUTA"
	kicker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kicker.add_theme_color_override("font_color", Color(0.58, 0.43, 0.25))
	kicker.add_theme_font_size_override("font_size", 10)
	main_content.add_child(kicker)

	var title := Label.new()
	title.text = "PAUSA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(0.9, 0.88, 0.82))
	title.add_theme_font_size_override("font_size", 24)
	main_content.add_child(title)

	var divider := HSeparator.new()
	main_content.add_child(divider)

	resume_button = _make_button("CONTINUAR")
	resume_button.pressed.connect(resume)
	main_content.add_child(resume_button)

	restart_button = _make_button("RETORNAR AO ALTAR")
	restart_button.pressed.connect(_restart_checkpoint)
	main_content.add_child(restart_button)

	var settings_button := _make_button("CONFIGURAÇÕES E ACESSIBILIDADE")
	settings_button.pressed.connect(func(): _show_page(settings_content))
	main_content.add_child(settings_button)

	title_button = _make_button("RETORNAR AO TÍTULO")
	title_button.pressed.connect(_return_to_title)
	main_content.add_child(title_button)

	var slot_label := Label.new()
	slot_label.text = "SLOT ÚNICO · salvamento automático por altar"
	slot_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	slot_label.add_theme_color_override("font_color", Color(0.56, 0.59, 0.66))
	slot_label.add_theme_font_size_override("font_size", 9)
	main_content.add_child(slot_label)

	var hint := Label.new()
	hint.text = "ESC / MENU · voltar"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", Color(0.48, 0.5, 0.56))
	hint.add_theme_font_size_override("font_size", 9)
	main_content.add_child(hint)

	settings_content = VBoxContainer.new()
	settings_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	settings_content.add_theme_constant_override("separation", 8)
	pages.add_child(settings_content)
	settings_content.add_child(_page_title("CONFIGURAÇÕES"))
	var audio_button := _make_button("ÁUDIO E VÍDEO")
	audio_button.pressed.connect(func(): _show_page(audio_content))
	settings_content.add_child(audio_button)
	var accessibility_button := _make_button("ACESSIBILIDADE")
	accessibility_button.pressed.connect(func(): _show_page(accessibility_content))
	settings_content.add_child(accessibility_button)
	var controls_button := _make_button("REMAPEAR CONTROLES")
	controls_button.pressed.connect(func(): _show_page(controls_content); _refresh_remap_buttons())
	settings_content.add_child(controls_button)
	var back_settings := _make_button("VOLTAR")
	back_settings.pressed.connect(func(): _show_page(main_content))
	settings_content.add_child(back_settings)

	audio_content = VBoxContainer.new()
	audio_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	audio_content.add_theme_constant_override("separation", 5)
	pages.add_child(audio_content)
	audio_content.add_child(_page_title("ÁUDIO E VÍDEO"))
	var audio_display := get_node("/root/AudioDisplay")
	volume_slider = _audio_slider(audio_display, "master")
	music_slider = _audio_slider(audio_display, "music")
	sfx_slider = _audio_slider(audio_display, "sfx")
	ambience_slider = _audio_slider(audio_display, "ambience")
	audio_content.add_child(_labeled_control("GERAL", volume_slider))
	audio_content.add_child(_labeled_control("MÚSICA", music_slider))
	audio_content.add_child(_labeled_control("EFEITOS", sfx_slider))
	audio_content.add_child(_labeled_control("AMBIENTE", ambience_slider))
	var fullscreen := _check_setting("TELA CHEIA", audio_display.fullscreen, func(value): audio_display.set_fullscreen(value))
	audio_content.add_child(fullscreen)
	var back_audio := _make_button("VOLTAR")
	back_audio.pressed.connect(func(): _show_page(settings_content))
	audio_content.add_child(back_audio)

	accessibility_content = VBoxContainer.new()
	accessibility_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	accessibility_content.add_theme_constant_override("separation", 8)
	pages.add_child(accessibility_content)
	accessibility_content.add_child(_page_title("ACESSIBILIDADE"))
	var accessibility := get_node("/root/Accessibility")
	var hud_slider := _make_slider(75, 135, accessibility.hud_scale * 100.0)
	hud_slider.value_changed.connect(func(value): accessibility.hud_scale = value / 100.0; accessibility.save_settings())
	accessibility_content.add_child(_labeled_control("ESCALA HUD", hud_slider))
	var shake_slider := _make_slider(0, 100, accessibility.shake_intensity * 100.0)
	shake_slider.value_changed.connect(func(value): accessibility.shake_intensity = value / 100.0; accessibility.save_settings())
	accessibility_content.add_child(_labeled_control("TREMOR", shake_slider))
	accessibility_content.add_child(_check_setting("REDUZIR FLASHES", accessibility.reduce_flashes, func(value): accessibility.reduce_flashes = value; accessibility.save_settings()))
	accessibility_content.add_child(_check_setting("ALTO CONTRASTE", accessibility.high_contrast, func(value): accessibility.high_contrast = value; accessibility.save_settings()))
	var back_accessibility := _make_button("VOLTAR")
	back_accessibility.pressed.connect(func(): _show_page(settings_content))
	accessibility_content.add_child(back_accessibility)

	controls_content = VBoxContainer.new()
	controls_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	controls_content.add_theme_constant_override("separation", 4)
	pages.add_child(controls_content)
	controls_content.add_child(_page_title("CONTROLES"))
	for action_name in [&"eod_jump", &"eod_attack", &"eod_echo", &"eod_dash", &"eod_interact", &"eod_map", &"eod_relic", &"eod_divine_manifestation"]:
		var remap := _make_button("")
		remap.custom_minimum_size.y = 27
		remap.pressed.connect(_begin_remap.bind(action_name))
		remap_buttons[action_name] = remap
		controls_content.add_child(remap)
	var back_controls := _make_button("VOLTAR")
	back_controls.pressed.connect(func(): awaiting_action = &""; _show_page(settings_content))
	controls_content.add_child(back_controls)
	_show_page(main_content)

func _page_title(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color(0.82, 0.88, 0.94))
	return label

func _make_slider(minimum: float, maximum: float, current: float) -> HSlider:
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = 1.0
	slider.value = current
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return slider

func _audio_slider(settings: Node, channel: String) -> HSlider:
	var slider := _make_slider(0, 100, settings.level(channel))
	slider.value_changed.connect(func(value): settings.set_level(channel, value))
	return slider

func _labeled_control(label_text: String, control: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	var label := Label.new()
	label.text = label_text
	label.custom_minimum_size.x = 104
	label.add_theme_font_size_override("font_size", 10)
	row.add_child(label)
	row.add_child(control)
	return row

func _check_setting(label_text: String, current: bool, callback: Callable) -> CheckBox:
	var check := CheckBox.new()
	check.text = label_text
	check.button_pressed = current
	check.toggled.connect(callback)
	return check

func _show_page(page: Control) -> void:
	if page == null:
		return
	for candidate in [main_content, settings_content, audio_content, accessibility_content, controls_content]:
		if candidate != null:
			candidate.visible = candidate == page
	var focusables := page.find_children("*", "Button", true, false)
	if not focusables.is_empty():
		(focusables[0] as Button).grab_focus()

func _begin_remap(action_name: StringName) -> void:
	awaiting_action = action_name
	_refresh_remap_buttons()

func _refresh_remap_buttons() -> void:
	var accessibility := get_node("/root/Accessibility")
	var labels := {
		&"eod_jump": "PULAR", &"eod_attack": "ATACAR", &"eod_echo": "ECO",
		&"eod_dash": "DASH", &"eod_interact": "INTERAGIR", &"eod_map": "MAPA", &"eod_relic": "RELÍQUIA",
		&"eod_divine_manifestation": "MANIFESTAÇÃO",
	}
	for action_name in remap_buttons:
		var suffix: String = "PRESSIONE UMA TECLA…" if awaiting_action == action_name else accessibility.binding_label(action_name)
		remap_buttons[action_name].text = "%s · %s" % [labels[action_name], suffix]

func _make_button(label: String) -> Button:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size.y = 34.0
	button.add_theme_font_size_override("font_size", 12)
	button.focus_entered.connect(_play_focus)
	button.pressed.connect(_play_select)
	return button

func _build_audio() -> void:
	focus_audio = AudioStreamPlayer.new()
	focus_audio.stream = UI_FOCUS
	focus_audio.volume_db = -18.0
	focus_audio.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(focus_audio)
	select_audio = AudioStreamPlayer.new()
	select_audio.stream = UI_SELECT
	select_audio.volume_db = -15.0
	select_audio.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(select_audio)
	for slider in [volume_slider, music_slider, sfx_slider, ambience_slider]:
		slider.focus_entered.connect(_play_focus)

func _play_focus() -> void:
	if DisplayServer.get_name() != "headless" and is_instance_valid(focus_audio):
		focus_audio.play()

func _play_select() -> void:
	if DisplayServer.get_name() != "headless" and is_instance_valid(select_audio):
		select_audio.play()
