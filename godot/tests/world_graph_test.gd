extends SceneTree

## Teste do grafo da demo Steam (5 salas da Catedral da Ordem).
## Reescrito em 2026-12-11: a versão anterior codificava a vertical slice
## antiga (12 salas, rotas chamber/gardens/ossuary etc.) e falhava por desenho
## após o rewrite — carregava cena com caminho vazio e travava.
## Fonte de verdade: godot/scripts/world/world_graph.gd (ROOMS/EDGES).

const Graph := preload("res://godot/scripts/world/world_graph.gd")

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _run() -> void:
	# Estrutura do grafo (demo: 5 salas, 5 arestas).
	_expect(Graph.ROOMS.size() == 5, "demo não possui exatamente 5 salas")
	_expect(Graph.EDGES.size() == 5, "grafo não possui exatamente 5 conexões")
	for room_id in ["entrada", "nave", "scriptorium", "santuario", "limiar"]:
		_expect(Graph.ROOMS.has(room_id), "grafo perdeu a sala: %s" % room_id)
		var scene_path: String = Graph.scene_for(room_id)
		_expect(not scene_path.is_empty(), "sala sem cena: %s" % room_id)
		_expect(ResourceLoader.exists(scene_path), "sala sem recurso: %s" % room_id)
		var packed = load(scene_path)
		_expect(packed is PackedScene, "recurso da sala não é PackedScene: %s" % room_id)

	# Rotas públicas: início → chefe e início → fim da demo.
	_expect(_path_exists("entrada", "santuario"), "não existe rota pública início-chefe")
	_expect(_path_exists("entrada", "limiar"), "não existe rota pública início-fim da demo")
	_expect(_path_exists("limiar", "entrada"), "não existe retorno do Limiar ao início")

	# Vizinhança: a Nave é o hub (3 vizinhos); a Entrada tem 2 (Nave + atalho).
	_expect(Graph.neighbors("nave").size() == 3, "Nave não é o hub: %d vizinhos" % Graph.neighbors("nave").size())
	_expect(Graph.neighbors("entrada").size() == 2, "Entrada perdeu o atalho do Scriptorium")
	_expect(Graph.neighbors("limiar").size() == 1, "Limiar ganhou saída além do Santuário")

	# Bloqueios: exatamente 2 arestas com gate, cada uma com legenda no mapa.
	var gated := Graph.EDGES.filter(func(edge): return not str(edge[2]).is_empty())
	_expect(gated.size() == 2, "grafo deveria ter 2 bloqueios, tem %d" % gated.size())
	for edge in gated:
		_expect(not Graph.gate_label(str(edge[2])).is_empty(), "bloqueio sem legenda no mapa: %s" % edge[2])
	_expect(Graph.edge_between("santuario", "limiar")[2] == "boss_ultimo_arauto", "Santuário→Limiar sem o bloqueio do Arauto")
	_expect(Graph.edge_between("scriptorium", "entrada")[2] == "shortcut_scriptorium", "Scriptorium→Entrada sem o bloqueio do atalho")

	# Mapa: cada sala tem posição distinta e finita.
	var map = get_root().get_node("WorldMap")
	var seen_positions: Array[Vector2] = []
	for room_id in Graph.ROOMS:
		var position: Vector2 = map.map_position(room_id)
		_expect(position.is_finite(), "sala com posição inválida no mapa: %s" % room_id)
		_expect(not seen_positions.has(position), "duas salas na mesma posição do mapa: %s" % room_id)
		seen_positions.append(position)

	# Salas autorais alimentam mapa/telemetria e usam o roteador canônico.
	for custom_room_script in [
		"res://godot/scripts/chamber_awaken.gd",
		"res://godot/scripts/gardens_dead.gd",
		"res://godot/scripts/memory_archive.gd",
		"res://godot/scripts/freedom_threshold.gd",
		"res://godot/scripts/sanctuary_final.gd",
	]:
		var source := FileAccess.get_file_as_string(custom_room_script)
		_expect(source.contains("visit_room(ROOM_ID)"), "sala autoral não alimenta mapa/telemetria: %s" % custom_room_script)
		_expect(not source.contains("get_tree().change_scene_to_file"), "sala ignora roteador canônico: %s" % custom_room_script)

	# Consistência runtime ↔ grafo: cada transição escrita nos scripts das
	# salas existe como aresta no grafo, com o mesmo gate.
	_check_runtime_edges()

	# Portal de Eco: arquitetura é sprite, sem lintel de debug.
	# (2026-12-11: a arquitetura estática virou o redemoinho animado do
	# GameLab — o véu é o portal, não mais o retângulo do threshold.)
	var echo_portal = load("res://godot/scenes/world/echo_portal.tscn").instantiate()
	_expect(echo_portal.get_node_or_null("Swirl") is Sprite2D, "portal voltou ao wireframe vetorial")
	_expect(echo_portal.get_node_or_null("FrameAnimator") != null, "portal perdeu o animador do redemoinho")
	_expect(not echo_portal.has_node("Lintel"), "portal mantém lintel de debug sobre a arquitetura")
	echo_portal.free()

	if failures.is_empty():
		print("PASS world_graph_test: 5 salas, hub na Nave, 2 bloqueios, rotas e mapa")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL world_graph_test: %s" % failure)
	quit(1)

## Cada transição que os scripts das salas executam precisa existir no grafo.
## Verificado por leitura do código-fonte (os handlers de gate), não por
## simulação: a transição em si é exercida pelos testes de fluxo.
func _check_runtime_edges() -> void:
	var runtime_edges := {
		"chamber_awaken.gd": ["entrada", "nave", ""],
		"gardens_dead.gd": ["nave", "santuario", ""],
		"memory_archive.gd": ["scriptorium", "entrada", "shortcut_scriptorium"],
		"sanctuary_final.gd": ["santuario", "limiar", "boss_ultimo_arauto"],
		# O retorno Limiar → Santuário usa a mesma aresta do grafo (que
		# carrega o gate do Arauto, aplicado só no sentido Santuário →
		# Limiar); o retorno em si não exige o chefe, por construção.
		"freedom_threshold.gd": ["limiar", "santuario", "boss_ultimo_arauto"],
	}
	for script_name in runtime_edges:
		var expected: Array = runtime_edges[script_name]
		var edge := Graph.edge_between(str(expected[0]), str(expected[1]))
		_expect(not edge.is_empty(), "transição runtime sem aresta no grafo: %s → %s (%s)" % [expected[0], expected[1], script_name])
		_expect(str(edge[2]) == str(expected[2]), "gate runtime diverge do grafo: %s → %s esperava '%s', grafo tem '%s'" % [expected[0], expected[1], expected[2], edge[2]])
	# O portal do Scriptorium (nave → scriptorium) é uma instância de
	# EchoPortal com target_room_id, não um handler de gate no script.
	var nave_source := FileAccess.get_file_as_string("res://godot/scenes/gardens_dead.tscn")
	_expect(nave_source.contains('target_room_id = "scriptorium"'), "Nave perdeu o portal para o Scriptorium")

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
