extends SceneTree

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _run() -> void:
	var feedback = get_root().get_node("FeedbackDirector")
	feedback.cancel_hit_stop()
	_expect(feedback.process_mode == Node.PROCESS_MODE_ALWAYS, "diretor de hit-stop congela junto com a pausa")
	_expect(feedback._restore_timer.process_mode == Node.PROCESS_MODE_ALWAYS, "timer de restauração congela junto com a pausa")
	feedback.hit_stop(0.12, 0.05)
	_expect(is_equal_approx(Engine.time_scale, 0.05), "hit-stop não aplica escala solicitada")
	feedback.hit_stop(0.04, 0.2)
	_expect(is_equal_approx(Engine.time_scale, 0.05), "impacto mais fraco substitui freeze forte")

	var stage := Node2D.new()
	stage.name = "RuntimeStage"
	get_root().add_child(stage)
	current_scene = stage
	var pause_menu = get_root().get_node("PauseMenu")
	pause_menu.pause()
	_expect(paused and is_equal_approx(Engine.time_scale, 1.0), "pausa preserva time_scale residual de impacto")
	pause_menu.resume()
	_expect(not paused, "menu não devolve processamento ao jogo")
	current_scene = null
	stage.queue_free()
	feedback.cancel_hit_stop()
	await process_frame

	if failures.is_empty():
		print("PASS feedback_director_test: hit-stop real e pausa determinística")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL feedback_director_test: %s" % failure)
	quit(1)
