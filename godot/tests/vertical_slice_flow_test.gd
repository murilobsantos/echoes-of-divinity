extends SceneTree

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

	_expect(_constant("res://godot/scripts/gardens_dead.gd", "ARCHIVE_SCENE") == "res://godot/scenes/world/broken_agora.tscn", "Jardins ignoram a Ágora")
	_expect(_constant("res://godot/scripts/memory_archive.gd", "CHAMBER_SCENE") == "res://godot/scenes/world/broken_agora.tscn", "Arquivo não retorna pela Ágora")
	_expect(_constant("res://godot/scripts/memory_archive.gd", "FREEDOM_SCENE") == scenes[3], "Arquivo não encaminha ao Limiar")
	_expect(_constant("res://godot/scripts/freedom_threshold.gd", "ARCHIVE_SCENE") == scenes[2], "Limiar não retorna ao Arquivo")
	_expect(_constant("res://godot/scripts/freedom_threshold.gd", "SANCTUARY_SCENE") == "res://godot/scenes/world/herald_approach.tscn", "Limiar ignora o Adro do Arauto")
	var modular_source := FileAccess.get_file_as_string("res://godot/scripts/world/metroidvania_room.gd")
	_expect(modular_source.contains("player.died.connect(_on_player_died)"), "salas modulares deixam o Vaso morto sem retorno")
	_expect(modular_source.contains("return_to_checkpoint()"), "salas modulares preservam inimigos e hazards após a morte")
	var approach := (load("res://godot/scenes/world/herald_approach.tscn") as PackedScene).instantiate()
	_expect(approach.has_node("World/ProgressionAltar"), "Adro não oferece checkpoint de preparação antes do Arauto")
	_expect(is_equal_approx(approach.get_node("World/ProgressionAltar/Grounding").global_position.y, 304.0), "altar do Adro flutua sobre o piso modular")
	approach.free()
	var ossuary := (load("res://godot/scenes/world/votive_ossuary.tscn") as PackedScene).instantiate()
	_expect(is_equal_approx(ossuary.get_node("World/ProgressionAltar/Grounding").global_position.y, 304.0), "altar do Ossuário flutua sobre o piso modular")
	ossuary.free()

	# Contract the complete pre-boss rest loop, not only the existence of a prop.
	var game_state := root.get_node("GameState")
	game_state.persistence_enabled = false
	var approach_runtime := (load("res://godot/scenes/world/herald_approach.tscn") as PackedScene).instantiate()
	root.add_child(approach_runtime)
	current_scene = approach_runtime
	var rest_player := approach_runtime.get_node("World/Player") as CharacterBody2D
	var rest_altar := approach_runtime.get_node("World/ProgressionAltar") as ProgressionAltar
	rest_player.global_position = Vector2(900.0, 304.0)
	rest_player.health = 2
	rest_player.energy = 1.0
	rest_altar._on_body_entered(rest_player)
	rest_altar._open()
	_expect(game_state.profile.checkpoint_scene == "res://godot/scenes/world/herald_approach.tscn", "altar do Adro não salva a cena pré-chefe")
	_expect(game_state.profile.checkpoint_position == [900.0, 304.0], "altar do Adro salva posição incorreta")
	_expect(rest_player.health == rest_player.max_health and is_equal_approx(rest_player.energy, float(rest_player.max_energy)), "altar não restaura recursos para a tentativa")
	rest_altar._close()
	current_scene = null
	approach_runtime.free()

	if failures.is_empty():
		print("PASS vertical_slice_flow_test: atos âncora integrados ao grafo expandido")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL vertical_slice_flow_test: %s" % failure)
	quit(1)
