extends SceneTree

const TARGET := "res://godot/tests/fixtures/empty_transition_target.tscn"

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _run() -> void:
	var game_state := root.get_node("GameState")
	game_state.persistence_enabled = false
	var director := root.get_node("SceneTransition") as SceneTransitionDirector
	_expect(director != null, "autoload de transição ausente")
	_expect(director.change_scene("res://cena/ausente.tscn") == ERR_FILE_NOT_FOUND, "cena inválida iniciou transição")
	var started: Array[String] = []
	var finished: Array[String] = []
	director.transition_started.connect(func(path: String): started.append(path))
	director.transition_finished.connect(func(path: String): finished.append(path))
	_expect(director.change_scene(TARGET) == OK, "carregamento threaded válido foi recusado")
	_expect(director.is_transitioning() and director._veil.visible, "veil não cobre o início do carregamento")
	_expect(director.change_scene(TARGET) == ERR_BUSY, "segunda viagem atravessou transição em andamento")
	var timeout_at := Time.get_ticks_msec() + 5000
	while director.is_transitioning() and Time.get_ticks_msec() < timeout_at:
		await process_frame
	_expect(not director.is_transitioning(), "transição não concluiu dentro de cinco segundos")
	_expect(current_scene != null and current_scene.scene_file_path == TARGET, "PackedScene carregado não se tornou a cena corrente")
	_expect(started == [TARGET] and finished == [TARGET], "ciclo de transição não publicou início e fim uma única vez")
	_expect(not director._veil.visible and is_zero_approx(director._veil.modulate.a), "veil permaneceu sobre a nova sala")
	# A cena real possui tweens, áudio e Resources. Liberá-la antes de encerrar o
	# runner evita confundir teardown abrupto do teste com vazamento do jogo.
	if current_scene != null:
		var loaded_scene := current_scene
		current_scene = null
		root.remove_child(loaded_scene)
		loaded_scene.free()
		await process_frame
		await process_frame
	if failures.is_empty():
		print("PASS scene_transition_test: thread, cobertura e troca atômica")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL scene_transition_test: %s" % failure)
	quit(1)
