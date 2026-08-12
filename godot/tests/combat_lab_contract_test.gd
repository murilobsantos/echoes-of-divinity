extends SceneTree

const LAB_SCENE := preload("res://godot/scenes/dev/combat_lab.tscn")

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _run() -> void:
	var lab := LAB_SCENE.instantiate()
	get_root().add_child(lab)
	await process_frame

	var world := lab.get_node("World")
	var actor_names := [
		"Hoplite", "MarbleSentinel", "LastHerald",
		"BlindOracle", "MarbleHarpy", "SteleBearer",
	]
	var previous_x := -INF
	for actor_name in actor_names:
		var actor := world.get_node_or_null(actor_name) as Node2D
		_expect(actor != null, "Câmara de QA não instancia %s" % actor_name)
		if actor == null:
			continue
		_expect(actor.is_in_group("enemies"), "%s está fora do contrato de combate" % actor_name)
		_expect(actor.position.x > previous_x, "%s rompe a sequência espacial da bancada" % actor_name)
		previous_x = actor.position.x

	var ground_shape := world.get_node("Ground/CollisionShape2D").shape as RectangleShape2D
	var ground := world.get_node("Ground") as Node2D
	var ground_right := ground.position.x + ground_shape.size.x * 0.5
	_expect(ground_right >= previous_x + 300.0, "piso da Câmara termina antes da última zona de teste")
	var player := world.get_node("Player") as CharacterBody2D
	var camera := player.get_node("Camera2D") as Camera2D
	_expect(camera.limit_right >= ground_right, "câmera não alcança Oráculo, Harpia e Portador")
	_expect(player.vessel_stage == 2 and player.divine_manifestation_enabled, "Câmara não expõe o kit avançado do Vaso")
	_expect((world.get_node("LastHerald") as LastHerald).active, "Arauto da bancada não desperta")

	lab.queue_free()
	await process_frame
	if failures.is_empty():
		print("PASS combat_lab_contract_test: seis inimigos e extensão de QA acessíveis")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL combat_lab_contract_test: %s" % failure)
	quit(1)
