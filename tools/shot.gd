extends SceneTree

func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var scene_path: String = args[0] if args.size() > 0 else "res://godot/scenes/memory_archive.tscn"
	var out_path: String = args[1] if args.size() > 1 else "/tmp/shot.png"
	var player_x: float = float(args[2]) if args.size() > 2 else -1.0
	var packed: PackedScene = load(scene_path) as PackedScene
	if packed == null:
		push_error("falhou load " + scene_path)
		quit(1)
		return
	var inst: Node = packed.instantiate()
	get_root().add_child(inst)
	await process_frame
	if player_x >= 0.0:
		var player: Node2D = inst.find_child("Player", true, false) as Node2D
		if player != null:
			player.global_position.x = player_x
	for i: int in 15:
		await process_frame
	await RenderingServer.frame_post_draw
	var img: Image = get_root().get_texture().get_image()
	if img != null and not img.is_empty():
		img.save_png(out_path)
		print("SHOT OK ", img.get_size(), " -> ", out_path)
	else:
		print("SHOT FALHOU: imagem vazia")
	quit(0)
