extends SceneTree

const SAFE_HORIZONTAL_CLEARANCE := 120.0
const SAFE_VERTICAL_RISE := 80.0
const PLAYER_HALF_WIDTH := 17.0
const PLAYER_BASELINE_Y := 304.0
const VIEWPORT_WIDTH := 640.0
const CAMERA_LOOK_AHEAD := 72.0
const TELEGRAPH_FRAME_MARGIN := 24.0
const MIN_CONJUNCTION_ACTIVATION_GAP := 120.0

# Salas expandidas (world/*) não estão no grafo da demo (WorldGraph só tem
# as 5 salas da Catedral), mas as cenas existem e as métricas delas ainda
# valem. Carregar por caminho direto: graph.scene_for() devolve "" para
# elas, load("") devolve null e o teste aborta antes do quit() — travando.
const EXPANDED_SCENES := {
	"root_crypt": "res://godot/scenes/world/root_crypt.tscn",
	"broken_agora": "res://godot/scenes/world/broken_agora.tscn",
	"memory_annex": "res://godot/scenes/world/memory_annex.tscn",
	"wind_crypt": "res://godot/scenes/world/wind_crypt.tscn",
	"processional_bridge": "res://godot/scenes/world/processional_bridge.tscn",
}

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _west_entry_activation_x(enemy_position: Vector2, engagement_range: float) -> float:
	var vertical_separation := absf(enemy_position.y - PLAYER_BASELINE_Y)
	if vertical_separation >= engagement_range:
		return INF
	var horizontal_reach := sqrt(engagement_range * engagement_range - vertical_separation * vertical_separation)
	return enemy_position.x - horizontal_reach

func _expect_telegraph_framed(room_id: String, enemy_name: String, enemy_position: Vector2, engagement_range: float) -> float:
	var activation_x := _west_entry_activation_x(enemy_position, engagement_range)
	_expect(not is_inf(activation_x), "%s/%s nunca alcança o Vaso na linha principal" % [room_id, enemy_name])
	var forward_edge_at_activation := activation_x + VIEWPORT_WIDTH * 0.5 + CAMERA_LOOK_AHEAD
	_expect(
		enemy_position.x <= forward_edge_at_activation - TELEGRAPH_FRAME_MARGIN,
		"%s/%s inicia telegraph fora da margem segura da câmera" % [room_id, enemy_name]
	)
	return activation_x

