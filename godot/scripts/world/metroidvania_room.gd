extends Node2D

const WorldGraphScript := preload("res://godot/scripts/world/world_graph.gd")

@export var room_id := ""
@export var area_title := "Ruína sem Nome"
@export var left_room_id := ""
@export var right_room_id := ""
@export var right_required_echo := ""
@export var atmosphere := Color(0.07, 0.09, 0.13)
@export var stone := Color(0.16, 0.17, 0.19)
@export var accent := Color(0.42, 0.7, 0.78)
@export_enum("columns", "roots", "archive", "wind", "procession") var landmark := "columns"
@export_enum("flat", "crypt_steps", "agora_cover", "annex_gallery", "wind_perches", "bridge_trial", "quiet") var layout := "flat"
@export_file("*.png") var background_path := ""
@export var background_position := Vector2(640, 180)
@export var background_scale := Vector2(0.715, 0.52)
@export var background_tint := Color(0.64, 0.68, 0.72, 0.92)
@export var background_flip_h := false
@export_file("*.png") var floor_texture_path := "res://assets/tiles/stone-floor-64.png"
@export var floor_tint := Color(0.62, 0.66, 0.68, 1.0)
@export_enum("painted", "masonry") var ground_presentation := "painted"

const MASONRY_GALLERY_PATH := "res://assets/tiles/archive-platform-kit-v1.png"
const MASONRY_GALLERY_REGIONS := [
	Rect2(70, 130, 1100, 250),
	Rect2(70, 550, 1100, 250),
	Rect2(70, 970, 1100, 250),
]

@onready var player: CharacterBody2D = $World/Player
@onready var hud = $CanvasLayer/GameHUD
@onready var camera: CameraDirector = $World/Player/Camera2D

var transition_locked := true
var retrying_checkpoint := false

func _ready() -> void:
	var game_state := get_node("/root/GameState")
	game_state.visit_room(room_id)
	player.set_echo(str(game_state.profile.get("echo", "Nenhum")))
	_build_room()
	_start_regional_ambience()
	# Generic vistas use y=304 as their painted/collision surface. Spawning at
	# the older bespoke-room y=296 produced an eight-pixel drop (and one visible
	# frame of levitation) on every transition.
	var fallback_spawn := Vector2(1168, 304) if game_state.last_room_id == right_room_id else Vector2(112, 304)
	player.global_position = game_state.get_checkpoint(scene_file_path, fallback_spawn)
	hud.bind_player(player)
	hud.set_area(area_title)
	hud.set_prompt("")
	camera.limit_left = 0
	camera.limit_right = 1280
	camera.limit_top = 0
	camera.limit_bottom = 360
	player.attack_connected.connect(_on_player_attack_connected)
	player.echo_connected.connect(_on_player_echo_connected)
	player.damage_received.connect(_on_player_damage_received)
	player.landed.connect(_on_player_landed)
	player.died.connect(_on_player_died)
	get_tree().create_timer(0.45).timeout.connect(func(): transition_locked = false)

func _on_player_attack_connected(_damage: int) -> void:
	camera.add_impact(3.4, 0.07)

func _on_player_echo_connected(_echo_name: String, _damage: int) -> void:
	camera.add_impact(4.4, 0.09)

func _on_player_damage_received(_amount: int) -> void:
	camera.add_impact(4.6, 0.08)

func _on_player_landed(_world_position: Vector2, intensity: float) -> void:
	camera.add_impact(intensity, 0.08)

func _on_player_died() -> void:
	if retrying_checkpoint:
		return
	retrying_checkpoint = true
	transition_locked = true
	player.controls_locked = true
	hud.set_prompt("O Eco se dispersa... O Eco reconduz ao último marco...")
	await get_tree().create_timer(1.0).timeout
	get_node("/root/GameState").return_to_checkpoint()

