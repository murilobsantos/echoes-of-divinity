extends SceneTree

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _run() -> void:
	var packed := load("res://godot/scenes/world/echo_child_reencounter.tscn") as PackedScene
	var child = packed.instantiate()
	get_root().add_child(child)
	await process_frame
	var lines: Dictionary = {}
	for decision in ["absorver", "destruir", "ignorar"]:
		child.decision = decision
		lines[decision] = child._line_for_decision()
		child._apply_persistent_consequence()
		_expect(not str(lines[decision]).is_empty(), "decisão %s não possui reencontro" % decision)
	_expect(lines.values().duplicate().reduce(func(acc, line): return acc and lines.values().count(line) == 1, true), "decisões repetem a mesma consequência")
	var sanctuary_source := FileAccess.get_file_as_string("res://godot/scripts/sanctuary_final.gd")
	for token in ["DUAS VOZES HERDAM O POSTO", "O SILÊNCIO TEM ESTILHAÇOS", "A PORTA QUE NÃO FOI FORÇADA", "echo_child_reencounter"]:
		_expect(sanctuary_source.contains(token), "epílogo não reconhece causalidade: %s" % token)
	child.queue_free()
	await process_frame
	if failures.is_empty():
		print("PASS narrative_causality_test: escolha, reencontro e epílogo persistente")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL narrative_causality_test: %s" % failure)
	quit(1)
