extends Node

const OUTPUT_DIR := "user://playtests"
const MAX_EVENTS := 5000
const MAX_ROUTE_SAMPLES := 3600
const SLOW_FRAME_MS := 20.0
const VERY_SLOW_FRAME_MS := 33.3
const SEVERE_FRAME_MS := 50.0
const SUSPENSION_FRAME_MS := 250.0

var enabled := true
var output_dir := OUTPUT_DIR
var session: Dictionary = {}
var session_file_name := ""
var current_player: Node
var current_room := ""
var idle_elapsed := 0.0
var session_elapsed := 0.0
var flush_elapsed := 0.0
var route_sample_elapsed := 0.0
var route_stationary_elapsed := 0.0
var last_route_position := Vector2.INF
var session_sequence := 0
var last_frame_ticks_usec := 0

func _ready() -> void:
	enabled = DisplayServer.get_name() != "headless"
	reset_session()
	get_tree().node_added.connect(_on_node_added)
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null and game_state.has_signal("progression_event"):
		game_state.progression_event.connect(_on_progression_event)

func reset_session() -> void:
	var started_unix := Time.get_unix_time_from_system()
	session_sequence += 1
	# O serial protege reinícios no mesmo milissegundo sem usar nome de usuário,
	# hostname ou identificador persistente de máquina.
	session_file_name = "session-%d-%03d.json" % [int(started_unix * 1000.0), session_sequence]
	session = {
		"schema": 4,
		"started_unix": started_unix,
		"duration_seconds": 0.0,
		"rooms": [],
		"room_time_seconds": {},
		"route_samples": [],
		"distance_travelled": 0.0,
		"events": [],
		"deaths": 0,
		"deaths_by_room": {},
		"damage_taken": 0,
		"damage_by_attack": {},
		"hesitations": 0,
		"action_counts": {},
		"echo_uses": {},
		"echo_hits": {},
		"performance": {
			"observed_frames": 0,
			"average_frame_ms": 0.0,
			"worst_frame_ms": 0.0,
			"frames_over_20_ms": 0,
			"frames_over_33_3_ms": 0,
			"frames_over_50_ms": 0,
			"interruptions_over_250_ms": 0,
		},
		"runtime": {
			"godot": str(Engine.get_version_info().get("string", "unknown")),
			"os": OS.get_name(),
			"renderer": RenderingServer.get_video_adapter_name(),
			"viewport": [get_viewport().size.x, get_viewport().size.y],
		},
	}
	current_room = ""
	current_player = null
	session_elapsed = 0.0
	flush_elapsed = 0.0
	idle_elapsed = 0.0
	route_sample_elapsed = 0.0
	route_stationary_elapsed = 0.0
	last_route_position = Vector2.INF
	last_frame_ticks_usec = Time.get_ticks_usec()

func begin_new_session() -> void:
	flush()
	reset_session()

func _process(delta: float) -> void:
	if not enabled:
		return
	_track_frame_clock()
	session_elapsed += delta
	flush_elapsed += delta
	session.duration_seconds = snappedf(session_elapsed, 0.1)
	if not current_room.is_empty():
		var room_times: Dictionary = session.room_time_seconds
		room_times[current_room] = float(room_times.get(current_room, 0.0)) + delta
	_track_hesitation(delta)
	_track_route(delta)
	if flush_elapsed >= 20.0:
		flush_elapsed = 0.0
		flush()

func _track_frame_clock() -> void:
	# `delta` é afetado por time scale e, portanto, não mede corretamente hitstop.
	# O relógio monotônico observa o intervalo real sem gravar amostras por frame.
	var current_ticks_usec := Time.get_ticks_usec()
	if last_frame_ticks_usec > 0 and not current_room.is_empty():
		_track_frame_time_ms(float(current_ticks_usec - last_frame_ticks_usec) / 1000.0)
	last_frame_ticks_usec = current_ticks_usec

func _track_frame_time_ms(frame_time_ms: float) -> void:
	if current_room.is_empty() or not is_finite(frame_time_ms) or frame_time_ms <= 0.0:
		return
	var performance: Dictionary = session.performance
	# Alt-tab, suspensão e breakpoint não podem deformar média/worst. Ainda são
	# contados separadamente para revisão junto do vídeo da sessão.
	if frame_time_ms > SUSPENSION_FRAME_MS:
		performance.interruptions_over_250_ms = int(performance.interruptions_over_250_ms) + 1
		return
	var observed_frames := int(performance.observed_frames)
	var next_count := observed_frames + 1
	performance.average_frame_ms = (
		float(performance.average_frame_ms) * observed_frames + frame_time_ms
	) / next_count
	performance.observed_frames = next_count
	performance.worst_frame_ms = maxf(float(performance.worst_frame_ms), frame_time_ms)
	if frame_time_ms > SLOW_FRAME_MS:
		performance.frames_over_20_ms = int(performance.frames_over_20_ms) + 1
	if frame_time_ms > VERY_SLOW_FRAME_MS:
		performance.frames_over_33_3_ms = int(performance.frames_over_33_3_ms) + 1
	if frame_time_ms > SEVERE_FRAME_MS:
		performance.frames_over_50_ms = int(performance.frames_over_50_ms) + 1