func _start_regional_ambience() -> void:
	var stream_path := "res://assets/audio/ambient-temple.ogg"
	if landmark == "archive" or room_id == "herald_approach":
		stream_path = "res://assets/audio/archive-dark-ambient.ogg"
	elif landmark == "wind":
		stream_path = "res://assets/audio/wind-crypt-ambient.ogg"
	var ambience := AudioStreamPlayer.new()
	ambience.name = "RegionalAmbience"
	ambience.stream = load(stream_path)
	if ambience.stream is AudioStreamOggVorbis:
		ambience.stream.loop = true
	ambience.bus = &"Ambience"
	ambience.volume_db = -13.0
	add_child(ambience)
	if DisplayServer.get_name() != "headless":
		ambience.play()

func _build_room() -> void:
	var backdrop := Polygon2D.new()
	backdrop.name = "Atmosphere"
	backdrop.polygon = PackedVector2Array([Vector2(0, 0), Vector2(1280, 0), Vector2(1280, 360), Vector2(0, 360)])
	backdrop.color = atmosphere
	backdrop.z_index = -20
	$World.add_child(backdrop)
	_build_background()
	_build_architecture()
	_build_ground()
	_build_room_layout()
	if not left_room_id.is_empty():
		_build_gate("WestGate", 20.0, left_room_id, "")
	if not right_room_id.is_empty():
		_build_gate("EastGate", 1260.0, right_room_id, right_required_echo)

func _build_ground() -> void:
	var body := StaticBody2D.new()
	body.name = "Ground"
	body.position = Vector2(640, 332)
	var collision := CollisionShape2D.new()
	collision.name = "CollisionShape2D"
	var shape := RectangleShape2D.new()
	shape.size = Vector2(1280, 56)
	collision.shape = shape
	body.add_child(collision)
	# Collision and presentation remain independent, but the scene must declare
	# which visual surface actually supports the actor. Some authored vistas end in
	# a painted foreground; others expose a void at y=304 and therefore need a real
	# architectural course. Treating both cases alike was the source of the recurring
	# "invisible platform" regression.
	if background_path.is_empty():
		var slab := Polygon2D.new()
		slab.polygon = PackedVector2Array([Vector2(-640, -28), Vector2(640, -28), Vector2(640, 28), Vector2(-640, 28)])
		slab.color = stone
		body.add_child(slab)
		var floor_texture := load(floor_texture_path) as Texture2D
		if floor_texture != null:
			for index in range(20):
				var floor_tile := Sprite2D.new()
				floor_tile.name = "FloorTile%02d" % index
				floor_tile.texture = floor_texture
				floor_tile.position = Vector2(-608 + index * 64, 0)
				floor_tile.modulate = floor_tint
				floor_tile.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				body.add_child(floor_tile)
	elif ground_presentation == "masonry":
		_add_masonry_ground(body)
	else:
		var contact_shadow := Polygon2D.new()
		contact_shadow.name = "ContactShadow"
		contact_shadow.polygon = PackedVector2Array([
			Vector2(-640, -28), Vector2(640, -28),
			Vector2(640, -22), Vector2(-640, -22),
		])
		contact_shadow.color = Color(0.01, 0.015, 0.025, 0.58)
		body.add_child(contact_shadow)
	var lip := Line2D.new()
	lip.name = "FloorContactSeam"
	lip.points = PackedVector2Array([Vector2(-640, -28), Vector2(640, -28)])
	# A linha clara anterior lia como giz de graybox/plataforma invisível em
	# 1280×720. O piso pintado já fornece o ressalto: aqui basta uma junta escura
	# e fina para casar a colisão com a arte, sem contornar toda a sala.
	lip.width = 0.75
	lip.default_color = Color(floor_tint.darkened(0.34), 0.62)
	body.add_child(lip)
	$World.add_child(body)

