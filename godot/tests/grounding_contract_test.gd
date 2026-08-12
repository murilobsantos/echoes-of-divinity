extends SceneTree

const FLOOR_Y := 298.0
const PLAYER_SCENE := preload("res://godot/scenes/player.tscn")
const HOPLITE_SCENE := preload("res://godot/scenes/actors/hoplite.tscn")
const SENTINEL_SCENE := preload("res://godot/scenes/actors/marble_sentinel.tscn")
const HERALD_SCENE := preload("res://godot/scenes/actors/last_herald.tscn")

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _opaque_foot_offset(sprite: Sprite2D) -> float:
	var image := sprite.texture.get_image()
	var bounds := image.get_used_rect()
	return sprite.position.y + (bounds.end.y - image.get_height() * 0.5) * sprite.scale.y

func _opaque_foot_global(sprite: Sprite2D) -> float:
	var image := sprite.texture.get_image()
	var bounds := image.get_used_rect()
	return sprite.to_global(Vector2(0.0, bounds.end.y - image.get_height() * 0.5)).y

func _run() -> void:
	var player = PLAYER_SCENE.instantiate()
	var hoplite = HOPLITE_SCENE.instantiate()
	var sentinel = SENTINEL_SCENE.instantiate()
	var herald = HERALD_SCENE.instantiate()
	var actor_stage := Node2D.new()
	get_root().add_child(actor_stage)
	actor_stage.add_child(player)
	actor_stage.add_child(hoplite)
	actor_stage.add_child(sentinel)
	actor_stage.add_child(herald)
	await process_frame
	_expect(absf(_opaque_foot_offset(player.get_node("Sprite2D"))) <= 1.0, "pés do Vaso não coincidem com sua origem física")
	_expect(absf(_opaque_foot_offset(hoplite.get_node("Sprite2D"))) <= 1.1, "Hoplita flutua ou afunda na origem física")
	_expect(absf(_opaque_foot_offset(herald.get_node("Sprite2D"))) <= 1.1, "Arauto flutua ou afunda na origem física")
	_expect(
		is_equal_approx(sentinel.get_node("Sprite2D").position.y, -18.0),
		"Sentinela perdeu a âncora calibrada da folha regional"
	)
	actor_stage.free()

	var gardens = load("res://godot/scenes/gardens_dead.tscn").instantiate()
	get_root().add_child(gardens)
	_expect(is_equal_approx(gardens.get_node("World/GardenShrine/Grounding").global_position.y, FLOOR_Y), "altar do Jardim fora do piso")
	_expect(is_equal_approx(gardens.get_node("World/MemoryShard/Grounding").global_position.y, 168.0), "fragmento do Jardim fora da galeria superior")
	_expect(is_equal_approx(gardens.get_node("World/RootCryptPortal/Grounding").global_position.y, 230.0), "portal da Cripta flutua sobre a galeria")
	_expect(is_equal_approx(gardens.get_node("World/BrokenProcessionalRoute/LowerGallery").position.y - 9.0, 230.0), "galeria inferior perdeu sua superfície visível")
	_expect(is_equal_approx(gardens.get_node("World/BrokenProcessionalRoute/UpperGallery").position.y - 9.0, 168.0), "galeria superior perdeu sua superfície visível")
	_expect(is_equal_approx(gardens.get_node("World/GardenVista").offset.y, -5.0), "piso pintado do Jardim desancorado")
	_expect(absf(_opaque_foot_global(gardens.get_node("World/ForegroundRuinWest")) - FLOOR_Y) <= 1.0, "ruína oeste flutua sobre o Jardim")
	_expect(absf(_opaque_foot_global(gardens.get_node("World/ForegroundRuinEast")) - FLOOR_Y) <= 1.0, "ruína leste flutua sobre o Jardim")
	gardens.free()

	var archive = load("res://godot/scenes/memory_archive.tscn").instantiate()
	get_root().add_child(archive)
	_expect(is_equal_approx(archive.get_node("World/ArchiveShrine/Grounding").global_position.y, FLOOR_Y), "altar do Arquivo fora do piso")
	_expect(is_equal_approx(archive.get_node("World/EchoAltar/Grounding").global_position.y, 58.0), "altar superior fora de sua plataforma")
	_expect(is_equal_approx(archive.get_node("World/MemoryAnnexPortal/Grounding").global_position.y, 58.0), "portal do Anexo flutua sobre a cornija")
	_expect(is_equal_approx(archive.get_node("World/ArchiveVista").position.y, 58.0), "piso pintado do Arquivo desancorado")
	archive.free()

	var freedom = load("res://godot/scenes/freedom_threshold.tscn").instantiate()
	get_root().add_child(freedom)
	_expect(not freedom.has_node("World/GroundMiddle"), "Limiar ainda contém ponte invisível sobre o abismo")
	_expect(is_equal_approx(freedom.get_node("World/ThresholdShrine/Grounding").global_position.y, FLOOR_Y), "altar do Limiar fora do piso")
	_expect(is_equal_approx(freedom.get_node("World/OptionalReward/Grounding").global_position.y, 250.0), "recompensa opcional flutua sobre a ponte votiva")
	_expect(is_equal_approx(freedom.get_node("World/WindCryptPortal/Grounding").global_position.y, FLOOR_Y), "portal da Cripta do Vento flutua sobre o piso")
	var left_shape := freedom.get_node("World/GroundLeft/CollisionShape2D").shape as RectangleShape2D
	var right_shape := freedom.get_node("World/GroundRight/CollisionShape2D").shape as RectangleShape2D
	_expect(is_equal_approx(left_shape.size.x, 528.0), "colisão esquerda não acompanha a margem pintada")
	_expect(is_equal_approx(right_shape.size.x, 454.0), "colisão direita não acompanha a margem pintada")
	freedom.free()

	var sanctuary = load("res://godot/scenes/sanctuary_final.tscn").instantiate()
	get_root().add_child(sanctuary)
	_expect(is_equal_approx(sanctuary.get_node("Backdrop").position.y, 57.0), "piso pintado do Santuário desancorado")
	sanctuary.free()

	if failures.is_empty():
		print("PASS grounding_contract_test: atores, props e pisos compartilham superfícies visíveis")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL grounding_contract_test: %s" % failure)
	quit(1)
