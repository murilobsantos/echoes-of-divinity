extends SceneTree
## Travessia: spawns livres, gates alcançáveis, corredores contínuos.
## Nasceu dos bugs de 2026-12-12 (spawn sob plataforma, gate inalcançável).

var failures := 0

func _expect(cond: bool, msg: String) -> void:
	if not cond:
		failures += 1
		push_error("FAIL traversal_test: " + msg)

func _init() -> void:
	var archive: Node = load("res://godot/scenes/memory_archive.tscn").instantiate()
	root.add_child(archive)
	var platform := archive.get_node("World/PlatformLower") as Node2D
	_expect(platform.position.x - 75.0 > 0.0, "plataforma inferior cobre o spawn do Scriptorium")
	var forward := archive.get_node("World/ForwardGate") as Node2D
	_expect(forward.position.y >= 100.0 and forward.position.y <= 180.0, "ForwardGate fora do alcance da plataforma superior")
	var ret := archive.get_node("World/ReturnGate") as Node2D
	_expect(ret.position.x < -1000.0, "ReturnGate não está no fim da Ponte Processional")
	archive.free()

	var entrada: Node = load("res://godot/scenes/vertical_slice.tscn").instantiate()
	root.add_child(entrada)
	var exit_gate := entrada.get_node("World/GardensExit") as Node2D
	_expect(exit_gate.position.x > 2000.0, "GardensExit não está no fim da Galeria Funerária")
	entrada.free()

	var sanctuary: Node = load("res://godot/scenes/sanctuary_final.tscn").instantiate()
	root.add_child(sanctuary)
	var ground := sanctuary.get_node("World/Ground") as Node2D
	_expect(ground.position.x < 0.0, "corredor do silêncio não estende o Santuário a oeste")
	sanctuary.free()

	quit(1 if failures > 0 else 0)
