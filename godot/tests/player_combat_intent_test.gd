extends SceneTree

const PlayerCombatIntent := preload("res://godot/scripts/combat/player_combat_intent.gd")

var failures: Array[String] = []

func _initialize() -> void:
	_test_press_hold_branch()
	_test_release_preserves_basic()
	_test_short_combo_buffer()
	if failures.is_empty():
		print("PASS player_combat_intent_test: press imediato, hold e buffer curto")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL player_combat_intent_test: %s" % failure)
	quit(1)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _test_press_hold_branch() -> void:
	var intent = PlayerCombatIntent.new()
	intent.begin_primary()
	_expect(intent.charge_branch_open, "pressionamento não abriu ramificação de hold")
	_expect(not intent.advance(0.12, true), "carregado disparou antes do limiar")
	_expect(intent.advance(0.05, true), "hold não ramificou ao cruzar 160 ms")
	_expect(not intent.advance(0.4, true), "ramificação de carregado repetiu")
	intent.free()

func _test_release_preserves_basic() -> void:
	var intent = PlayerCombatIntent.new()
	intent.begin_primary()
	_expect(not intent.advance(0.08, true), "toque curto virou carregado")
	_expect(not intent.advance(0.01, false), "soltar disparou uma segunda ação")
	_expect(not intent.charge_branch_open, "soltar não encerrou ramificação de hold")
	intent.free()

func _test_short_combo_buffer() -> void:
	var intent = PlayerCombatIntent.new()
	intent.buffer_combo()
	intent.advance(0.10, false)
	_expect(intent.consume_combo_buffer(), "buffer válido não foi consumido")
	intent.buffer_combo()
	intent.advance(intent.combo_buffer_duration + 0.01, false)
	_expect(not intent.consume_combo_buffer(), "mash antigo sobreviveu à janela curta")
	intent.free()
