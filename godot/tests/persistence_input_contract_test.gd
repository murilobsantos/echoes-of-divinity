extends SceneTree

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _run() -> void:
	_test_profile_migration()
	_test_atomic_save_recovery()
	await _test_input_idempotency()
	if failures.is_empty():
		print("PASS persistence_input_contract_test: save defensivo e bindings idempotentes")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL persistence_input_contract_test: %s" % failure)
	quit(1)

func _test_profile_migration() -> void:
	var state: Node = load("res://godot/scripts/game_state.gd").new()
	state.persistence_enabled = false
	var progression_events: Array[String] = []
	state.progression_event.connect(func(event_name: StringName, _data: Dictionary): progression_events.append(String(event_name)))
	var migrated: Dictionary = state._migrate_profile({
		"version": state.SAVE_VERSION,
		"echo": "eco_inexistente",
		"checkpoint_scene": "res://arquivo_ausente.tscn",
		"checkpoint_position": [INF, 20.0],
		"defeated_bosses": ["last_herald", "last_herald", 42, ""],
		"collectibles": "não é uma lista",
		"fragments": -50,
		"archive_decision": "repetir recompensa",
	})
	_expect(migrated.echo == "Nenhum", "Eco inválido sobreviveu à migração")
	_expect(migrated.checkpoint_scene == state.DEFAULT_CHECKPOINT_SCENE, "cena inválida sobreviveu à migração")
	_expect(migrated.checkpoint_position == [130.0, 298.0], "posição não finita sobreviveu à migração")
	_expect(migrated.defeated_bosses == ["last_herald"], "IDs não foram filtrados e deduplicados")
	_expect(migrated.collectibles.is_empty(), "colecionáveis malformados sobreviveram")
	_expect(migrated.fragments == 0, "saldo negativo sobreviveu")
	_expect(migrated.archive_decision == "", "decisão inválida sobreviveu")
	_expect(migrated.upgrades == {"essence": 0, "vigor": 0, "echo": 0}, "upgrades ausentes não receberam padrão")
	_expect(migrated.owned_relics.is_empty(), "save antigo inventou relíquias")
	# Aterramento de checkpoints legados: testado direto na função, não via
	# migração de save antigo — saves pré-reescrita (versão < 7) migram para
	# perfil novo por decisão de design (ver abaixo), então a normalização
	# só é alcançável por saves da versão atual com posição legada.
	_expect(state._normalize_legacy_checkpoint("res://godot/scenes/vertical_slice.tscn", Vector2(130.0, 240.0)) == Vector2(130.0, 298.0), "aterramento da Câmara não desce a queda inicial para o piso")
	_expect(state._normalize_legacy_checkpoint("res://godot/scenes/memory_archive.tscn", Vector2(620.0, 120.0)) == Vector2(555.0, 58.0), "aterramento do Arquivo não leva o retorno antigo à plataforma superior")
	_expect(state._normalize_legacy_checkpoint("res://godot/scenes/world/broken_agora.tscn", Vector2(112.0, 296.0)) == Vector2(112.0, 304.0), "aterramento das salas modulares não desce a queda para o piso")
	# Save pré-reescrita (v5) migra para perfil novo, não remendado: a demo
	# começa do zero, na Entrada, sem Eco (decisão de 2026-12-09; Bíblia
	# §9.2). O checkpoint antigo é descartado, não aterrado.
	var old_save: Dictionary = state._migrate_profile({
		"version": 5,
		"echo": "Memória",
		"checkpoint_scene": "res://godot/scenes/memory_archive.tscn",
		"checkpoint_position": [620.0, 120.0],
		"defeated_bosses": ["last_herald"],
	})
	_expect(old_save.version == state.SAVE_VERSION, "save antigo não recebeu a versão atual")
	_expect(old_save.echo == "Nenhum", "save pré-reescrita manteve Eco antigo")
	_expect(old_save.checkpoint_scene == state.DEFAULT_CHECKPOINT_SCENE, "save pré-reescrita manteve cena antiga")
	_expect(old_save.checkpoint_position == [130.0, 298.0], "save pré-reescrita manteve checkpoint antigo")
	_expect(old_save.defeated_bosses.is_empty(), "save pré-reescrita manteve chefes derrotados")
	state.profile.checkpoint_scene = "res://arquivo_ausente.tscn"
	_expect(state.get_checkpoint_scene() == state.DEFAULT_CHECKPOINT_SCENE, "retorno de morte aceita cena de checkpoint ausente")
	state.profile.checkpoint_scene = "res://godot/scenes/gardens_dead.tscn"
	_expect(state.get_checkpoint_scene() == "res://godot/scenes/gardens_dead.tscn", "retorno de morte ignora checkpoint válido")
	state.profile.fragments = 60
	state.set_echo("Ordem")
	state.set_checkpoint("res://godot/scenes/vertical_slice.tscn", Vector2(130.0, 298.0))
	_expect(state.collect("contract_collectible"), "colecionável válido não foi persistido")
	_expect(state.commit_archive_decision("absorver", 3), "decisão válida não foi persistida")
	state.mark_boss_defeated("contract_boss")
	_expect(state.purchase_upgrade("essence"), "compra válida de Essência falhou")
	_expect(state.profile.upgrades.essence == 1 and state.profile.fragments == 55, "upgrade não debitou saldo/rank atomicamente")
	_expect(state.purchase_relic("prometheus_heart"), "relíquia ativa não pôde ser adquirida")
	_expect(state.has_relic_equipped("prometheus_heart"), "relíquia ativa comprada não foi equipada")
	_expect(not state.purchase_relic("prometheus_heart"), "relíquia duplicada foi cobrada")
	for required_event in ["echo_selected", "checkpoint_saved", "collectible_found", "archive_decision", "boss_defeated", "upgrade_purchased", "relic_purchased"]:
		_expect(progression_events.has(required_event), "GameState não publicou fato de progressão: %s" % required_event)
	state.free()

