extends Node

const CaptureGuard := preload("res://godot/tests/capture_runtime_guard.gd")

@export_file("*.png") var output_file := "res://tmp/audit-captures/vessel_new_content_runtime.png"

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
	original.global_position = Vector2(420.0, 298.0)
	original._set_state(original.PlayerState.IDLE)
	original.action_elapsed = 5.25
	original.update_sprite(1.0)
	var camera := original.get_node("Camera2D") as Camera2D
	camera.position_smoothing_enabled = false
	camera.position = Vector2(175.0, -35.0)
	camera.reset_smoothing()

	var rite := load("res://godot/scenes/player.tscn").instantiate() as CharacterBody2D
	rite.position = Vector2(640.0, 298.0)
	rite.get_node("Camera2D").enabled = false
	scene.get_node("World").add_child(rite)
	rite.set_physics_process(false)
	rite.set_vessel_stage(2, true)
	rite._stage_rite_elapsed = 0.68
	rite.update_sprite(1.0)

	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(output_file)
	scene.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().quit()
