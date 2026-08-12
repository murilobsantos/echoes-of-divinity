extends Node

const CaptureGuard := preload("res://godot/tests/capture_runtime_guard.gd")

@export var phase_two := false
@export_enum("cleave", "charge", "rupture") var attack_mode := "rupture"
@export_range(0.0, 3.0, 0.01) var capture_elapsed := 0.96
@export_file("*.png") var output_file := "res://tmp/audit-captures/herald_rupture_v2.png"

func _ready() -> void:
	if not CaptureGuard.isolate(get_tree()):
		return
	print("CAPTURE_HERALD_START")
	var scene: Node = load("res://godot/scenes/sanctuary_final.tscn").instantiate()
	scene.started = true
	add_child(scene)
	call_deferred("_configure_and_capture", scene)

func _configure_and_capture(scene: Node) -> void:
	var player := scene.get_node("World/Player") as CharacterBody2D
	var boss := scene.get_node("World/LastHerald") as LastHerald
	player.global_position = Vector2(570.0, 298.0)
	player.controls_locked = true
	player.set_physics_process(false)
	boss.visible = true
	boss.is_defeated = false
	boss.active = false
	boss.get_node("CollisionShape2D").disabled = false
	boss.awaken()
	boss.set_physics_process(false)
	if phase_two:
		boss.phase_two = true
		boss._enter_state(LastHerald.State.PHASE_TRANSITION)
		boss.complete_phase_transition()
	boss._begin_attack(attack_mode)
	boss._process_attack(capture_elapsed)
	boss._update_sprite()
	scene.get_node("CanvasLayer/BossHUD").visible = true
	scene.get_node("CanvasLayer/GameHUD/AreaReveal").visible = false
	var camera := player.get_node("Camera2D") as Camera2D
	if camera.has_method("set_combat_focus"):
		camera.call("set_combat_focus", boss)
	camera.position_smoothing_enabled = false
	camera.reset_smoothing()
	await get_tree().create_timer(0.15).timeout
	var absolute_output := ProjectSettings.globalize_path(output_file)
	DirAccess.make_dir_recursive_absolute(absolute_output.get_base_dir())
	var result := get_viewport().get_texture().get_image().save_png(absolute_output)
	print("CAPTURE_HERALD_RESULT=", result)
	# O Santuário contém tweens atmosféricos em loop. Liberação síncrona garante
	# que o runner visual não os carregue para o encerramento e reporte falsos
	# vazamentos de ObjectDB/Resource.
	scene.free()
	await get_tree().process_frame
	get_tree().quit()