func _add_masonry_ground(body: StaticBody2D) -> void:
	var masonry := Node2D.new()
	masonry.name = "MasonryFloor"
	body.add_child(masonry)

	# The opaque mass prevents the background void from showing through the joints
	# and gives the cornice a believable continuation below the camera crop.
	var foundation := Polygon2D.new()
	foundation.name = "Foundation"
	foundation.polygon = PackedVector2Array([
		Vector2(-640, -28), Vector2(640, -28),
		Vector2(640, 56), Vector2(-640, 56),
	])
	foundation.color = Color(stone.darkened(0.16), 0.98)
	foundation.z_index = -1
	masonry.add_child(foundation)
	var surface_bed := Polygon2D.new()
	surface_bed.name = "SurfaceBed"
	surface_bed.polygon = PackedVector2Array([
		Vector2(-640, -28), Vector2(640, -28),
		Vector2(640, -14), Vector2(-640, -14),
	])
	surface_bed.color = Color(floor_tint.darkened(0.12), 0.98)
	masonry.add_child(surface_bed)

	var gallery_texture := load(MASONRY_GALLERY_PATH) as Texture2D
	if gallery_texture == null:
		push_warning("Piso arquitetônico ausente: %s" % MASONRY_GALLERY_PATH)
		return
	var segment_spacing := 320.0
	# Sobreposição deliberada: as três variantes possuem margens transparentes
	# diferentes. Renderizar cada curso com 360 px fecha as juntas sem esticar um
	# único sprite por toda a tela ou criar trechos caminháveis visualmente vazios.
	var segment_render_width := 360.0
	var segment_scale := segment_render_width / 1100.0
	for index in range(4):
		var gallery_region := AtlasTexture.new()
		gallery_region.atlas = gallery_texture
		gallery_region.region = MASONRY_GALLERY_REGIONS[index % MASONRY_GALLERY_REGIONS.size()]
		var segment := Sprite2D.new()
		segment.name = "GallerySegment%02d" % index
		segment.texture = gallery_region
		segment.position = Vector2(-480.0 + index * segment_spacing, 9.6)
		segment.scale = Vector2(segment_scale, segment_scale)
		segment.flip_h = index == 3
		segment.modulate = floor_tint.lightened(0.12)
		segment.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		masonry.add_child(segment)

func _build_room_layout() -> void:
	match layout:
		"crypt_steps":
			_add_stone_platform("RootShelfWest", Vector2(455, 244), 160.0, 2, true)
			_add_stone_platform("RootShelfEast", Vector2(1080, 222), 192.0, 0)
		"agora_cover":
			_add_stone_platform("AgoraDais", Vector2(505, 240), 176.0, 1)
			_add_stone_platform("OracleTribune", Vector2(1015, 226), 192.0, 0, true)
		"annex_gallery":
			_add_stone_platform("LowerCatalogue", Vector2(435, 246), 176.0, 2)
			_add_stone_platform("UpperCatalogue", Vector2(825, 202), 208.0, 1, true)
		"wind_perches":
			_add_stone_platform("WindPerchWest", Vector2(455, 238), 144.0, 0)
			_add_stone_platform("WindPerchEast", Vector2(925, 218), 176.0, 2, true)
		"bridge_trial":
			_add_stone_platform("ProcessionDais", Vector2(575, 242), 176.0, 1, true)
			_add_stone_platform("VowPlatform", Vector2(1080, 232), 160.0, 2)

