extends CanvasLayer

const WorldGraphScript := preload("res://godot/scripts/world/world_graph.gd")

var panel: Control
var map_open := false
var current_room_id := ""
var pause_state_before_map := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 90
	panel = Control.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.visible = false
	panel.draw.connect(_draw_map)
	add_child(panel)
	get_tree().node_added.connect(_on_node_added)
	get_node("/root/Accessibility").input_device_changed.connect(_on_input_device_changed)
	_refresh_current_room()

func _on_input_device_changed(_is_gamepad: bool) -> void:
	if map_open:
		panel.queue_redraw()

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("eod_map"):
		if map_open:
			set_map_open(false)
		elif not get_node("/root/PauseMenu").visible:
			set_map_open(true)

func set_map_open(open: bool) -> void:
	if open == map_open:
		return
	if open:
		pause_state_before_map = get_tree().paused
	map_open = open
	panel.visible = open
	if open:
		_refresh_current_room()
		panel.queue_redraw()
	get_tree().paused = true if open else pause_state_before_map

func _on_node_added(node: Node) -> void:
	if node == get_tree().current_scene:
		call_deferred("_refresh_current_room")

func _refresh_current_room() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var resolved_room_id := WorldGraphScript.room_id_for_scene(scene.scene_file_path)
	if not resolved_room_id.is_empty():
		current_room_id = resolved_room_id
		get_node("/root/GameState").visit_room(current_room_id)

func map_position(room_id: String) -> Vector2:
	var layout := _map_layout()
	return Vector2(WorldGraphScript.ROOMS[room_id].map) * float(layout.scale) + Vector2(layout.offset)

func _map_layout() -> Dictionary:
	var graph_bounds := _graph_bounds()
	var available := Rect2(Vector2(42, 78), Vector2(panel.size.x - 84, panel.size.y - 150))
	var map_scale := minf(available.size.x / graph_bounds.size.x, available.size.y / graph_bounds.size.y)
	var drawn_size := graph_bounds.size * map_scale
	var offset := available.position + (available.size - drawn_size) * 0.5 - graph_bounds.position * map_scale
	return {"scale": map_scale, "offset": offset}

## Limites do desenho derivados das posições do WorldGraph, para que o mapa
## acompanhe a reescrita das salas sem precisar de constantes novas aqui.
func _graph_bounds() -> Rect2:
	var fallback := Rect2(Vector2(90, 75), Vector2(805, 210))
	var min_pos := Vector2(INF, INF)
	var max_pos := Vector2(-INF, -INF)
	for room_id in WorldGraphScript.ROOMS:
		var pos: Vector2 = WorldGraphScript.ROOMS[room_id].map
		min_pos = min_pos.min(pos)
		max_pos = max_pos.max(pos)
	if min_pos.x == INF:
		return fallback
	var pad := Vector2(30, 30)
	return Rect2(min_pos - pad, (max_pos - min_pos) + pad * 2)

