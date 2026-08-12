extends Node

const CaptureGuard := preload("res://godot/tests/capture_runtime_guard.gd")

@export_file("*.png") var output_file := "res://tmp/audit-captures/player_air_suite_v1.png"

func _ready() -> void:
	if not CaptureGuard.isolate(get_tree()):
		return
	var scene: Node = load("res://godot/scenes/dev/combat_lab.tscn").instantiate()
	add_child(scene)
	for enemy_name in ["Hoplite", "MarbleSentinel", "LastHerald"]:
		var enemy: Node = scene.get_node("World/%s" % enemy_name)
		enemy.set_physics_process(false)
		enemy.visible = false
	var original := scene.get_node("World/Player") as CharacterBody2D
	original.set_physics_process(false)
	original.global_position = Vector2(350.0, 270.0)
	original._set_state(original.PlayerState.JUMP_START)
	original.action_elapsed = original.JUMP_START_TIME * 0.25
	original.update_sprite(1.0)
	var camera := original.get_node("Camera2D") as Camera2D
	camera.position_smoothing_enabled = false
	camera.position = Vector2(160.0, -44.0)
	camera.reset_smoothing()

	var rise := _spawn_pose(scene, Vector2(450.0, 220.0), original.PlayerState.RISE)
	rise.action_elapsed = 0.18
	rise.update_sprite(1.0)
	var fall := _spawn_pose(scene, Vector2(550.0, 220.0), original.PlayerState.FALL)
	fall.action_elapsed = 0.18
	fall.update_sprite(1.0)
	var strike := _spawn_pose(scene, Vector2(650.0, 220.0), original.PlayerState.IDLE)
	strike.start_air_attack()
	strike.attack_timeline.advance(0.13)
	strike.action_elapsed = strike.attack_timeline.elapsed
	strike.update_sprite(1.0)
	var land := _spawn_pose(scene, Vector2(750.0, 270.0), original.PlayerState.LAND)
	land.action_elapsed = land.LANDING_TIME * 0.2
	land.update_sprite(1.0)
	camera.make_current()
	camera.reset_smoothing()

	await get_tree().process_frame
	await get_tree().process_frame
	var absolute_output := ProjectSettings.globalize_path(output_file)
	DirAccess.make_dir_recursive_absolute(absolute_output.get_base_dir())
	get_viewport().get_texture().get_image().save_png(absolute_output)
	scene.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().quit()

func _spawn_pose(scene: Node, position: Vector2, next_state: int) -> CharacterBody2D:
	var actor := load("res://godot/scenes/player.tscn").instantiate() as CharacterBody2D
	actor.position = position
	actor.get_node("Camera2D").enabled = false
	scene.get_node("World").add_child(actor)
	actor.set_physics_process(false)
	actor._set_state(next_state)
	return actor
