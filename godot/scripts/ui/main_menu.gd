extends Control

const FIRST_SCENE := "res://godot/scenes/vertical_slice.tscn"

@onready var continue_button: Button = $MenuPanel/Content/Buttons/Continue
@onready var new_game_button: Button = $MenuPanel/Content/Buttons/NewGame
@onready var options_button: Button = $MenuPanel/Content/Buttons/Options
@onready var quit_button: Button = $MenuPanel/Content/Buttons/Quit
@onready var options_panel: Panel = $OptionsPanel
@onready var volume_slider: HSlider = $OptionsPanel/Content/Volume
@onready var music_slider: HSlider = $OptionsPanel/Content/Music
@onready var sfx_slider: HSlider = $OptionsPanel/Content/SFX
@onready var ambience_slider: HSlider = $OptionsPanel/Content/Ambience
@onready var fullscreen_toggle: CheckButton = $OptionsPanel/Content/Fullscreen
@onready var options_back: Button = $OptionsPanel/Content/Back
@onready var confirmation: Panel = $Confirmation
@onready var confirm_yes: Button = $Confirmation/Content/Actions/Yes
@onready var confirm_no: Button = $Confirmation/Content/Actions/No
@onready var game_state: Node = get_node("/root/GameState")
@onready var ambient_audio: AudioStreamPlayer = $Audio/Ambient
@onready var focus_audio: AudioStreamPlayer = $Audio/Focus
@onready var select_audio: AudioStreamPlayer = $Audio/Select

func _ready() -> void:
	continue_button.disabled = not game_state.has_save_profile()
	continue_button.pressed.connect(_continue_game)
	new_game_button.pressed.connect(_request_new_game)
	options_button.pressed.connect(_open_options)
	quit_button.pressed.connect(func(): get_tree().quit())
	options_back.pressed.connect(_close_options)
	confirm_yes.pressed.connect(_start_new_game)
	confirm_no.pressed.connect(_cancel_new_game)
	volume_slider.value_changed.connect(_set_master_volume)
	music_slider.value_changed.connect(_set_bus_volume.bind("music"))
	sfx_slider.value_changed.connect(_set_bus_volume.bind("sfx"))
	ambience_slider.value_changed.connect(_set_bus_volume.bind("ambience"))
	fullscreen_toggle.toggled.connect(_set_fullscreen)
	_load_settings()
	_bind_ui_audio()
	(continue_button if not continue_button.disabled else new_game_button).grab_focus()
	if DisplayServer.get_name() != "headless":
		ambient_audio.play()

func _exit_tree() -> void:
	for audio_player in [ambient_audio, focus_audio, select_audio]:
		audio_player.stop()
		audio_player.stream = null

func _bind_ui_audio() -> void:
	var controls: Array[Control] = [
		continue_button, new_game_button, options_button, quit_button,
		volume_slider, music_slider, sfx_slider, ambience_slider,
		fullscreen_toggle, options_back, confirm_yes, confirm_no,
	]
	for control in controls:
		control.focus_entered.connect(_play_focus)
	for button in [continue_button, new_game_button, options_button, quit_button, fullscreen_toggle, options_back, confirm_yes, confirm_no]:
		button.pressed.connect(_play_select)

func _play_focus() -> void:
	if DisplayServer.get_name() != "headless":
		focus_audio.play()

func _play_select() -> void:
	if DisplayServer.get_name() != "headless":
		select_audio.play()

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if confirmation.visible:
		_cancel_new_game()
	elif options_panel.visible:
		_close_options()

func _continue_game() -> void:
	var scene_path: String = game_state.get_continue_scene()
	game_state.request_scene(scene_path)

func _request_new_game() -> void:
	confirmation.visible = true
	$MenuPanel.visible = false
	confirm_no.grab_focus()

func _cancel_new_game() -> void:
	confirmation.visible = false
	$MenuPanel.visible = true
	new_game_button.grab_focus()

func _start_new_game() -> void:
	game_state.reset_profile()
	game_state.request_scene(FIRST_SCENE)

func _open_options() -> void:
	options_panel.visible = true
	$MenuPanel.visible = false
	$Brand.visible = false
	$Emblem.visible = false
	volume_slider.grab_focus()

func _close_options() -> void:
	_save_settings()
	options_panel.visible = false
	$MenuPanel.visible = true
	$Brand.visible = true
	$Emblem.visible = true
	options_button.grab_focus()

func _set_master_volume(value: float) -> void:
	get_node("/root/AudioDisplay").set_level("master", value)

func _set_bus_volume(value: float, channel: String) -> void:
	get_node("/root/AudioDisplay").set_level(channel, value)

func _set_fullscreen(enabled: bool) -> void:
	get_node("/root/AudioDisplay").set_fullscreen(enabled)

func _load_settings() -> void:
	var settings := get_node("/root/AudioDisplay")
	volume_slider.set_value_no_signal(settings.level("master"))
	music_slider.set_value_no_signal(settings.level("music"))
	sfx_slider.set_value_no_signal(settings.level("sfx"))
	ambience_slider.set_value_no_signal(settings.level("ambience"))
	fullscreen_toggle.set_pressed_no_signal(settings.fullscreen)

func _save_settings() -> void:
	get_node("/root/AudioDisplay").save_settings()