func _add_stone_platform(node_name: String, center: Vector2, width: float, gallery_variant := 0, flip_gallery := false) -> void:
	var platform := StaticBody2D.new()
	platform.name = node_name
	platform.position = center
	var collision := CollisionShape2D.new()
	collision.name = "CollisionShape2D"
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width, 18.0)
	collision.shape = shape
	platform.add_child(collision)
	# A platform must read as architecture, never as a collision rectangle.  Each
	# ledge is a cropped Greek gallery asset seated on a tapered masonry pier that
	# reaches the room floor. This also makes its collision silhouette believable.
	var support_bottom := 304.0 - center.y
	var support_kit := load("res://assets/props/greek-ruin-archive-kit-v1.png") as Texture2D
	if support_kit != null:
		var supports := Node2D.new()
		supports.name = "GroundedSupports"
		supports.z_index = -1
		platform.add_child(supports)
		var support_height := maxf(38.0, support_bottom - 7.0)
		# Strip zero fills almost the entire atlas height; unlike the ruined half-
		# column strip it remains visibly connected when reduced to gameplay scale.
		var support_scale := support_height / 920.0
		for side in [-1.0, 1.0]:
			var support_region := AtlasTexture.new()
			support_region.atlas = support_kit
			support_region.region = Rect2(0, 0, 384, 1024)
			var support := Sprite2D.new()
			support.name = "IonicPierWest" if side < 0.0 else "IonicPierEast"
			support.texture = support_region
			support.position = Vector2(side * width * 0.29, 10.0 + support_height * 0.5)
			support.scale = Vector2(support_scale, support_scale)
			support.modulate = floor_tint.darkened(0.06)
			support.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			supports.add_child(support)
	else:
		var pier := Polygon2D.new()
		pier.name = "GroundedPierFallback"
		pier.polygon = PackedVector2Array([
			Vector2(-width * 0.24, 10), Vector2(width * 0.24, 10),
			Vector2(width * 0.3, support_bottom), Vector2(-width * 0.3, support_bottom),
		])
		pier.color = Color(stone.darkened(0.11), 0.92)
		pier.z_index = -1
		platform.add_child(pier)
	var gallery_texture := load("res://assets/tiles/archive-platform-kit-v1.png") as Texture2D
	if gallery_texture != null:
		var safe_variant := clampi(gallery_variant, 0, MASONRY_GALLERY_REGIONS.size() - 1)
		var gallery_region := AtlasTexture.new()
		gallery_region.atlas = gallery_texture
		gallery_region.region = MASONRY_GALLERY_REGIONS[safe_variant]
		var gallery := Sprite2D.new()
		gallery.name = "GreekGallery"
		gallery.texture = gallery_region
		gallery.position = Vector2(0, 10)
		gallery.scale = Vector2(width / 1100.0, width / 1100.0)
		gallery.flip_h = flip_gallery
		gallery.modulate = floor_tint.lightened(0.14)
		gallery.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		platform.add_child(gallery)
	else:
		var cap := Polygon2D.new()
		cap.name = "FallbackCap"
		cap.polygon = PackedVector2Array([
			Vector2(-width * 0.5, -10), Vector2(width * 0.5, -10),
			Vector2(width * 0.46, 14), Vector2(-width * 0.46, 14),
		])
		cap.color = stone.lightened(0.08)
		platform.add_child(cap)
	var contact := Line2D.new()
	contact.name = "WalkableEdge"
	contact.points = PackedVector2Array([Vector2(-width * 0.46, -9), Vector2(width * 0.46, -9)])
	# A galeria já possui um capitel pixelado. Reforçar o topo com uma faixa
	# luminosa criava uma régua flutuante; uma junta curta e baixa preserva a
	# leitura de pouso sem competir com a arquitetura.
	contact.width = 0.65
	contact.default_color = Color(floor_tint.lightened(0.05), 0.38)
	platform.add_child(contact)
	$World.add_child(platform)

func _build_background() -> void:
	if background_path.is_empty():
		return
	var texture := load(background_path) as Texture2D
	if texture == null:
		push_warning("Fundo de sala ausente: %s" % background_path)
		return
	var vista := Sprite2D.new()
	vista.name = "AuthoredVista"
	vista.texture = texture
	vista.position = background_position
	vista.scale = background_scale
	vista.flip_h = background_flip_h
	vista.modulate = background_tint
	vista.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	vista.z_index = -18
	$World.add_child(vista)
	var depth_veil := Polygon2D.new()
	depth_veil.name = "DepthVeil"
	depth_veil.polygon = PackedVector2Array([Vector2(0, 0), Vector2(1280, 0), Vector2(1280, 360), Vector2(0, 360)])
	depth_veil.color = Color(atmosphere, 0.13)
	depth_veil.z_index = -17
	$World.add_child(depth_veil)

func _build_architecture() -> void:
	if not background_path.is_empty():
		_build_authored_foreground()
		return
	for depth in range(3):
		var alpha := 0.13 + depth * 0.07
		var color := stone.lightened(0.03 * depth)
		color.a = alpha
		for index in range(6):
			var mass := Polygon2D.new()
			var x := 65.0 + index * 235.0 + depth * 38.0
			var height := 105.0 + float((index * 47 + depth * 31) % 110)
			mass.polygon = PackedVector2Array([Vector2(x - 34, 304), Vector2(x - 26, 304 - height), Vector2(x + 28, 304 - height - 16), Vector2(x + 38, 304)])
			mass.color = color
			mass.z_index = -12 + depth
			$World.add_child(mass)
	match landmark:
		"roots": _build_root_landmark()
		"archive": _build_archive_landmark()
		"wind": _build_wind_landmark()
		"procession": _build_procession_landmark()
		_: _build_column_landmark()

