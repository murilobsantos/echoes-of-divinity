extends Node

const SAVE_PATH := "user://echoes_of_divinity_save.json"

var profile: Dictionary = {
	"echo": "Nenhum",
	"checkpoint_scene": "res://godot/scenes/vertical_slice.tscn",
	"checkpoint_position": [130.0, 240.0],
	"defeated_bosses": [],
}

func _ready() -> void:
	load_profile()

func load_profile() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var parsed = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		for key in profile:
			if parsed.has(key):
				profile[key] = parsed[key]

func save_profile() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(profile))

func set_echo(echo_name: String) -> void:
	profile.echo = echo_name
	save_profile()

func set_checkpoint(scene_path: String, position: Vector2) -> void:
	profile.checkpoint_scene = scene_path
	profile.checkpoint_position = [position.x, position.y]
	save_profile()

func get_checkpoint(scene_path: String, fallback: Vector2) -> Vector2:
	if profile.checkpoint_scene != scene_path or not (profile.checkpoint_position is Array) or profile.checkpoint_position.size() != 2:
		return fallback
	return Vector2(float(profile.checkpoint_position[0]), float(profile.checkpoint_position[1]))

func mark_boss_defeated(boss_id: String) -> void:
	if not profile.defeated_bosses.has(boss_id):
		profile.defeated_bosses.append(boss_id)
		save_profile()

func is_boss_defeated(boss_id: String) -> bool:
	return profile.defeated_bosses.has(boss_id)
