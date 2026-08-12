extends SceneTree

const Resources := preload("res://godot/scripts/player/player_resources.gd")
const Movement := preload("res://godot/scripts/player/player_movement_model.gd")
const Abilities := preload("res://godot/scripts/player/player_ability_rules.gd")
const Presentation := preload("res://godot/scripts/player/player_presentation_clock.gd")
const AudioRouter := preload("res://godot/scripts/player/player_audio_router.gd")
const PlayerScene := preload("res://godot/scenes/player.tscn")

var failures: Array[String] = []

func _initialize() -> void:
	_test_resources()
	_test_movement()
	_test_abilities()
	_test_presentation()
	_test_audio_events()
	_test_scene_composition()
	if failures.is_empty():
		print("PASS player_components_test: recursos, movimento, habilidades e apresentação")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL player_components_test: %s" % failure)
	quit(1)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _test_resources() -> void:
	var model = Resources.new()
	_expect(model.spend(5.0) and model.energy == 15.0, "gasto de Vigor não é atômico")
	_expect(not model.spend(99.0) and model.energy == 15.0, "custo inválido alterou Vigor")
	_expect(model.receive_damage(4) and model.health == 26, "dano válido não reduziu Essência")
	model.invulnerability = 0.5
	_expect(not model.receive_damage(4) and model.health == 26, "imunidade não bloqueou dano")
	model.restore_full(1.0)
	_expect(model.health == 30 and model.energy == 20.0 and not model.is_dead, "respawn não restaurou recursos")
	model.free()

func _test_movement() -> void:
	var model = Movement.new()
	_expect(model.vertical_acceleration(-100.0, true, false) == model.gravity, "hold não preserva gravidade de subida")
	_expect(model.vertical_acceleration(-100.0, false, false) == model.fall_gravity, "soltar não encurta pulo")
	_expect(model.vertical_acceleration(100.0, true, false) == model.fall_gravity, "queda usa gravidade de subida")
	_expect(model.vertical_acceleration(100.0, true, true) == 0.0, "piso ainda aplica gravidade")
	model.free()

func _test_abilities() -> void:
	var rules = Abilities.new()
	_expect(rules.verb_for("Ordem") == "romper", "Ordem perdeu verbo")
	_expect(rules.verb_for("Memória") == "marcar", "Memória perdeu verbo")
	_expect(rules.verb_for("Liberdade") == "atravessar", "Liberdade perdeu verbo")
	_expect(rules.normalized_echo("inexistente") == "Ordem", "fallback de Eco não é determinístico")
	rules.free()

func _test_presentation() -> void:
	var clock = Presentation.new()
	_expect(clock.loop_index(1.1, 1.0, 4) == 0, "animação cíclica não reinicia")
	_expect(clock.one_shot_index(5.0, 1.0, 4) == 3, "animação única não segura quadro final")
	clock.free()

func _test_audio_events() -> void:
	var router = AudioRouter.new()
	_expect(router.is_footstep_frame(&"walk", 1, true, 120.0), "primeiro contato da caminhada não aciona passo")
	_expect(router.is_footstep_frame(&"walk", 4, true, -120.0), "segundo contato da caminhada não aciona passo")
	_expect(not router.is_footstep_frame(&"walk", 2, true, 120.0), "quadro sem contato aciona passo")
	_expect(not router.is_footstep_frame(&"walk", 1, false, 120.0), "Vaso no ar produz passo")
	_expect(not router.is_footstep_frame(&"idle", 1, true, 120.0), "idle produz passo por compartilhar índice")
	router.free()

func _test_scene_composition() -> void:
	var player := PlayerScene.instantiate()
	for component_name in [
		"PlayerVitals", "MovementController", "CombatController",
		"AbilityController", "AnimationPresenter", "PlayerAudio",
	]:
		_expect(player.has_node("Components/" + component_name), "Vaso sem componente real: %s" % component_name)
	for socket_name in ["BodyCenter", "WeaponArc", "Feet", "EchoCore"]:
		_expect(player.has_node("VFXSockets/" + socket_name), "Vaso sem socket de apresentação: %s" % socket_name)
	var source := FileAccess.get_file_as_string("res://godot/scripts/player.gd")
	for forbidden_constructor in [
		"PlayerResourcesScript.new", "PlayerMovementModelScript.new",
		"PlayerCombatIntentScript.new", "PlayerAbilityRulesScript.new",
		"PlayerPresentationClockScript.new", "PlayerAudioRouterScript.new",
	]:
		_expect(not source.contains(forbidden_constructor), "facade ainda constrói helper órfão: %s" % forbidden_constructor)
	player.free()