func _build_authored_foreground() -> void:
	var kit := load("res://assets/props/greek-ruin-archive-kit-v1.png") as Texture2D
	if kit == null:
		return
	match landmark:
		"roots":
			_add_kit_prop(kit, 1, Vector2(315, 202), Vector2(0.22, 0.22), false, Color(0.42, 0.46, 0.42, 0.72))
			_add_kit_prop(kit, 0, Vector2(1130, 190), Vector2(0.2, 0.2), true, Color(0.34, 0.38, 0.35, 0.58))
		"archive":
			_add_kit_prop(kit, 2, Vector2(805, 201), Vector2(0.2, 0.2), false, Color(0.48, 0.43, 0.58, 0.72))
			_add_kit_prop(kit, 1, Vector2(275, 210), Vector2(0.19, 0.19), true, Color(0.4, 0.39, 0.48, 0.62))
		"wind":
			_add_kit_prop(kit, 0, Vector2(430, 195), Vector2(0.2, 0.2), false, Color(0.4, 0.58, 0.62, 0.58))
			_add_kit_prop(kit, 3, Vector2(1050, 202), Vector2(0.2, 0.2), true, Color(0.38, 0.54, 0.6, 0.55))
		"procession":
			_add_kit_prop(kit, 0, Vector2(350, 192), Vector2(0.21, 0.21), false, Color(0.52, 0.48, 0.43, 0.66))
			_add_kit_prop(kit, 1, Vector2(940, 202), Vector2(0.21, 0.21), true, Color(0.48, 0.44, 0.4, 0.62))
		_:
			_add_kit_prop(kit, 0, Vector2(720, 190), Vector2(0.22, 0.22), false, Color(0.5, 0.52, 0.5, 0.62))

func _add_kit_prop(texture: Texture2D, region_index: int, position: Vector2, prop_scale: Vector2, flip: bool, tint: Color) -> void:
	var atlas := AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = Rect2(region_index * 384, 0, 384, 1024)
	var prop := Sprite2D.new()
	prop.texture = atlas
	prop.position = position
	prop.scale = prop_scale
	prop.flip_h = flip
	prop.modulate = tint
	prop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	prop.z_index = -2
	$World.add_child(prop)

func _build_column_landmark() -> void:
	for x in [360.0, 920.0]:
		var column := Polygon2D.new()
		column.polygon = PackedVector2Array([Vector2(x - 24, 302), Vector2(x - 18, 96), Vector2(x + 18, 96), Vector2(x + 24, 302)])
		column.color = stone.lightened(0.12)
		column.z_index = -3
		$World.add_child(column)

func _build_root_landmark() -> void:
	for index in range(7):
		var root := Line2D.new()
		root.points = PackedVector2Array([Vector2(120 + index * 170, 304), Vector2(220 + index * 130, 220 - index % 2 * 45), Vector2(170 + index * 155, 76)])
		root.width = 12.0 - index * 0.7
		root.default_color = Color(0.19, 0.14, 0.1, 0.82)
		root.z_index = -2
		$World.add_child(root)

func _build_archive_landmark() -> void:
	for index in range(5):
		var tablet := Polygon2D.new()
		var x := 260.0 + index * 190.0
		tablet.polygon = PackedVector2Array([Vector2(x - 52, 280), Vector2(x - 45, 150 - index % 2 * 35), Vector2(x + 45, 150 - index % 2 * 35), Vector2(x + 52, 280)])
		tablet.color = stone.lightened(0.1)
		tablet.z_index = -2
		$World.add_child(tablet)

func _build_wind_landmark() -> void:
	for index in range(5):
		var ribbon := Line2D.new()
		var y := 90.0 + index * 38.0
		ribbon.points = PackedVector2Array([Vector2(110, y), Vector2(380, y - 22), Vector2(650, y + 12), Vector2(940, y - 18), Vector2(1190, y)])
		ribbon.width = 2.0
		ribbon.default_color = Color(accent, 0.18 + index * 0.035)
		ribbon.z_index = -2
		$World.add_child(ribbon)

