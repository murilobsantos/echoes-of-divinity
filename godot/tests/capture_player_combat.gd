extends Node

const CaptureGuard := preload("res://godot/tests/capture_runtime_guard.gd")

@export_file("*.png") var output_file := "res://tmp/audit-captures/player_heavy_attack_v1.png"

func _ready() -> void:
	if not CaptureGuard.isolate(get_tree()):
		return
	var scene: Node = load("res://godot/scenes/dev/combat_lab.tscn").instantiate()
	add_child(scene)
	var player := scene.get_node("World/Player") as CharacterBody2D
	player.global_position = Vector2(530.0, 298.0)
	player.facing = 1.0
	player.controls_locked = false
	player.set_physics_process(false)
	var camera := player.get_node("Camera2D") as Camera2D
	camera.position_smoothing_enabled = false
	camera.position = Vector2(180.0, -34.0)
	camera.reset_smoothing()
	for enemy_name in ["Hoplite", "MarbleSentinel"]:
		var enemy: Node = scene.get_node("World/%s" % enemy_name)
		enemy.set_physics_process(false)
		enemy.visible = false
	var boss := scene.get_node("World/LastHerald") as LastHerald
	boss.active = false
	boss.global_position = Vector2(760.0, 298.0)
	await get_tree().process_frame
	player.start_attack(true)
	player.attack_timeline.elapsed = player.attack_timeline.startup + player.attack_timeline.active * 0.75
	player.action_elapsed = player.attack_timeline.elapsed
	player.update_sprite(1.0)
	await get_tree().process_frame
	print(
		"CAPTURE_PLAYER_ATTACK state=%s elapsed=%.3f frame=%d velocity=%.1f"
		% [player.action, player.action_elapsed, player._attack_frame_index(), player.velocity.x]
	)
	var absolute_output := ProjectSettings.globalize_path(output_file)
	DirAccess.make_dir_recursive_absolute(absolute_output.get_base_dir())
	get_viewport().get_texture().get_image().save_png(absolute_output)
	scene.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().quit()
