extends SceneTree

const WorldGraphScript := preload("res://godot/scripts/world/world_graph.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	print("PERFORMANCE_AUDIT_BEGIN")
	for room_id in WorldGraphScript.ROOMS:
		var scene_path: String = WorldGraphScript.scene_for(room_id)
		var started_at := Time.get_ticks_usec()
		var scene := (load(scene_path) as PackedScene).instantiate()
		get_root().add_child(scene)
		var instantiate_ms := float(Time.get_ticks_usec() - started_at) / 1000.0
		# Trinta frames aquecem uploads/imports; a janela seguinte mede regime
		# estável e não confunde o primeiro carregamento da aplicação com FPS.
		for _frame in range(30):
			await process_frame
		var sample_started := Time.get_ticks_usec()
		for _frame in range(120):
			await process_frame
		var sample_seconds := float(Time.get_ticks_usec() - sample_started) / 1000000.0
		var measured_fps := 120.0 / maxf(sample_seconds, 0.001)
		var nodes := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
		var objects := int(Performance.get_monitor(Performance.OBJECT_COUNT))
		var draw_calls := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		var primitives := int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		var static_mb := Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
		print(
			"PERF scene=%s instantiate_ms=%.2f measured_fps=%.1f nodes=%d objects=%d draw_calls=%d primitives=%d static_mb=%.2f"
			% [scene_path.get_file(), instantiate_ms, measured_fps, nodes, objects, draw_calls, primitives, static_mb]
		)
		scene.queue_free()
		await process_frame
		await process_frame
	print("PERFORMANCE_AUDIT_END")
	quit()
