extends SceneTree

const HudScene := preload("res://godot/scenes/ui/game_hud.tscn")
const PlayerScene := preload("res://godot/scenes/player.tscn")

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _run() -> void:
	var stage := Node2D.new()
	get_root().add_child(stage)
	var player = PlayerScene.instantiate()
	var hud = HudScene.instantiate()
	stage.add_child(player)
	stage.add_child(hud)
	await process_frame
	hud.bind_player(player)
	_expect(hud.get_node("Top").size.x <= 180.0 and hud.get_node("Top").size.y <= 58.0, "HUD de vitais ainda domina o enquadramento")
	var health := hud.get_node("Top/Health") as ProgressBar
	var health_trail := hud.get_node("Top/HealthTrail") as ProgressBar
	hud._on_vitals_changed(21, 30, 20, 20, "Nenhum")
	_expect(is_equal_approx(health.value, 21.0), "vida autoritativa não cai no frame do dano")
	_expect(is_equal_approx(health_trail.value, 30.0), "rastro de dano não preserva o valor anterior")
	await create_timer(0.58).timeout
	_expect(is_equal_approx(health_trail.value, 21.0), "rastro de dano não converge para a vida atual")
	hud._on_vitals_changed(27, 30, 20, 20, "Nenhum")
	_expect(is_equal_approx(health.value, 27.0) and is_equal_approx(health_trail.value, 27.0), "cura não sincroniza as duas camadas imediatamente")
	hud.set_area("Jardins Mortos")
	_expect(hud.area_reveal.visible and hud.area_label.text == "JARDINS MORTOS", "título de área não usa cartela temporária")
	hud.set_prompt("")
	_expect(not hud.get_node("Prompt").visible, "faixa vazia permanece na tela")
	hud.get_node("Prompt").modulate.a = 0.24
	hud.set_prompt("A raiz recorda seu nome.")
	_expect(hud.get_node("Prompt").visible and is_equal_approx(hud.get_node("Prompt").modulate.a, 1.0), "prompt novo herda fade interrompido")
	for actor_scene in [
		"res://godot/scenes/player.tscn",
		"res://godot/scenes/actors/hoplite.tscn",
		"res://godot/scenes/actors/marble_sentinel.tscn",
		"res://godot/scenes/actors/last_herald.tscn",
		"res://godot/scenes/actors/blind_oracle.tscn",
		"res://godot/scenes/actors/stele_bearer.tscn",
	]:
		var actor = (load(actor_scene) as PackedScene).instantiate()
		_expect(actor.has_node("ContactShadow"), "ator terrestre sem sombra de contato: %s" % actor_scene)
		actor.free()
	for bus_name in ["Music", "SFX", "Ambience", "UI"]:
		_expect(AudioServer.get_bus_index(bus_name) >= 0, "mix sem bus %s" % bus_name)
	for audio_path in ["stone-step-a.wav", "stone-step-b.wav", "echo-order.wav", "echo-memory.wav", "echo-freedom.wav", "wind-crypt-ambient.ogg", "archive-dark-ambient.ogg"]:
		_expect(ResourceLoader.exists("res://assets/audio/" + audio_path), "áudio runtime ausente: %s" % audio_path)
	var attack_swing := player.get_node_or_null("Audio/AttackSwing") as AudioStreamPlayer
	_expect(attack_swing != null and attack_swing.stream != null, "som da arma ainda depende da sala em vez do Vaso")
	if attack_swing != null:
		_expect(attack_swing.bus == &"SFX", "corte do Vaso está fora do bus SFX")
		player.audio_router.play_attack_swing(attack_swing, "heavy", 2)
		_expect(is_equal_approx(attack_swing.pitch_scale, 0.82), "carregado não comunica massa na assinatura sonora")
		player.audio_router.play_attack_swing(attack_swing, "air", 2)
		_expect(is_equal_approx(attack_swing.pitch_scale, 1.10), "execução aérea não possui leitura sonora própria")
		player.audio_router.play_attack_swing(attack_swing, "basic", 1)
		_expect(is_equal_approx(attack_swing.pitch_scale, 1.04), "progressão sonora do combo básico ausente")
	var combat_impact := player.get_node_or_null("Audio/CombatImpact") as AudioStreamPlayer
	var hurt_audio := player.get_node_or_null("Audio/Hurt") as AudioStreamPlayer
	_expect(combat_impact != null and combat_impact.stream != null, "contato ofensivo ainda depende da sala")
	_expect(hurt_audio != null and hurt_audio.stream != null, "reação de dano ainda depende da sala")
	if combat_impact != null:
		player.audio_router._last_contact_msec = -1000
		var first_contact: bool = player.audio_router.play_combat_impact(combat_impact, "weapon", 3)
		var duplicated_contact: bool = player.audio_router.play_combat_impact(combat_impact, "weapon", 3)
		_expect(first_contact and not duplicated_contact, "impacto de área reinicia o sample para cada corpo no mesmo tick")
		player.audio_router._last_contact_msec = -1000
		player.audio_router.play_combat_impact(combat_impact, "Divindade", 8)
		_expect(is_equal_approx(combat_impact.pitch_scale, 0.78), "Manifestação não comunica massa no contato")
	if hurt_audio != null:
		player.audio_router.play_hurt(hurt_audio, 4)
		_expect(is_equal_approx(hurt_audio.pitch_scale, 0.92), "dano recebido não varia com severidade")
	stage.queue_free()
	await process_frame
	if failures.is_empty():
		print("PASS presentation_audio_contract_test: HUD, grounding visual e mix")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL presentation_audio_contract_test: %s" % failure)
	quit(1)
