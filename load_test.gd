extends SceneTree

func _init() -> void:
	var scenes: Array[String] = []
	_collect_scenes("res://godot/scenes", scenes)
	var loaded := 0
	var failed: Array[String] = []
	for path in scenes:
		var packed: PackedScene = load(path)
		if packed == null:
			failed.append(path + " (load returned null)")
			continue
		var inst: Node = packed.instantiate()
		if inst == null:
			failed.append(path + " (instantiate returned null)")
			continue
		inst.queue_free()
		loaded += 1
	print("LOAD TEST: %d/%d scenes load" % [loaded, scenes.size()])
	for f in failed:
		print("LOAD FAIL: " + f)
	_check_wall("res://godot/scenes/sanctuary_final.tscn", "RDWall", "sanctuary-rd-wall-640.png", Vector2(640, 120), -5)
	_check_wall("res://godot/scenes/freedom_threshold.tscn", "World/RDArchWall", "limiar-rd-arch-wall-640.png", Vector2(640, 180), -7)
	quit()

func _collect_scenes(dir_path: String, out: Array[String]) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	for entry in dir.get_files():
		if entry.ends_with(".tscn"):
			out.append(dir_path + "/" + entry)
	for sub in dir.get_directories():
		_collect_scenes(dir_path + "/" + sub, out)

func _check_wall(scene_path: String, node_path: String, texture_suffix: String, expected_pos: Vector2, expected_z: int) -> void:
	var packed: PackedScene = load(scene_path)
	if packed == null:
		print("WALL FAIL: " + scene_path + " did not load")
		return
	var inst: Node = packed.instantiate()
	var node: Node = inst.get_node_or_null(node_path)
	if node == null:
		print("WALL FAIL: " + scene_path + " missing node " + node_path)
		return
	var sprite := node as Sprite2D
	if sprite == null:
		print("WALL FAIL: " + node_path + " is not a Sprite2D")
		return
	var tex_path: String = sprite.texture.resource_path if sprite.texture != null else ""
	var ok_tex: bool = tex_path.ends_with(texture_suffix)
	var ok_pos: bool = sprite.position == expected_pos
	var ok_z: bool = sprite.z_index == expected_z
	print("WALL CHECK %s %s texture=%s pos=%s z=%d" % [scene_path, node_path, tex_path, str(sprite.position), sprite.z_index])
	if ok_tex and ok_pos and ok_z:
		print("WALL PASS: " + node_path)
	else:
		print("WALL FAIL: " + node_path + " tex_ok=%s pos_ok=%s z_ok=%s" % [str(ok_tex), str(ok_pos), str(ok_z)])
