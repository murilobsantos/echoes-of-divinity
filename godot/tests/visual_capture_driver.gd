extends Node

const CaptureGuard := preload("res://godot/tests/capture_runtime_guard.gd")

@export_file("*.tscn") var target_scene := ""
@export var output_file := "res://tmp/audit-captures/runtime_capture.png"
@export var player_override := Vector2.INF
@export var show_pause := false
@export var pause_page := ""
@export var show_map := false
@export var capture_delay := 0.3
@export var method_to_call := ""
@export var ignore_saved_collectibles := false

func _ready() -> void:
	if not CaptureGuard.isolate(get_tree()):
		return
	if ignore_saved_collectibles:
		var game_state := get_node_or_null("/root/GameState")
		if game_state:
			game_state.profile["collectibles"] = []
	var packed := load(target_scene) as PackedScene
	var scene: Node = packed.instantiate()
	add_child(scene)
	if player_override != Vector2.INF:
		var player := scene.get_node_or_null("World/Player") as Node2D
		if player:
			player.global_position = player_override
			var camera := player.get_node_or_null("Camera2D") as Camera2D
			if camera:
				camera.position_smoothing_enabled = false
				camera.reset_smoothing()
	await get_tree().create_timer(capture_delay).timeout
	if not method_to_call.is_empty() and scene.has_method(method_to_call):
		scene.call(method_to_call)
		await get_tree().create_timer(0.12).timeout
	if show_pause:
		var pause_menu := get_node("/root/PauseMenu")
		pause_menu.pause()
		if not pause_page.is_empty():
			pause_menu._show_page(pause_menu.get(pause_page + "_content"))
		await get_tree().create_timer(0.12, true, false, true).timeout
	if show_map:
		var game_state := get_node("/root/GameState")
		game_state.profile["visited_rooms"] = ["chamber", "gardens", "broken_agora", "archive", "freedom"]
		var world_map := get_node("/root/WorldMap")
		world_map.current_room_id = "freedom"
		world_map.set_map_open(true)
		await get_tree().create_timer(0.12, true, false, true).timeout
	var absolute_output := ProjectSettings.globalize_path(output_file)
	DirAccess.make_dir_recursive_absolute(absolute_output.get_base_dir())
	get_viewport().get_texture().get_image().save_png(absolute_output)
	if show_map:
		get_node("/root/WorldMap").set_map_open(false)
	if show_pause:
		get_node("/root/PauseMenu").resume()
	scene.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().quit()