func _draw_map() -> void:
	panel.draw_rect(Rect2(Vector2.ZERO, panel.size), Color(0.018, 0.025, 0.045, 0.96))
	var visited: Array = get_node("/root/GameState").profile.get("visited_rooms", [])
	var ariadne_equipped: bool = get_node("/root/GameState").has_relic_equipped("ariadne_thread")
	var revealed_neighbors: Array[String] = []
	if ariadne_equipped:
		revealed_neighbors = WorldGraphScript.neighbors(current_room_id)
	var objective_room := _objective_room(visited)
	for edge in WorldGraphScript.EDGES:
		var from_id: String = edge[0]
		var to_id: String = edge[1]
		if not visited.has(from_id) and not visited.has(to_id):
			continue
		var from_pos := map_position(from_id)
		var to_pos := map_position(to_id)
		var known := visited.has(from_id) and visited.has(to_id)
		panel.draw_line(from_pos, to_pos, Color(0.32, 0.55, 0.62, 0.72) if known else Color(0.2, 0.25, 0.31, 0.5), 2.0)
		var gate_id := str(edge[2])
		if not gate_id.is_empty():
			_draw_gate((from_pos + to_pos) * 0.5, gate_id, known, from_pos.direction_to(to_pos))
		if visited.has(from_id) != visited.has(to_id):
			var known_pos := from_pos if visited.has(from_id) else to_pos
			var hidden_pos := to_pos if visited.has(from_id) else from_pos
			var direction := known_pos.direction_to(hidden_pos)
			panel.draw_line(known_pos + direction * 11.0, known_pos + direction * 20.0, Color(0.75, 0.8, 0.84, 0.8), 3.0)
	for room_id in WorldGraphScript.ROOMS:
		if not visited.has(room_id) and room_id != current_room_id and not revealed_neighbors.has(room_id) and room_id != objective_room:
			continue
		var data: Dictionary = WorldGraphScript.ROOMS[room_id]
		var position := map_position(room_id)
		var current: bool = room_id == current_room_id
		var room_color := Color(0.24, 0.9, 1.0) if current else (Color(0.72, 0.58, 0.31) if visited.has(room_id) else Color(0.37, 0.42, 0.5, 0.65))
		panel.draw_circle(position, 13.0 if current else 9.0, room_color)
		if room_id == objective_room:
			panel.draw_arc(position, 16.0, 0.0, TAU, 24, Color(0.93, 0.72, 0.3), 2.0)
		panel.draw_string(ThemeDB.fallback_font, position + Vector2(-39, 25), WorldGraphScript.map_label(room_id), HORIZONTAL_ALIGNMENT_CENTER, 78, 9, Color(0.83, 0.88, 0.96))
	panel.draw_string(ThemeDB.fallback_font, Vector2(50, 54), "MAPA DOS ECOS", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(0.67, 0.91, 1.0))
	panel.draw_string(ThemeDB.fallback_font, Vector2(panel.size.x - 245, 49), "◆ bloqueio  ━ saída  ◎ objetivo", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.62, 0.67, 0.75))
	if not objective_room.is_empty():
		var objective_name := str(WorldGraphScript.ROOMS[objective_room].name)
		panel.draw_string(ThemeDB.fallback_font, Vector2(50, panel.size.y - 63), "RUMOR ATIVO · %s" % objective_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.93, 0.72, 0.3))
	var map_glyph: String = get_node("/root/Accessibility").binding_label(&"eod_map")
	panel.draw_string(ThemeDB.fallback_font, Vector2(50, panel.size.y - 42), "%s · fechar" % map_glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.64, 0.7, 0.8))

func _draw_gate(position: Vector2, gate_id: String, resolved: bool, edge_direction: Vector2) -> void:
	var radius := 6.0
	var color := Color(0.72, 0.58, 0.31) if resolved else Color(0.7, 0.42, 0.8)
	var points := PackedVector2Array([
		position + Vector2(0, -radius), position + Vector2(radius, 0),
		position + Vector2(0, radius), position + Vector2(-radius, 0),
	])
	panel.draw_colored_polygon(points, color)
	var label_offset := Vector2(7, 3) if absf(edge_direction.y) > absf(edge_direction.x) else Vector2(-28, -10)
	panel.draw_string(ThemeDB.fallback_font, position + label_offset, WorldGraphScript.gate_label(gate_id), HORIZONTAL_ALIGNMENT_CENTER, 56, 7, Color(0.9, 0.87, 0.8))

func _objective_room(visited: Array) -> String:
	var profile: Dictionary = get_node("/root/GameState").profile
	if visited.has("gardens") and not visited.has("ossuary"):
		return "ossuary"
	if visited.has("broken_agora") and str(profile.get("archive_decision", "")).is_empty():
		return "archive"
	if visited.has("freedom") and not visited.has("sanctuary"):
		return "sanctuary"
	return ""
