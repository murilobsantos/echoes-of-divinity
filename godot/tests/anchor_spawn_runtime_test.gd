extends SceneTree

const FLOOR_Y := 298.0

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _run() -> void:
	var game_state := root.get_node("GameState")
	game_state.persistence_enabled = false
	# An existing, unrelated scene guarantees every room exercises its authored
	# fallback instead of whatever checkpoint happens to live in user://.
	game_state.profile.checkpoint_scene = "res://godot/scenes/ui/main_menu.tscn"
	var room_paths := [
		"res://godot/scenes/vertical_slice.tscn",
		"res://godot/scenes/gardens_dead.tscn",
		"res://godot/scenes/memory_archive.tscn",
		"res://godot/scenes/freedom_threshold.tscn",
		"res://godot/scenes/sanctuary_final.tscn",
	]
	for room_path in room_paths:
		var room := (load(room_path) as PackedScene).instantiate()
		root.add_child(room)
		var player := room.get_node("World/Player") as CharacterBody2D
		_expect(is_equal_approx(player.global_position.y, FLOOR_Y), "%s inicia em y=%s" % [room_path, player.global_position.y])
		room.free()

	if failures.is_empty():
		print("PASS anchor_spawn_runtime_test: cinco entradas autorais começam sobre a superfície física")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL anchor_spawn_runtime_test: %s" % failure)
	quit(1)