func _test_atomic_save_recovery() -> void:
	var state: Node = load("res://godot/scripts/game_state.gd").new()
	var main_path := "user://eod_atomic_contract.json"
	var temp_path := "user://eod_atomic_contract.pending.json"
	var backup_path := "user://eod_atomic_contract.backup.json"
	for path in [main_path, temp_path, backup_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var first := JSON.stringify({"version": state.SAVE_VERSION, "fragments": 7})
	var second := JSON.stringify({"version": state.SAVE_VERSION, "fragments": 13})
	_expect(state._write_profile_transaction(first, main_path, temp_path, backup_path) == OK, "primeira promoção atômica falhou")
	_expect(state._write_profile_transaction(second, main_path, temp_path, backup_path) == OK, "segunda promoção atômica falhou")
	var current: Variant = state._read_profile_dictionary(main_path)
	var previous: Variant = state._read_profile_dictionary(backup_path)
	_expect(current is Dictionary and int(current.fragments) == 13, "save novo não se tornou canônico")
	_expect(previous is Dictionary and int(previous.fragments) == 7, "transação não preservou a última versão válida")
	var corrupt := FileAccess.open(main_path, FileAccess.WRITE)
	corrupt.store_string("{perfil interrompido")
	corrupt.close()
	_expect(state._read_profile_dictionary(main_path) == null, "JSON truncado foi aceito como save")
	var recovered: Variant = state._read_profile_dictionary(backup_path)
	_expect(recovered is Dictionary and int(recovered.fragments) == 7, "backup não sobreviveu à corrupção do principal")
	for path in [main_path, temp_path, backup_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	state.free()

func _test_input_idempotency() -> void:
	var input_script: GDScript = load("res://godot/scripts/input_manager.gd")
	var first: Node = input_script.new()
	get_root().add_child(first)
	await process_frame
	var count_before := InputMap.action_get_events("eod_attack").size()
	var second: Node = input_script.new()
	get_root().add_child(second)
	await process_frame
	var count_after := InputMap.action_get_events("eod_attack").size()
	_expect(count_before == count_after, "reinicializar EodInput duplicou eventos")
	var manifestation_events := InputMap.action_get_events("eod_divine_manifestation")
	_expect(
		manifestation_events.any(func(event): return event is InputEventKey and event.keycode == KEY_T),
		"Manifestação não preserva a entrada T"
	)
	_expect(
		manifestation_events.any(func(event): return event is InputEventJoypadButton and event.button_index == JOY_BUTTON_RIGHT_STICK),
		"Manifestação não preserva a entrada R3"
	)
	_expect(not InputMap.has_action("eod_ultimate_prototype"), "ação legada de protótipo continua registrada")
	first.queue_free()
	second.queue_free()