func record_room(room_id: String) -> void:
	if not enabled or room_id.is_empty() or room_id == current_room:
		return
	current_room = room_id
	session.rooms.append({"room": room_id, "at": snappedf(session_elapsed, 0.1)})
	if not (session.room_time_seconds as Dictionary).has(room_id):
		session.room_time_seconds[room_id] = 0.0
	record_event("room_entered", {"room": room_id})

func record_event(event_name: String, data: Dictionary = {}) -> void:
	if not enabled or event_name.is_empty() or (session.events as Array).size() >= MAX_EVENTS:
		return
	var event := data.duplicate(true)
	event.type = event_name
	event.at = snappedf(session_elapsed, 0.1)
	session.events.append(event)

func _on_node_added(node: Node) -> void:
	if enabled and node.is_in_group("player"):
		_bind_player(node)

func _bind_player(player: Node) -> void:
	if not is_instance_valid(player) or player == current_player:
		return
	current_player = player
	last_route_position = Vector2.INF
	route_sample_elapsed = 0.0
	route_stationary_elapsed = 0.0
	if player.has_signal("damage_received"):
		if player.has_signal("combat_damage_received"):
			player.combat_damage_received.connect(_on_combat_damage_received)
		else:
			player.damage_received.connect(_on_damage_received)
	if player.has_signal("died"):
		player.died.connect(_on_player_died)
	if player.has_signal("attack_active"):
		player.attack_active.connect(_on_attack_active)
	if player.has_signal("attack_connected"):
		player.attack_connected.connect(_on_attack_connected)
	if player.has_signal("echo_connected"):
		player.echo_connected.connect(_on_echo_connected)
	if player.has_signal("ability_committed"):
		player.ability_committed.connect(_on_ability_committed)
	if player.has_signal("vessel_stage_changed"):
		player.vessel_stage_changed.connect(_on_vessel_stage_changed)
	if player.has_signal("divine_manifestation_released"):
		player.divine_manifestation_released.connect(_on_divine_manifestation_released)

func _increment_counter(section: String, key: String, amount: int = 1) -> void:
	if not enabled:
		return
	var normalized_key := key if not key.is_empty() else "unknown"
	var counters: Dictionary = session.get(section, {})
	counters[normalized_key] = int(counters.get(normalized_key, 0)) + amount
	session[section] = counters

func _on_damage_received(amount: int) -> void:
	if not enabled:
		return
	session.damage_taken = int(session.damage_taken) + amount
	_increment_counter("damage_by_attack", "unknown", amount)
	record_event("damage", {"amount": amount, "room": current_room})

func _on_combat_damage_received(amount: int, attack_id: StringName, tags: PackedStringArray, source_kind: String) -> void:
	if not enabled:
		return
	session.damage_taken = int(session.damage_taken) + amount
	_increment_counter("damage_by_attack", String(attack_id), amount)
	record_event("damage", {
		"amount": amount,
		"room": current_room,
		"attack": String(attack_id),
		"tags": Array(tags),
		"source": source_kind,
	})

func _on_player_died() -> void:
	if not enabled:
		return
	session.deaths = int(session.deaths) + 1
	_increment_counter("deaths_by_room", current_room)
	record_event("death", {"room": current_room})
	flush()

func _on_attack_active(_origin: Vector2, _facing: float, damage: int) -> void:
	var variant := str(current_player.get("attack_variant")) if is_instance_valid(current_player) else "unknown"
	var combo := int(current_player.get("combo_index")) + 1 if is_instance_valid(current_player) else 0
	_increment_counter("action_counts", "attack_%s" % variant)
	record_event("attack", {"variant": variant, "combo": combo, "damage": damage, "room": current_room})

func _on_attack_connected(damage: int) -> void:
	_increment_counter("action_counts", "attack_hit")
	record_event("attack_hit", {"damage": damage, "room": current_room})

func _on_echo_connected(echo_name: String, damage: int) -> void:
	_increment_counter("echo_hits", echo_name)
	record_event("echo_hit", {"echo": echo_name, "damage": damage, "room": current_room})

