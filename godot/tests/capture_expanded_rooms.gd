extends Node

const CaptureGuard := preload("res://godot/tests/capture_runtime_guard.gd")

const ROOMS := {
	"root_crypt": "res://godot/scenes/world/root_crypt.tscn",
	"votive_ossuary": "res://godot/scenes/world/votive_ossuary.tscn",
	"broken_agora": "res://godot/scenes/world/broken_agora.tscn",
	"memory_annex": "res://godot/scenes/world/memory_annex.tscn",
	"wind_crypt": "res://godot/scenes/world/wind_crypt.tscn",
	"processional_bridge": "res://godot/scenes/world/processional_bridge.tscn",
	"herald_approach": "res://godot/scenes/world/herald_approach.tscn",
}

func _ready() -> void:
	if not CaptureGuard.isolate(get_tree()):
		return
	var game_state := get_node("/root/GameState")
	game_state.profile["echo"] = "Memória"
	var output_dir := ProjectSettings.globalize_path("res://tmp/audit-captures/expanded-rooms")
	DirAccess.make_dir_recursive_absolute(output_dir)
	for room_name in ROOMS:
		var room := (load(ROOMS[room_name]) as PackedScene).instantiate()
		add_child(room)
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().create_timer(0.18).timeout
		var image := get_viewport().get_texture().get_image()
		image.save_png(output_dir.path_join(room_name + ".png"))
		var player := room.get_node("World/Player") as CharacterBody2D
		# A origem física do Vaso coincide com a superfície y=304 destas salas.
		# O valor legado 296 capturava um frame de queda e simulava flutuação.
		player.global_position = Vector2(655, 304)
		var camera := player.get_node("Camera2D") as Camera2D
		camera.position_smoothing_enabled = false
		camera.reset_smoothing()
		var area_reveal := room.get_node_or_null("CanvasLayer/GameHUD/AreaReveal") as Control
		if area_reveal != null:
			area_reveal.visible = false
		await get_tree().process_frame
		await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(output_dir.path_join(room_name + "_mid.png"))
		room.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
	get_tree().quit()
