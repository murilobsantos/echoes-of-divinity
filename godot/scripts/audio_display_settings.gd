class_name AudioDisplaySettings
extends Node

signal settings_changed

const SETTINGS_PATH := "user://echoes_of_divinity_settings.cfg"
const DEFAULT_LEVELS := {
	"master": 80.0,
	"music": 72.0,
	"sfx": 86.0,
	"ambience": 68.0,
}
const BUS_NAMES := {
	"master": "Master",
	"music": "Music",
	"sfx": "SFX",
	"ambience": "Ambience",
}

var levels: Dictionary = DEFAULT_LEVELS.duplicate(true)
var fullscreen := false

func _ready() -> void:
	load_settings()
	apply_all()

func load_settings() -> void:
	var config := ConfigFile.new()
	var loaded := config.load(SETTINGS_PATH) == OK
	for channel in DEFAULT_LEVELS:
		var fallback: float = DEFAULT_LEVELS[channel]
		levels[channel] = clampf(float(config.get_value("audio", channel, fallback)) if loaded else fallback, 0.0, 100.0)
	var window_is_fullscreen := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	fullscreen = bool(config.get_value("display", "fullscreen", window_is_fullscreen)) if loaded else window_is_fullscreen

func level(channel: String) -> float:
	return float(levels.get(channel, DEFAULT_LEVELS.get(channel, 80.0)))

func set_level(channel: String, value: float, persist := true) -> void:
	if not BUS_NAMES.has(channel):
		push_warning("Canal de áudio desconhecido: %s" % channel)
		return
	levels[channel] = clampf(value, 0.0, 100.0)
	_apply_bus(channel)
	if persist:
		save_settings()

func set_fullscreen(enabled: bool, persist := true) -> void:
	fullscreen = enabled
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED)
	if persist:
		save_settings()

func apply_all() -> void:
	for channel in BUS_NAMES:
		_apply_bus(channel)
	set_fullscreen(fullscreen, false)

func save_settings() -> void:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	for channel in levels:
		config.set_value("audio", channel, levels[channel])
	config.set_value("display", "fullscreen", fullscreen)
	config.save(SETTINGS_PATH)
	settings_changed.emit()

func _apply_bus(channel: String) -> void:
	var bus_index := AudioServer.get_bus_index(str(BUS_NAMES[channel]))
	if bus_index < 0:
		push_warning("Bus de áudio ausente: %s" % BUS_NAMES[channel])
		return
	var linear := float(levels[channel]) / 100.0
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(maxf(linear, 0.001)))
	AudioServer.set_bus_mute(bus_index, linear <= 0.0)
