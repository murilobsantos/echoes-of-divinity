extends SceneTree

const Graph := preload("res://godot/scripts/world/world_graph.gd")

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _run() -> void:
	_expect(Graph.ROOMS.size() == 12, "slice não possui exatamente 12 salas públicas")
	_expect(Graph.EDGES.size() >= 13, "grafo não possui conexões suficientes para loops")
	for room_id in Graph.ROOMS:
		var scene_path: String = Graph.scene_for(room_id)
		_expect(ResourceLoader.exists(scene_path), "sala sem recurso: %s" % room_id)
		var packed = load(scene_path)
		_expect(packed is PackedScene, "recurso da sala não é PackedScene: %s" % room_id)
	_expect(_path_exists("chamber", "sanctuary"), "não existe rota pública início-chefe")
	_expect(Graph.neighbors("chamber").size() >= 3, "Câmara não recebe retornos/atalhos")
	var gated := Graph.EDGES.filter(func(edge): return not str(edge[2]).is_empty())
	_expect(gated.size() >= 5, "faltam três antecipações e dois atalhos")
	for edge in gated:
		_expect(not Graph.gate_label(str(edge[2])).is_empty(), "bloqueio sem legenda no mapa: %s" % edge[2])
	var map = get_root().get_node("WorldMap")
	for room_id in Graph.ROOMS:
		var position: Vector2 = map.map_position(room_id)
		_expect(position.x >= 38.0 and position.x <= 602.0, "sala fora do mapa horizontal: %s em %s" % [room_id, position])
		_expect(position.y >= 70.0 and position.y <= 292.0, "sala fora do mapa vertical: %s em %s" % [room_id, position])
	_expect(map._objective_room(["gardens"]) == "ossuary", "mapa não sinaliza recompensa opcional inicial")
	for custom_room_script in [
		"res://godot/scripts/chamber_awaken.gd",
		"res://godot/scripts/gardens_dead.gd",
		"res://godot/scripts/memory_archive.gd",
		"res://godot/scripts/freedom_threshold.gd",
		"res://godot/scripts/sanctuary_final.gd",
	]:
		var source := FileAccess.get_file_as_string(custom_room_script)
		_expect(source.contains("visit_room(ROOM_ID)"), "sala autoral não alimenta mapa/telemetria: %s" % custom_room_script)
		if not custom_room_script.ends_with("sanctuary_final.gd"):
			_expect(not source.contains("get_tree().change_scene_to_file"), "sala ignora roteador canônico: %s" % custom_room_script)
	var generic_routes := {
		"root_crypt": ["gardens", "ossuary", "Ordem"],
		"ossuary": ["root_crypt", "chamber", ""],
		"broken_agora": ["gardens", "archive", ""],
		"memory_annex": ["archive", "chamber", ""],
		"wind_crypt": ["freedom", "processional_bridge", ""],
		"processional_bridge": ["wind_crypt", "sanctuary", ""],
		"herald_approach": ["freedom", "sanctuary", ""],
	}
	for room_id in generic_routes:
		var room = (load(Graph.scene_for(room_id)) as PackedScene).instantiate()
		var route: Array = generic_routes[room_id]
		_expect(room.left_room_id == route[0] and room.right_room_id == route[1], "adjacência runtime diverge do grafo: %s" % room_id)
		_expect(room.right_required_echo == route[2], "bloqueio runtime diverge do grafo: %s" % room_id)
		_expect(str(room.background_path).contains("-pixel-v1.png"), "sala genérica voltou a carregar source art integral: %s" % room_id)
		room.free()
	for authored_scene in [
		"res://godot/scenes/vertical_slice.tscn",
		"res://godot/scenes/gardens_dead.tscn",
		"res://godot/scenes/memory_archive.tscn",
		"res://godot/scenes/freedom_threshold.tscn",
		"res://godot/scenes/sanctuary_final.tscn",
	]:
		var authored_source := FileAccess.get_file_as_string(authored_scene)
		_expect(authored_source.contains("-pixel-v1.png"), "sala autoral voltou a carregar source art integral: %s" % authored_scene)
	var echo_portal = load("res://godot/scenes/world/echo_portal.tscn").instantiate()
	_expect(echo_portal.get_node_or_null("PortalArchitecture") is Sprite2D, "portal voltou ao wireframe vetorial")
	_expect(not echo_portal.has_node("Lintel"), "portal mantém lintel de debug sobre a arquitetura")
	echo_portal.free()
	await _test_visible_echo_gate()
	if failures.is_empty():
		print("PASS world_graph_test: 12 salas, loops, atalhos e bloqueios")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL world_graph_test: %s" % failure)
	quit(1)

func _test_visible_echo_gate() -> void:
	var game_state = get_root().get_node("GameState")
	var original_profile: Dictionary = game_state.profile.duplicate(true)
	var original_persistence: bool = game_state.persistence_enabled
	game_state.persistence_enabled = false
	game_state.profile["echo"] = "Memória"
	var room = (load(Graph.scene_for("root_crypt")) as PackedScene).instantiate()
	get_root().add_child(room)
	await process_frame
	_expect(room.has_node("World/EastGateEchoSeal"), "gate de Ordem continua invisível/atravessável")
	var seal := room.get_node_or_null("World/EastGateEchoSeal")
	_expect(seal is StaticBody2D and seal.has_node("CollisionShape2D"), "gate visível não bloqueia fisicamente")
	room.queue_free()
	await process_frame
	game_state.profile = original_profile
	game_state.persistence_enabled = original_persistence

func _path_exists(start: String, target: String) -> bool:
	var frontier: Array[String] = [start]
	var visited: Dictionary = {start: true}
	while not frontier.is_empty():
		var current: String = frontier.pop_front()
		if current == target:
			return true
		for neighbor in Graph.neighbors(current):
			if not visited.has(neighbor):
				visited[neighbor] = true
				frontier.append(neighbor)
	return false