func _run() -> void:
	var threshold = load("res://godot/scenes/freedom_threshold.tscn").instantiate()
	get_root().add_child(threshold)
	await process_frame

	var left = threshold.get_node("World/GroundLeft")
	var bridge = threshold.get_node("World/OptionalLedge")
	var left_shape := left.get_node("CollisionShape2D").shape as RectangleShape2D
	var bridge_shape := bridge.get_node("CollisionShape2D").shape as RectangleShape2D
	var left_edge: float = left.position.x + left_shape.size.x * 0.5
	var bridge_edge: float = bridge.position.x - bridge_shape.size.x * 0.5
	var physical_clearance: float = bridge_edge - left_edge - PLAYER_HALF_WIDTH
	var vertical_rise: float = 298.0 - (float(bridge.position.y) - bridge_shape.size.y * 0.5)

	_expect(physical_clearance <= SAFE_HORIZONTAL_CLEARANCE, "primeiro vão do Limiar excede o envelope seguro do Vaso")
	_expect(vertical_rise <= SAFE_VERTICAL_RISE, "ponte votiva exige subida acima do envelope seguro")
	_expect(threshold.has_node("World/OptionalLedge/BuriedStairMass"), "ponte votiva perdeu sustentação arquitetônica")
	_expect(threshold.has_node("World/OptionalLedge/WestSuspension"), "ponte votiva perdeu suspensão oeste")
	_expect(threshold.has_node("World/OptionalLedge/EastSuspension"), "ponte votiva perdeu suspensão leste")
	var order_passage: OrderSealBridge = threshold.get_node("World/LowerOrderPassage")
	var order_shape := order_passage.get_node("MaterializedBody/CollisionShape2D").shape as RectangleShape2D
	_expect(is_equal_approx(order_passage.position.x - order_shape.size.x * 0.5, left_edge), "Selo de Ordem não conecta a margem oeste")
	var right_body = threshold.get_node("World/GroundRight")
	var right_body_shape := right_body.get_node("CollisionShape2D").shape as RectangleShape2D
	var right_edge: float = right_body.position.x - right_body_shape.size.x * 0.5
	_expect(is_equal_approx(order_passage.position.x + order_shape.size.x * 0.5, right_edge), "Selo de Ordem não conecta a margem leste")
	order_passage.set_materialized(false)
	await process_frame
	_expect(order_passage.get_node("MaterializedBody/CollisionShape2D").disabled, "Selo quebrado mantém colisão invisível")
	_expect(order_passage.get_node("BrokenState").visible, "Selo quebrado não antecipa a rota")
	_expect(not order_passage.get_node("MaterializedBody/Architecture").visible, "Selo quebrado exibe ponte completa")
	order_passage.set_materialized(true)
	await process_frame
	_expect(not order_passage.get_node("MaterializedBody/CollisionShape2D").disabled, "Ordem não materializa colisão")
	_expect(order_passage.get_node("MaterializedBody/Architecture").visible, "Ordem não materializa arquitetura")
	_expect(not order_passage.get_node("BrokenState").visible, "Ordem mantém fragmentos quebrados sobre a ponte")
	_expect(order_passage.get_node("BrokenState/DormantKeystone") is Sprite2D, "Selo quebrado voltou a ser geometria provisória")
	_expect(order_passage.get_node("MaterializedBody/OrderLines/AwakenedKeystone") is Sprite2D, "núcleo materializado voltou a ser losango provisório")

	var trials: Node = threshold.get_node("World/PrometheanTrials")
	_expect(trials.get_child_count() == 3, "sequência prometeica não possui três exposições")
	_expect(trials.has_node("Introduction"), "sequência sem introdução")
	_expect(trials.has_node("Conjunction"), "sequência sem conjunção")
	_expect(trials.has_node("Tension"), "sequência sem ponto de tensão")
	for pendulum in trials.get_children():
		var chain := pendulum.get_node("Chain") as Line2D
		var weight := pendulum.get_node("Weight") as Area2D
		_expect(pendulum.has_node("UpperTether"), "%s não está preso à arquitetura superior" % pendulum.name)
		_expect(chain.points.size() == 2, "%s não desenha sua trajetória física" % pendulum.name)
		_expect(chain.points[1].distance_to(weight.position) <= 0.1, "%s possui hitbox separada da corrente visível" % pendulum.name)
		_expect(chain.texture != null and chain.texture.resource_path.ends_with("promethean-chain-link-v1.png"), "%s voltou a usar corrente vetorial lisa" % pendulum.name)
		var censer := weight.get_node("Censer") as Sprite2D
		var censer_animator := weight.get_node("FrameAnimator") as PropFrameAnimator
		_expect(censer_animator != null and censer_animator.frames.size() == 5, "%s perdeu o loop autoral do incensário" % pendulum.name)
		_expect(censer.texture != null and censer.texture.resource_path.contains("animated/promethean-censer/idle/"), "%s voltou ao peso poligonal provisório" % pendulum.name)

	threshold.free()

	var archive = load("res://godot/scenes/memory_archive.tscn").instantiate()
	get_root().add_child(archive)
	await process_frame
	var previous_surface := 298.0
	var previous_right := 640.0
	for platform_name in ["PlatformLower", "PlatformMiddle", "PlatformUpper"]:
		var platform: StaticBody2D = archive.get_node("World/%s" % platform_name)
		var shape := platform.get_node("CollisionShape2D").shape as RectangleShape2D
		var surface: float = platform.position.y - shape.size.y * 0.5
		var rise: float = previous_surface - surface
		_expect(rise <= SAFE_VERTICAL_RISE, "%s excede a subida segura do Vaso" % platform_name)
		if platform_name != "PlatformLower":
			var archive_left_edge: float = platform.position.x - shape.size.x * 0.5
			var clearance: float = archive_left_edge - previous_right - PLAYER_HALF_WIDTH
			_expect(clearance <= SAFE_HORIZONTAL_CLEARANCE, "%s excede o vão horizontal seguro" % platform_name)
		previous_surface = surface
		previous_right = platform.position.x + shape.size.x * 0.5
	var archive_player := archive.get_node("World/Player") as CharacterBody2D
	var archive_camera := archive_player.get_node("Camera2D") as CameraDirector
	var archive_vista := archive.get_node("World/ArchiveVista") as Sprite2D
	_expect(archive_vista.texture.get_width() * archive_vista.scale.x >= 640.0, "fundo do Arquivo não cobre a largura lógica da sala")
	_expect(is_equal_approx(archive_camera.limit_top, -80.0), "câmera do Arquivo revela espaço vazio excessivo")
	archive_player.global_position.x = 80.0
	archive_camera.set_look_direction(1.0)
	archive_camera._process(1.0)
	_expect(is_zero_approx(archive_camera.offset.x), "look-ahead do Arquivo revela faixa preta além do fundo de 640 px")
	_expect(is_equal_approx(archive.get_node("World/EchoAltar/Grounding").global_position.y, previous_surface), "altar do Arquivo não repousa na rota métrica")
	# O portal do Anexo (MemoryAnnexPortal) não existe na cena: o Anexo é
	# sala expandida fora do grafo da demo, sem portal no Scriptorium. A
	# checagem antiga ("portal do Anexo voltou ao losango provisório")
	# referenciava um nó que nunca foi construído; removida em 2026-12-11.
	archive.free()

	# Câmara: uma procissão horizontal deliberada. O piso contínuo é a métrica;
	# não introduzir degraus decorativos que criem colisão sem função.
	var chamber = load("res://godot/scenes/vertical_slice.tscn").instantiate()
	var chamber_ground: StaticBody2D = chamber.get_node("World/Ground")
	var chamber_shape := chamber_ground.get_node("CollisionShape2D").shape as RectangleShape2D
	var chamber_surface: float = chamber_ground.position.y - chamber_shape.size.y * 0.5
	_expect(is_equal_approx(chamber_surface, 298.0), "Câmara perdeu a linha de chão canônica")
	_expect(chamber_shape.size.x >= 1280.0, "piso processional da Câmara não cobre o viewport")
	_expect(not chamber.has_node("World/Platforms"), "Câmara ganhou plataformas sem função de progressão")
	for anchor_path in ["World/Player", "World/OathSeal", "World/ProgressionAltar", "World/GardensExit"]:
		_expect(chamber.has_node(anchor_path), "Câmara perdeu marco de fluxo: %s" % anchor_path)
	chamber.free()

	# Jardins: a galeria quebrada ensina duas subidas dentro do envelope seguro.
	# Sua arquitetura é opcional; o corredor principal permanece livre e legível.
	var gardens = load("res://godot/scenes/gardens_dead.tscn").instantiate()
	var gardens_ground := gardens.get_node("World/Ground") as StaticBody2D
	var gardens_shape := gardens_ground.get_node("CollisionShape2D").shape as RectangleShape2D
	var gardens_surface: float = gardens_ground.position.y - gardens_shape.size.y * 0.5
	var lower := gardens.get_node("World/BrokenProcessionalRoute/LowerGallery") as StaticBody2D
	var upper := gardens.get_node("World/BrokenProcessionalRoute/UpperGallery") as StaticBody2D
	var lower_shape := lower.get_node("CollisionShape2D").shape as RectangleShape2D
	var upper_shape := upper.get_node("CollisionShape2D").shape as RectangleShape2D
	var lower_surface: float = lower.position.y - lower_shape.size.y * 0.5
	var upper_surface: float = upper.position.y - upper_shape.size.y * 0.5
	var memory_relic := gardens.get_node("World/MemoryShard/Relic") as Sprite2D
	_expect(memory_relic.texture != null and memory_relic.texture.resource_path.ends_with("memory-root-reliquary-v1.png"), "memória dos Jardins voltou ao cristal poligonal provisório")
	_expect(gardens_surface - lower_surface <= SAFE_VERTICAL_RISE, "galeria baixa dos Jardins excede a subida segura")
	_expect(lower_surface - upper_surface <= SAFE_VERTICAL_RISE, "galeria alta dos Jardins excede a subida segura")
	var gallery_clearance: float = upper.position.x - upper_shape.size.x * 0.5 - (lower.position.x + lower_shape.size.x * 0.5) - PLAYER_HALF_WIDTH
	_expect(gallery_clearance <= SAFE_HORIZONTAL_CLEARANCE, "vão entre galerias dos Jardins excede o envelope seguro")
	_expect(gardens.has_node("World/BrokenProcessionalRoute/LowerGallery/ColumnStump"), "galeria baixa perdeu sustentação visual")
	_expect(gardens.has_node("World/BrokenProcessionalRoute/UpperGallery/IonicSupport"), "galeria alta perdeu sustentação visual")
	_expect(gardens.get_node("World/MemoryShard").position.y < upper_surface, "fragmento de Memória deixou de recompensar a rota alta")
	gardens.free()

	# Rotas expandidas: todo desnível tem acesso dentro do envelope de pulo e
	# sustentação que alcança a linha de chão. A apresentação do piso é explícita:
	# fundos com primeiro plano pintado recebem só contato; vistas abertas recebem
	# alvenaria autoral exatamente sobre a colisão, nunca uma régua invisível.
	var expanded_layouts := {
		"root_crypt": ["RootShelfWest", "RootShelfEast"],
		"broken_agora": ["AgoraDais", "OracleTribune"],
		"memory_annex": ["LowerCatalogue", "UpperCatalogue"],
		"wind_crypt": ["WindPerchWest", "WindPerchEast"],
		"processional_bridge": ["ProcessionDais", "VowPlatform"],
	}
	var masonry_rooms := {
		"broken_agora": true,
		"memory_annex": true,
		"wind_crypt": true,
		"processional_bridge": true,
	}
	var graph := preload("res://godot/scripts/world/world_graph.gd")
	for room_id in expanded_layouts:
		var expanded = (load(EXPANDED_SCENES[room_id]) as PackedScene).instantiate()
		get_root().add_child(expanded)
		await process_frame
		var expanded_ground := expanded.get_node("World/Ground") as StaticBody2D
		var expanded_player := expanded.get_node("World/Player")
		var expanded_camera := expanded_player.get_node("Camera2D") as CameraDirector
		_expect(is_zero_approx(expanded_camera.position.x), "%s conserva viés horizontal oculto na posição base da câmera" % room_id)
		expanded_player.global_position.x = 112.0
		expanded_player.facing = -1.0
		expanded_player.camera_director.set_look_direction(expanded_player.facing)
		expanded_camera._process(1.0)
		_expect(expanded_camera._look_direction < 0.0, "%s mantém look-ahead para a direita quando o Vaso retorna" % room_id)
		_expect(is_zero_approx(expanded_camera.offset.x), "%s revela vazio à esquerda no spawn de retorno" % room_id)
		expanded_player.global_position.x = 640.0
		expanded_camera._process(1.0)
		_expect(expanded_camera.offset.x <= -70.0, "%s não enquadra a rota à esquerda após sair da borda" % room_id)
		expanded_camera.set_look_direction(1.0)
		expanded_camera._process(1.0)
		_expect(expanded_camera.offset.x >= 70.0, "%s não enquadra ameaça à direita ao avançar" % room_id)
		if room_id == "root_crypt":
			expanded_player.attack_connected.emit(2)
			_expect(expanded_camera._impact_remaining > 0.0, "salas expandidas perderam impacto de câmera no contato")
		var expanded_ground_shape := expanded_ground.get_node("CollisionShape2D").shape as RectangleShape2D
		var expanded_surface: float = expanded_ground.position.y - expanded_ground_shape.size.y * 0.5
		_expect(is_equal_approx(expanded_surface, 304.0), "%s perdeu a linha de chão pintada" % room_id)
		if masonry_rooms.has(room_id):
			_expect(expanded.ground_presentation == "masonry", "%s não declara piso arquitetônico" % room_id)
			_expect(expanded_ground.has_node("MasonryFloor"), "%s voltou a apoiar atores sobre o vazio" % room_id)
			_expect(not expanded_ground.has_node("ContactShadow"), "%s mistura piso arquitetônico e sombra pintada" % room_id)
			var masonry := expanded_ground.get_node("MasonryFloor")
			_expect(masonry.has_node("Foundation"), "%s perdeu massa sob a cornija" % room_id)
			var foundation := masonry.get_node("Foundation") as Polygon2D
			_expect(is_equal_approx(foundation.polygon[0].y, -28.0), "%s expõe vazio entre colisão e alvenaria" % room_id)
			var surface_bed := masonry.get_node_or_null("SurfaceBed") as Polygon2D
			_expect(surface_bed != null and is_equal_approx(surface_bed.polygon[0].y, -28.0), "%s perdeu leito visível sob as juntas" % room_id)
			for segment_index in range(4):
				var segment := masonry.get_node_or_null("GallerySegment%02d" % segment_index) as Sprite2D
				_expect(segment != null and segment.texture != null, "%s perdeu trecho visível %d do piso" % [room_id, segment_index])
		else:
			_expect(expanded.ground_presentation == "painted", "%s deveria preservar o primeiro plano pintado" % room_id)
			_expect(expanded_ground.has_node("ContactShadow"), "%s perdeu contato entre fundo e colisão" % room_id)
		_expect(not expanded_ground.has_node("FloorTile00"), "%s voltou a cobrir o fundo com piso duplicado" % room_id)
		var floor_seam := expanded_ground.get_node("FloorContactSeam") as Line2D
		_expect(floor_seam.width <= 1.0 and floor_seam.default_color.a <= 0.7, "%s voltou a desenhar régua de colisão sobre o piso" % room_id)
		var surfaces: Array[float] = []
		var gallery_rows: Dictionary = {}
		for platform_name in expanded_layouts[room_id]:
			var platform := expanded.get_node("World/%s" % platform_name) as StaticBody2D
			var platform_shape := platform.get_node("CollisionShape2D").shape as RectangleShape2D
			var platform_surface: float = platform.position.y - platform_shape.size.y * 0.5
			surfaces.append(platform_surface)
			_expect(platform.has_node("GreekGallery"), "%s/%s perdeu borda arquitetônica" % [room_id, platform_name])
			var gallery := platform.get_node("GreekGallery") as Sprite2D
			var gallery_texture := gallery.texture as AtlasTexture
			_expect(gallery_texture != null, "%s/%s perdeu recorte autoral da galeria" % [room_id, platform_name])
			if gallery_texture != null:
				gallery_rows[gallery_texture.region.position.y] = true
			_expect(platform.has_node("GroundedSupports"), "%s/%s voltou a flutuar" % [room_id, platform_name])
			_expect(platform.get_node("GroundedSupports").get_child_count() == 2, "%s/%s não possui dois apoios" % [room_id, platform_name])
			var walkable_seam := platform.get_node("WalkableEdge") as Line2D
			_expect(walkable_seam.width <= 0.75 and walkable_seam.default_color.a <= 0.5, "%s/%s voltou a parecer plataforma de debug" % [room_id, platform_name])
		_expect(gallery_rows.size() >= mini(2, expanded_layouts[room_id].size()), "%s repete a mesma galeria em todos os desafios" % room_id)
		surfaces.sort()
		var previous_expanded_surface := expanded_surface
		for surface_index in range(surfaces.size() - 1, -1, -1):
			var next_surface: float = surfaces[surface_index]
			_expect(previous_expanded_surface - next_surface <= SAFE_VERTICAL_RISE, "%s excede o envelope vertical entre galerias" % room_id)
			previous_expanded_surface = next_surface
		expanded.queue_free()
		await process_frame

	var bridge_scene = load("res://godot/scenes/world/processional_bridge.tscn").instantiate()
	var bridge_harpy := bridge_scene.get_node("World/MarbleHarpy") as CharacterBody2D
	_expect(bridge_harpy.position.x >= 720.0, "Harpia da Ponte nasce sob o HUD e oculta seu primeiro telegraph")
	bridge_scene.free()

	# Cadência de combate no avanço oeste -> leste. As três salas introdutórias
	# apresentam um único arquétipo; as conjunções espaçam as aquisições para o
	# jogador ler a primeira ameaça antes de a segunda entrar em atividade.
	var introduction_rooms := {
		"root_crypt": ["SteleBearer", SteleBearer.ENGAGEMENT_RANGE],
		"memory_annex": ["BlindOracle", BlindOracle.ENGAGEMENT_RANGE],
		"wind_crypt": ["MarbleHarpy", MarbleHarpy.ENGAGEMENT_RANGE],
	}
	for room_id in introduction_rooms:
		var introduction = (load(EXPANDED_SCENES[room_id]) as PackedScene).instantiate()
		var enemies := introduction.get_node("World").get_children().filter(
			func(child: Node): return child is SteleBearer or child is BlindOracle or child is MarbleHarpy
		)
		_expect(enemies.size() == 1, "%s deixou de apresentar uma ameaça isolada" % room_id)
		var enemy_name: String = introduction_rooms[room_id][0]
		var enemy := introduction.get_node("World/%s" % enemy_name) as Node2D
		_expect_telegraph_framed(room_id, enemy_name, enemy.position, float(introduction_rooms[room_id][1]))
		introduction.free()

	var conjunction_rooms := {
		"broken_agora": [
			["SteleBearer", SteleBearer.ENGAGEMENT_RANGE],
			["BlindOracle", BlindOracle.ENGAGEMENT_RANGE],
		],
		"processional_bridge": [
			["MarbleHarpy", MarbleHarpy.ENGAGEMENT_RANGE],
			["SteleBearer", SteleBearer.ENGAGEMENT_RANGE],
		],
	}
	for room_id in conjunction_rooms:
		var conjunction = (load(EXPANDED_SCENES[room_id]) as PackedScene).instantiate()
		var activation_points: Array[float] = []
		for encounter_data in conjunction_rooms[room_id]:
			var enemy_name: String = encounter_data[0]
			var enemy := conjunction.get_node("World/%s" % enemy_name) as Node2D
			activation_points.append(_expect_telegraph_framed(room_id, enemy_name, enemy.position, float(encounter_data[1])))
		_expect(
			activation_points[1] - activation_points[0] >= MIN_CONJUNCTION_ACTIVATION_GAP,
			"%s ativa duas ameaças sem corredor de leitura suficiente" % room_id
		)
		conjunction.free()

	# Santuário: arena plana para duelo. A distância inicial garante leitura do
	# Arauto antes do primeiro contato e evita plataforma que quebre o footwork.
	var sanctuary = load("res://godot/scenes/sanctuary_final.tscn").instantiate()
	var sanctuary_ground := sanctuary.get_node("World/Ground") as StaticBody2D
	var sanctuary_shape := sanctuary_ground.get_node("CollisionShape2D").shape as RectangleShape2D
	var sanctuary_surface: float = sanctuary_ground.position.y - sanctuary_shape.size.y * 0.5
	var sanctuary_player := sanctuary.get_node("World/Player") as CharacterBody2D
	var herald := sanctuary.get_node("World/LastHerald") as CharacterBody2D
	_expect(is_equal_approx(sanctuary_surface, 298.0), "Santuário perdeu a linha de chão canônica")
	_expect(sanctuary_shape.size.x >= 1280.0, "arena do Arauto não cobre o viewport")
	_expect(herald.position.x - sanctuary_player.position.x >= 640.0, "Arauto inicia sem distância de leitura suficiente")
	_expect(not sanctuary.has_node("World/Platforms"), "arena do Arauto ganhou plataforma que prejudica o duelo")
	sanctuary.free()

	if failures.is_empty():
		print("PASS level_design_metrics_test: salas, envelopes, sustentação, enquadramento e gramática de desafio")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL level_design_metrics_test: %s" % failure)
	quit(1)
