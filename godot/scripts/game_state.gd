extends Node

const SAVE_PATH := "user://echoes_of_divinity_save.json"
const SAVE_VERSION := 3
const DEFAULT_CHECKPOINT_SCENE := "res://godot/scenes/vertical_slice.tscn"
const DEFAULT_CHECKPOINT_POSITION := Vector2(130.0, 240.0)

var profile: Dictionary = {
	"version": SAVE_VERSION,
	"echo": "Nenhum",
	"checkpoint_scene": DEFAULT_CHECKPOINT_SCENE,
	"checkpoint_position": [DEFAULT_CHECKPOINT_POSITION.x, DEFAULT_CHECKPOINT_POSITION.y],
	"defeated_bosses": [],
	"collectibles": [],
}

func _ready() -> void:
	load_profile()

func load_profile() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var parsed = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_warning("Save inválido ignorado; o perfil padrão será usado.")
		return
	profile = _migrate_profile(parsed)

func _migrate_profile(saved: Dictionary) -> Dictionary:
	# O formato inicial não possuía versão. Migração é intencionalmente defensiva:
	# somente dados que a runtime atual entende sobrevivem ao carregamento.
	var migrated := profile.duplicate(true)
	var saved_version := int(saved.get("version", 0))
	var candidate_echo := str(saved.get("echo", migrated.echo))
	migrated.echo = candidate_echo if candidate_echo in ["Nenhum", "Ordem", "Memória", "Liberdade"] else "Nenhum"
	var scene_path := str(saved.get("checkpoint_scene", migrated.checkpoint_scene))
	migrated.checkpoint_scene = scene_path if ResourceLoader.exists(scene_path) else DEFAULT_CHECKPOINT_SCENE
	var position = saved.get("checkpoint_position", migrated.checkpoint_position)
	if position is Array and position.size() == 2 and is_finite(float(position[0])) and is_finite(float(position[1])):
		migrated.checkpoint_position = [float(position[0]), float(position[1])]
	else:
		migrated.checkpoint_position = [DEFAULT_CHECKPOINT_POSITION.x, DEFAULT_CHECKPOINT_POSITION.y]
	var bosses = saved.get("defeated_bosses", [])
	migrated.defeated_bosses = bosses.filter(func(boss_id): return boss_id is String)
	var collectibles = saved.get("collectibles", [])
	migrated.collectibles = collectibles.filter(func(item_id): return item_id is String)
	migrated.version = SAVE_VERSION
	if saved_version != SAVE_VERSION:
		call_deferred("save_profile")
	return migrated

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

func collect(item_id: String) -> bool:
	if item_id.is_empty() or profile.collectibles.has(item_id):
		return false
	profile.collectibles.append(item_id)
	save_profile()
	return true

func has_collectible(item_id: String) -> bool:
	return profile.collectibles.has(item_id)

func reset_profile() -> void:
	# Disponível para o futuro menu de QA/configurações. Não é chamado em runtime
	# sem intenção explícita do jogador.
	profile = {
		"version": SAVE_VERSION,
		"echo": "Nenhum",
		"checkpoint_scene": DEFAULT_CHECKPOINT_SCENE,
		"checkpoint_position": [DEFAULT_CHECKPOINT_POSITION.x, DEFAULT_CHECKPOINT_POSITION.y],
		"defeated_bosses": [],
		"collectibles": [],
	}
	save_profile()