func _on_ability_committed(ability_name: String, cost: float) -> void:
	_increment_counter("echo_uses", ability_name)
	_increment_counter("action_counts", "ability_used")
	record_event("ability_used", {"ability": ability_name, "cost": snappedf(cost, 0.1), "room": current_room})

func _on_vessel_stage_changed(stage: int) -> void:
	record_event("vessel_stage_changed", {"stage": stage, "room": current_room})

func _on_divine_manifestation_released(_origin: Vector2, damage: int) -> void:
	_increment_counter("action_counts", "divine_manifestation_released")
	record_event("divine_manifestation_released", {"damage": damage, "room": current_room})

func _on_progression_event(event_name: StringName, data: Dictionary) -> void:
	_increment_counter("action_counts", "progression_%s" % String(event_name))
	var event_data := data.duplicate(true)
	event_data.room = current_room
	record_event(String(event_name), event_data)

func _track_hesitation(delta: float) -> void:
	if not is_instance_valid(current_player) or bool(current_player.get("controls_locked")) or bool(current_player.get("is_dead")):
		idle_elapsed = 0.0
		return
	var velocity_value: Vector2 = current_player.get("velocity")
	if velocity_value.length() < 8.0:
		idle_elapsed += delta
		if idle_elapsed >= 2.5:
			session.hesitations = int(session.hesitations) + 1
			record_event("hesitation", {"room": current_room, "position": [current_player.global_position.x, current_player.global_position.y]})
			idle_elapsed = -4.0
	else:
		idle_elapsed = 0.0

func _track_route(delta: float) -> void:
	if current_room.is_empty() or not is_instance_valid(current_player) or bool(current_player.get("controls_locked")) or bool(current_player.get("is_dead")):
		return
	route_sample_elapsed += delta
	route_stationary_elapsed += delta
	if route_sample_elapsed < 1.0:
		return
	var position: Vector2 = current_player.global_position
	var first_sample := not is_finite(last_route_position.x) or not is_finite(last_route_position.y)
	var travelled := 0.0 if first_sample else last_route_position.distance_to(position)
	# Movimento relevante alimenta heatmap a cada segundo. Se o jogador fica
	# parado, uma amostra a cada quatro segundos basta para revelar concentração
	# sem inflar o JSON durante leitura, pausa mental ou observação de cenário.
	if not first_sample and travelled < 16.0 and route_stationary_elapsed < 4.0:
		route_sample_elapsed = 0.0
		return
	if (session.route_samples as Array).size() >= MAX_ROUTE_SAMPLES:
		return
	session.route_samples.append({
		"room": current_room,
		"at": snappedf(session_elapsed, 0.1),
		"position": [snappedf(position.x, 0.5), snappedf(position.y, 0.5)],
	})
	session.distance_travelled = snappedf(float(session.distance_travelled) + travelled, 0.1)
	last_route_position = position
	route_sample_elapsed = 0.0
	route_stationary_elapsed = 0.0

func flush() -> Error:
	# Menu, boot ou teste sem uma sala visitada não podem apagar a última sessão
	# útil. O arquivo individual também impede que três playtests se sobrescrevam.
	if not enabled or (session.rooms as Array).is_empty():
		return OK
	var make_error := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output_dir))
	if make_error != OK:
		return make_error
	var snapshot := _session_snapshot()
	var latest := output_dir.path_join("latest-session.json")
	var latest_error := AtomicJsonStore.write_dictionary(
		snapshot,
		latest,
		output_dir.path_join("latest-session.pending.json"),
		output_dir.path_join("latest-session.backup.json"),
		"  "
	)
	if latest_error != OK:
		push_warning("Falha ao gravar telemetria mais recente: erro %s." % latest_error)
		return latest_error
	var archive := output_dir.path_join(session_file_name)
	var archive_error := AtomicJsonStore.write_dictionary(
		snapshot,
		archive,
		archive.trim_suffix(".json") + ".pending.json",
		archive.trim_suffix(".json") + ".backup.json",
		"  "
	)
	if archive_error != OK:
		push_warning("Falha ao arquivar telemetria: erro %s." % archive_error)
	return archive_error

func _session_snapshot() -> Dictionary:
	var snapshot := session.duplicate(true)
	var room_times: Dictionary = snapshot.room_time_seconds
	for room_id in room_times:
		room_times[room_id] = snappedf(float(room_times[room_id]), 0.1)
	var performance: Dictionary = snapshot.performance
	performance.average_frame_ms = snappedf(float(performance.average_frame_ms), 0.01)
	performance.worst_frame_ms = snappedf(float(performance.worst_frame_ms), 0.01)
	return snapshot

func _exit_tree() -> void:
	flush()
