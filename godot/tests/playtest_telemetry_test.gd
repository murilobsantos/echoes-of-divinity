extends SceneTree

class FakePlayer:
	extends CharacterBody2D
	signal damage_received(amount: int)
	signal combat_damage_received(amount: int, attack_id: StringName, tags: PackedStringArray, source_kind: String)
	signal died
	signal attack_active(origin: Vector2, facing_direction: float, damage: int)
	signal attack_connected(damage: int)
	signal echo_connected(echo_name: String, damage: int)
	signal ability_committed(ability_name: String, cost: float)
	signal vessel_stage_changed(stage: int)
	signal divine_manifestation_released(world_position: Vector2, damage: int)
	var controls_locked := false
	var is_dead := false
	var attack_variant := "heavy"
	var combo_index := 2

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _run() -> void:
	var telemetry: Variant = load("res://godot/scripts/playtest_telemetry.gd").new()
	telemetry.output_dir = "user://playtests-contract"
	root.add_child(telemetry)
	await process_frame
	_cleanup_output(telemetry.output_dir)
	telemetry.enabled = true
	telemetry.reset_session()
	var disabled_snapshot: Dictionary = telemetry.session.duplicate(true)
	telemetry.enabled = false
	telemetry.record_room("qa_capture")
	telemetry.record_event("damage", {"amount": 99})
	telemetry._on_damage_received(99)
	telemetry._on_player_died()
	_expect(telemetry.session == disabled_snapshot, "telemetria desabilitada ainda coleta ou altera sessão")
	telemetry.enabled = true
	var player := FakePlayer.new()
	root.add_child(player)
	telemetry._bind_player(player)
	telemetry.record_room("contract_room")
	telemetry._process(0.4)
	var automatic_frames_before := int(telemetry.session.performance.observed_frames)
	for frame_time_ms in [16.0, 18.0, 25.0, 40.0, 60.0, 300.0]:
		telemetry._track_frame_time_ms(frame_time_ms)
	player.global_position = Vector2(10.0, 304.0)
	telemetry._track_route(1.1)
	player.global_position = Vector2(42.0, 304.0)
	telemetry._track_route(1.1)
	telemetry._track_hesitation(2.6)
	player.attack_active.emit(player.global_position, 1.0, 5)
	player.attack_connected.emit(5)
	player.ability_committed.emit("Ordem", 5.0)
	player.echo_connected.emit("Ordem", 2)
	player.vessel_stage_changed.emit(2)
	player.divine_manifestation_released.emit(player.global_position, 8)
	player.combat_damage_received.emit(4, &"herald_cleave", PackedStringArray(["enemy", "melee"]), "last_herald")
	# O sinal legado permanece conectado às salas, mas a telemetria usa apenas o
	# evento detalhado quando ele existe e não pode somar o mesmo dano duas vezes.
	player.damage_received.emit(4)
	get_root().get_node("GameState").progression_event.emit(&"collectible_found", {"item": "contract_relic"})
	player.died.emit()
	_expect(telemetry.flush() == OK, "flush atômico da sessão falhou")
	var latest_path: String = telemetry.output_dir.path_join("latest-session.json")
	var latest: Variant = AtomicJsonStore.read_dictionary(latest_path)
	_expect(latest is Dictionary and int(latest.schema) == 4, "telemetria não usa schema de decisão, causalidade e frame pacing atual")
	_expect(latest is Dictionary and (latest.route_samples as Array).size() == 2, "rota não preserva amostras espaciais")
	_expect(latest is Dictionary and float(latest.distance_travelled) >= 32.0, "distância percorrida não foi acumulada")
	_expect(latest is Dictionary and int(latest.damage_taken) == 4 and int(latest.deaths) == 1, "dano/morte não chegaram ao relatório")
	_expect(latest is Dictionary and int(latest.hesitations) == 1, "hesitação válida não foi registrada")
	_expect(latest is Dictionary and float(latest.room_time_seconds.contract_room) >= 0.4, "tempo por sala não foi acumulado")
	_expect(latest is Dictionary and int(latest.damage_by_attack.herald_cleave) == 4, "causa do dano não foi preservada")
	_expect(latest is Dictionary and int(latest.deaths_by_room.contract_room) == 1, "morte não foi atribuída à sala")
	_expect(latest is Dictionary and int(latest.action_counts.attack_heavy) == 1 and int(latest.action_counts.attack_hit) == 1, "intenção e conexão do ataque não podem ser comparadas")
	_expect(latest is Dictionary and int(latest.echo_uses["Ordem"]) == 1 and int(latest.echo_hits["Ordem"]) == 1, "uso e acerto do Eco não podem ser comparados")
	_expect(
		latest is Dictionary
		and int(latest.performance.observed_frames) == automatic_frames_before + 5
		and int(latest.performance.frames_over_20_ms) == 3
		and int(latest.performance.frames_over_33_3_ms) == 2
		and int(latest.performance.frames_over_50_ms) == 1
		and int(latest.performance.interruptions_over_250_ms) == 1
		and is_equal_approx(float(latest.performance.worst_frame_ms), 60.0),
		"frame pacing agregado perdeu contagem, limiares ou separação de suspensão"
	)
	var has_detailed_damage := false
	if latest is Dictionary:
		for event in latest.events:
			if event.type == "damage" and event.attack == "herald_cleave" and event.source == "last_herald":
				has_detailed_damage = true
				break
	_expect(has_detailed_damage, "evento de dano não explica golpe e fonte")
	_expect(
		latest is Dictionary and (latest.events as Array).any(func(event): return event.type == "collectible_found" and event.item == "contract_relic"),
		"progressão não chegou à sessão"
	)
	var runtime_keys: Array = (latest.runtime as Dictionary).keys() if latest is Dictionary else []
	_expect(
		runtime_keys.size() == 4 and runtime_keys.all(func(key): return key in ["godot", "os", "renderer", "viewport"]),
		"runtime incluiu identificador pessoal ou campo não aprovado"
	)
	var runner_source := FileAccess.get_file_as_string("res://godot/tests/capture_runner.gd")
	_expect(runner_source.contains("extends SceneTree"), "runner de captura deixou de ser executável pela CLI")
	_expect(runner_source.contains("res://godot/tests/"), "runner de captura deixou de limitar drivers à suíte de QA")
	_expect(runner_source.contains("--set="), "runner de captura perdeu configuração reproduzível de propriedades exportadas")
	var validator_source := FileAccess.get_file_as_string("res://tools/validar_godot.ps1")
	_expect(
		validator_source.contains("echoes-validation-") and validator_source.contains("$env:APPDATA = $appDataValidacao"),
		"gate automatizado voltou a compartilhar save/telemetria com o jogador"
	)
	for capture_script in [
		"res://godot/tests/visual_capture_driver.gd",
		"res://godot/tests/capture_expanded_rooms.gd",
		"res://godot/tests/capture_herald.gd",
		"res://godot/tests/capture_player_combat.gd",
		"res://godot/tests/capture_player_air_suite.gd",
		"res://godot/tests/capture_vessel_new_content.gd",
	]:
		var capture_source := FileAccess.get_file_as_string(capture_script)
		_expect(
			capture_source.contains("capture_runtime_guard.gd")
			and capture_source.contains("if not CaptureGuard.isolate(get_tree())"),
			"driver visual não isola save/telemetria: %s" % capture_script
		)
	var archived_path: String = telemetry.output_dir.path_join(telemetry.session_file_name)
	_expect(FileAccess.file_exists(archived_path), "sessão individual foi sobrescrita em vez de arquivada")
	var previous_text := FileAccess.get_file_as_string(latest_path)
	var previous_file_name: String = str(telemetry.session_file_name)
	telemetry.reset_session()
	_expect(telemetry.session_file_name != previous_file_name, "duas rodadas no mesmo instante reutilizam o arquivo")
	_expect(telemetry.flush() == OK, "sessão vazia deveria ser ignorada sem erro")
	_expect(FileAccess.get_file_as_string(latest_path) == previous_text, "boot/menu vazio apagou a última sessão útil")
	telemetry.enabled = false
	player.free()
	telemetry.free()
	_cleanup_output("user://playtests-contract")
	if failures.is_empty():
		print("PASS playtest_telemetry_test: rota, causalidade, desempenho, isolamento, privacidade e arquivo protegidos")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL playtest_telemetry_test: %s" % failure)
	quit(1)

func _cleanup_output(path: String) -> void:
	var absolute := ProjectSettings.globalize_path(path)
	var directory := DirAccess.open(path)
	if directory == null:
		return
	for file_name in directory.get_files():
		DirAccess.remove_absolute(absolute.path_join(file_name))
	DirAccess.remove_absolute(absolute)
