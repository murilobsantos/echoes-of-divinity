extends SceneTree

const MEMORY_ID := "gardens_root_memory"

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _run() -> void:
	var game_state: Node = get_root().get_node("GameState")
	var original_profile: Dictionary = game_state.profile.duplicate(true)
	game_state.profile.collectibles.erase(MEMORY_ID)
	var gardens = load("res://godot/scenes/gardens_dead.tscn").instantiate()
	get_root().add_child(gardens)
	await process_frame
	_expect(is_instance_valid(gardens.memory_shard), "fragmento não existe antes da coleta")
	gardens.near_memory_shard = true
	gardens._collect_memory_shard()
	_expect(not gardens.near_memory_shard, "estado de proximidade permanece ativo após coleta")
	_expect(game_state.has_collectible(MEMORY_ID), "coleta não persiste")
	await create_timer(0.5).timeout
	_expect(not is_instance_valid(gardens.memory_shard), "fragmento não conclui o desaparecimento")
	# Uma segunda chamada no frame seguinte deve ser idempotente.
	gardens._collect_memory_shard()
	await process_frame
	# Trocar afinidade libera marcas visuais. Cada tween infinito deve pertencer
	# à própria marca para não sobreviver ao queue_free durante a troca seguinte.
	for echo_name in ["Ordem", "Memória", "Liberdade", "Ordem"]:
		gardens.player.set_echo(echo_name)
		await process_frame
	await create_timer(0.05).timeout
	game_state.profile = original_profile
	gardens.free()
	if failures.is_empty():
		print("PASS gardens_echo_collection_test: coleta persistente e idempotente")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL gardens_echo_collection_test: %s" % failure)
	quit(1)