func _build_procession_landmark() -> void:
	for index in range(9):
		var figure := Polygon2D.new()
		var x := 175.0 + index * 112.0
		figure.polygon = PackedVector2Array([Vector2(x - 15, 304), Vector2(x - 10, 224), Vector2(x, 198), Vector2(x + 10, 224), Vector2(x + 15, 304)])
		figure.color = stone.lightened(0.08)
		figure.z_index = -2
		$World.add_child(figure)

func _build_gate(node_name: String, x: float, target_room_id: String, required_echo: String) -> void:
	var gate := Area2D.new()
	gate.name = node_name
	gate.position = Vector2(x, 245)
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(54, 128)
	collision.shape = shape
	gate.add_child(collision)
	gate.body_entered.connect(func(body: Node2D): _on_gate_entered(body, target_room_id, required_echo))
	$World.add_child(gate)
	_build_gate_architecture(node_name, x, required_echo)

func _build_gate_architecture(node_name: String, x: float, required_echo: String) -> void:
	if required_echo.is_empty() or player.active_echo == required_echo:
		return
	var threshold := Node2D.new()
	threshold.name = node_name + "Architecture"
	threshold.position = Vector2(x, 0)
	threshold.z_index = -1
	$World.add_child(threshold)
	for side in [-1.0, 1.0]:
		var jamb := Polygon2D.new()
		jamb.polygon = PackedVector2Array([
			Vector2(side * 29.0 - 5.0, 304), Vector2(side * 25.0 - 5.0, 176),
			Vector2(side * 25.0 + 5.0, 176), Vector2(side * 29.0 + 5.0, 304),
		])
		jamb.color = stone.lightened(0.14)
		threshold.add_child(jamb)
	var lintel := Line2D.new()
	lintel.points = PackedVector2Array([Vector2(-31, 178), Vector2(0, 164), Vector2(31, 178)])
	lintel.width = 5.0
	lintel.default_color = stone.lightened(0.18)
	threshold.add_child(lintel)
	var barrier := StaticBody2D.new()
	barrier.name = node_name + "EchoSeal"
	barrier.position = Vector2(x, 240)
	var barrier_shape := CollisionShape2D.new()
	barrier_shape.name = "CollisionShape2D"
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(18, 128)
	barrier_shape.shape = rectangle
	barrier.add_child(barrier_shape)
	var seal := Polygon2D.new()
	seal.name = "SealVisual"
	seal.polygon = PackedVector2Array([
		Vector2(0, -60), Vector2(10, -30), Vector2(6, 0),
		Vector2(10, 30), Vector2(0, 60), Vector2(-10, 30),
		Vector2(-6, 0), Vector2(-10, -30),
	])
	seal.color = _echo_color(required_echo)
	seal.modulate.a = 0.72
	barrier.add_child(seal)
	var spine := Line2D.new()
	spine.name = "SealSpine"
	spine.points = PackedVector2Array([Vector2(0, -54), Vector2(0, 54)])
	spine.width = 2.0
	spine.default_color = _echo_color(required_echo).lightened(0.3)
	barrier.add_child(spine)
	$World.add_child(barrier)

func _echo_color(echo_name: String) -> Color:
	match echo_name:
		"Ordem": return Color(0.95, 0.65, 0.2)
		"Memória": return Color(0.62, 0.43, 0.94)
		"Liberdade": return Color(0.25, 0.88, 0.98)
		_: return accent

func _on_gate_entered(body: Node2D, target_room_id: String, required_echo: String) -> void:
	if body != player or transition_locked:
		return
	if not required_echo.is_empty() and player.active_echo != required_echo:
		hud.set_prompt("O caminho responde ao Eco da %s." % required_echo)
		return
	var target_scene := WorldGraphScript.scene_for(target_room_id)
	if target_scene.is_empty() or not ResourceLoader.exists(target_scene):
		push_error("Sala do grafo ausente: %s" % target_room_id)
		return
	transition_locked = true
	get_node("/root/GameState").transition_to(target_room_id, room_id, target_scene)
