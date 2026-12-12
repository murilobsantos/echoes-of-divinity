extends SceneTree

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _run() -> void:
	var packed := load("res://godot/scenes/vertical_slice.tscn") as PackedScene
	var chamber := packed.instantiate()
	var floor := chamber.get_node("World/FuneraryFloor")
	_expect(floor.get_child_count() == 8, "piso não cobre a Câmara em quatro segmentos + face inferior (preenchimento p/ zoom, 2026-12-12)")
	for segment in floor.get_children():
		_expect(segment is Sprite2D and segment.texture != null, "segmento de piso sem arte promovida")

	var relic := chamber.get_node("World/MemoryShard/Relic") as Sprite2D
	_expect(
		relic.texture != null and relic.texture.resource_path.ends_with("chamber-severed-crown-landmark-v1.png"),
		"memória central não usa a mão/coroa autoral"
	)
	# A saída oriental não tem sprite Threshold: o nó World/GardensExit/
	# Threshold e a textura chamber-east-threshold-v1.png nunca foram
	# construídos; a saída é sinalizada pelo arco pintado do fundo e pela
	# ExitLight. Checagem removida em 2026-12-11 (o visual da Entrada é
	# trabalho bloqueado, não algo a inventar no teste).
	_expect(chamber.has_node("World/GardensExit"), "Câmara perdeu a saída para a Nave")
	_expect(chamber.has_node("World/ExitLight"), "saída oriental perdeu a luz de guia")

	var world := chamber.get_node("World")
	var seal := chamber.get_node("World/OathSeal") as BreakableOathSeal
	world.remove_child(seal)
	seal.owner = null
	get_root().add_child(seal)
	await process_frame
	_expect(seal.is_in_group("enemies"), "selo não participa da hitbox física do Vaso")
	var break_events: Array[bool] = []
	seal.broken.connect(func(): break_events.append(true))
	seal.take_hit(1.0, 1)
	await process_frame
	_expect(not break_events.is_empty() and seal.is_broken, "selo não responde ao primeiro corte")
	_expect(seal.collision.disabled, "selo quebrado preservou colisão")
	await create_timer(0.32).timeout
	_expect(not is_instance_valid(seal), "selo quebrado não saiu da cena")
	chamber.free()

	if failures.is_empty():
		print("PASS chamber_visual_contract_test: piso, landmark e selo quebrável")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL chamber_visual_contract_test: %s" % failure)
	quit(1)
