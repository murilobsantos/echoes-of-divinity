extends SceneTree

## Teste do fluxo da demo Steam (5 salas da Catedral da Ordem).
## Reescrito em 2026-12-11: a versão anterior codificava o fluxo expandido
## antigo (Ágora, Adro do Arauto, Ossuário; constantes ARCHIVE_SCENE,
## CHAMBER_SCENE e FREEDOM_SCENE que não existem mais; API do altar antigo
## ProgressionAltar com _open/_close). O altar atual é a classe Altar
## (godot/scripts/systems/altar.gd) com rest() direto.

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _constant(script_path: String, constant_name: String) -> String:
	var script := load(script_path) as GDScript
	return str(script.get_script_constant_map().get(constant_name, ""))

func _run() -> void:
	var scenes := [
		"res://godot/scenes/vertical_slice.tscn",
		"res://godot/scenes/gardens_dead.tscn",
		"res://godot/scenes/memory_archive.tscn",
		"res://godot/scenes/freedom_threshold.tscn",
		"res://godot/scenes/sanctuary_final.tscn",
	]
	for scene_path in scenes:
		_expect(ResourceLoader.exists(scene_path), "cena ausente: %s" % scene_path)
		var packed := load(scene_path) as PackedScene
		_expect(packed != null and packed.can_instantiate(), "cena não instanciável: %s" % scene_path)
		var room := packed.instantiate()
		var room_player := room.get_node("World/Player") as CharacterBody2D
		_expect(is_equal_approx(room_player.position.y, 298.0), "cena âncora nasce acima do piso: %s" % scene_path)
		room.free()

	var chamber := (load(scenes[0]) as PackedScene).instantiate()
	var chamber_script := chamber.get_script() as Script
	_expect(
		chamber_script != null and chamber_script.resource_path == "res://godot/scripts/chamber_awaken.gd",
		"Câmara não usa seu controlador canônico"
	)
	chamber.free()
	_expect(
		not ResourceLoader.exists("res://godot/scripts/vertical_slice.gd"),
		"controlador monolítico obsoleto voltou ao runtime"
	)

	# Destinos de transição da demo (o fluxo Entrada → Nave → Santuário →
	# Limiar, com Scriptorium como desvio e atalho de volta à Entrada).
	_expect(_constant("res://godot/scripts/chamber_awaken.gd", "NAVE_SCENE") == scenes[1], "Entrada não leva à Nave")
	_expect(_constant("res://godot/scripts/gardens_dead.gd", "SANCTUARY_SCENE") == scenes[4], "Nave não leva ao Santuário")
	_expect(_constant("res://godot/scripts/gardens_dead.gd", "ENTRADA_SCENE") == scenes[0], "Nave não retorna à Entrada")
	_expect(_constant("res://godot/scripts/memory_archive.gd", "NAVE_SCENE") == scenes[1], "Scriptorium não retorna à Nave")
	_expect(_constant("res://godot/scripts/memory_archive.gd", "ENTRADA_SCENE") == scenes[0], "Scriptorium não tem o atalho à Entrada")
	_expect(_constant("res://godot/scripts/sanctuary_final.gd", "LIMIAR_SCENE") == scenes[3], "Santuário não leva ao Limiar")
	_expect(_constant("res://godot/scripts/freedom_threshold.gd", "SANCTUARY_SCENE") == scenes[4], "Limiar não retorna ao Santuário")

	# Ciclo de descanso com o altar atual (classe Altar): proximidade +
	# rest() salva o checkpoint na posição do altar e restaura recursos.
	var game_state := root.get_node("GameState")
	game_state.persistence_enabled = false
	var entrada := (load(scenes[0]) as PackedScene).instantiate()
	root.add_child(entrada)
	current_scene = entrada
	var rest_player := entrada.get_node("World/Player") as CharacterBody2D
	var rest_altar := entrada.get_node("World/ProgressionAltar") as Altar
	_expect(rest_altar != null, "Entrada perdeu o altar de descanso")
	if rest_altar != null:
		rest_player.global_position = Vector2(900.0, 298.0)
		rest_player.health = 2
		rest_player.energy = 1.0
		rest_altar._on_body_entered(rest_player)
		rest_altar.rest()
		_expect(game_state.profile.checkpoint_scene == scenes[0], "altar da Entrada não salva a cena")
		_expect(game_state.profile.checkpoint_position == [rest_altar.global_position.x, rest_altar.global_position.y], "altar da Entrada salva posição incorreta")
		_expect(rest_player.health == rest_player.max_health and is_equal_approx(rest_player.energy, float(rest_player.max_energy)), "altar não restaura recursos para a tentativa")
		rest_altar._on_body_exited(rest_player)
	current_scene = null
	entrada.free()

	if failures.is_empty():
		print("PASS vertical_slice_flow_test: fluxo da demo de 5 salas e ciclo de descanso")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL vertical_slice_flow_test: %s" % failure)
	quit(1)
