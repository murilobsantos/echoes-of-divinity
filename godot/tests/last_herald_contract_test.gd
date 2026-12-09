extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
	else:
		failures += 1
		push_error("FAIL: " + message)

func _run() -> void:
	var player := CharacterBody2D.new()
	player.add_to_group("player")
	root.add_child(player)
	player.global_position = Vector2(120.0, 0.0)
	var boss: LastHerald = load("res://godot/scenes/actors/last_herald.tscn").instantiate()
	root.add_child(boss)
	boss.global_position = Vector2.ZERO
	await process_frame
	_expect(
		boss.ANIMATION_ROOT == "res://assets/sprites/last_herald_rework",
		"runtime usa o novo Arauto de mármore e Eco"
	)
	for animation_name in ["idle", "walk", "cleave", "charge", "rupture", "hurt", "death", "enter", "roar", "death_kneel", "idle_p2", "walk_p2", "cleave_p2", "charge_p2", "rupture_p2", "hurt_p2"]:
		var sequence: Array = boss._animations.get(animation_name, [])
		_expect(not sequence.is_empty(), "%s possui uma sequência visual completa" % animation_name)
		_expect(
			sequence.all(func(texture): return texture.get_size() == Vector2(128.0, 128.0)),
			"%s preserva o contrato de pivô 128 x 128" % animation_name
		)
	_expect(boss._animations["hurt"].size() == 4, "hurt usa quatro reações corporais dedicadas")
	_expect(boss._animations["death"].size() == 4, "death usa quatro poses dedicadas de colapso")
	_expect(boss._animations["death_kneel"].size() == 4, "death_kneel usa quatro poses da derrota canônica (ajoelhar, sem colapso)")
	_expect(boss._animations["enter"].size() == 5, "enter usa cinco poses de ajoelhado a erguido")
	for reaction_name in ["hurt", "death"]:
		var used_rects: Array[Rect2i] = []
		for texture in boss._animations[reaction_name]:
			var used_rect: Rect2i = texture.get_image().get_used_rect()
			used_rects.append(used_rect)
			_expect(used_rect.has_area() and used_rect.position.x > 0 and used_rect.end.x < 128, "quadro de %s permanece dentro de um canvas limpo" % reaction_name)
		_expect(used_rects.duplicate().all(func(rect): return rect.has_area()), "todas as reações de %s contêm uma pose corporal legível" % reaction_name)

	# A repetição de Memória que vence durante a cartela de fase não desaparece e
	# tampouco anuncia dano inexistente. Ela espera a armadura voltar a aceitar
	# contato e então resolve exatamente uma vez.
	var memory_boss: LastHerald = load("res://godot/scenes/actors/last_herald.tscn").instantiate()
	root.add_child(memory_boss)
	await process_frame
	memory_boss.awaken()
	var memory_repeats: Array[int] = []
	memory_boss.memory_repeated.connect(func(amount: int): memory_repeats.append(amount))
	_expect(memory_boss.apply_memory_mark(2, 1.0, 0.12), "Memória marca o Arauto antes da transição")
	_expect(memory_boss.take_hit(1.0, 15), "golpe de limiar inicia a segunda fase")
	memory_boss.advance_combat(0.13)
	_expect(
		memory_boss.state == memory_boss.State.PHASE_TRANSITION
		and memory_boss.health == 15
		and memory_boss.memory_repeat_damage == 2
		and memory_repeats.is_empty(),
		"repetição de Memória permanece pendente e silenciosa durante a transição do Arauto"
	)
	memory_boss.complete_phase_transition()
	memory_boss.advance_combat(memory_boss.MEMORY_RETRY_INTERVAL)
	_expect(
		memory_boss.health == 13
		and memory_boss.memory_repeat_damage == 0
		and memory_repeats == [2],
		"Arauto recebe uma única repetição de Memória após a cartela"
	)
	memory_boss.queue_free()
	await process_frame

	var telegraphs: Array[String] = []
	var executions: Array[String] = []
	var contacts: Array[String] = []
	boss.attack_telegraphed.connect(func(mode: String): telegraphs.append(mode))
	boss.attack_executed.connect(func(mode: String): executions.append(mode))
	boss.attack_connected.connect(func(mode: String, _target: Node2D, _damage: int): contacts.append(mode))
	var attack_phases: Array[StringName] = []
	boss.attack_phase_entered.connect(func(_mode: String, phase: StringName): attack_phases.append(phase))
	boss.awaken()
	boss._begin_attack("cleave")
	_expect(telegraphs.back() == "cleave", "cleave anuncia uma preparação única e legível")
	_expect(attack_phases.back() == &"startup", "cleave publica seu evento de preparação")
	_expect(boss._telegraph.polygon.size() >= 8 and boss._telegraph_outline.visible, "cleave usa uma varredura moldada com contorno legível")
	boss._physics_process(0.57)
	_expect(executions.back() == "cleave", "cleave executa somente após a preparação")
	_expect(contacts.is_empty(), "execução de cleave sem alvo não publica contato falso")
	_expect(attack_phases.back() == &"active", "cleave publica seu evento ativo")
	_expect(boss.attack_hitbox.monitoring, "cleave abre uma janela física de dano")
	var cleave_vfx := boss.get_node_or_null("AttackVFX_Cleave") as Sprite2D
	_expect(cleave_vfx != null and cleave_vfx.texture.resource_path == "res://assets/vfx/ritual-cleave.png", "cleave confirma o quadro ativo com VFX pixelado autoral")
	boss.attack_timeline.elapsed = boss.CLEAVE_STARTUP + boss.CLEAVE_ACTIVE * 0.78
	boss._update_sprite()
	_expect(boss.sprite.texture == boss._animations["cleave"][4], "a pose de impacto de cleave permanece dentro da janela física ativa")
	boss._begin_attack("charge")
	_expect(telegraphs.back() == "charge", "charge anuncia uma preparação única e legível")
	boss._physics_process(0.73)
	_expect(executions.back() == "charge" and absf(boss.velocity.x) > 200.0, "charge se compromete com movimento visível")
	var charge_vfx := boss.get_node_or_null("AttackVFX_Charge") as Sprite2D
	_expect(charge_vfx != null and charge_vfx.flip_h == (boss.facing < 0.0), "o rastro de charge acompanha a direção comprometida")
	boss._begin_attack("rupture")
	_expect(telegraphs.back() == "rupture", "rupture anuncia uma preparação única e legível")
	boss._physics_process(0.89)
	_expect(executions.back() == "rupture" and boss.attack_hitbox.scale.x > 2.0, "rupture corresponde à sinalização ampla no piso")
	var rupture_vfx := boss.get_node_or_null("AttackVFX_Rupture") as Sprite2D
	_expect(rupture_vfx != null and rupture_vfx.scale.x > rupture_vfx.scale.y, "o sigilo de rupture reforça a janela física ampla no piso")
	boss.attack_hitbox.connected.emit(player, 5)
	_expect(contacts == ["rupture"], "contato aceito do Arauto publica o golpe ativo uma única vez")
	boss.attack_timeline.elapsed = boss.RUPTURE_STARTUP + boss.RUPTURE_ACTIVE * 0.75
	boss._update_sprite()
	_expect(boss.sprite.texture == boss._animations["rupture"][5], "a manifestação de rupture culmina durante sua janela física")

	# Dano suficiente durante compromisso ofensivo não cancela o telegraph, mas
	# também não desaparece: o stagger é pago assim que a recovery termina.
	boss._begin_attack("cleave")
	boss.take_hit(1.0, boss.STAGGER_THRESHOLD)
	_expect(boss.state == boss.State.CLEAVE and boss._stagger_pending, "o chefe preserva o ataque comprometido e agenda o stagger conquistado")
	boss._process_attack(boss.attack_timeline.total_duration() + 0.01)
	_expect(boss.state == boss.State.STAGGER and not boss._stagger_pending, "o stagger agendado abre a janela de punição após a recuperação")
	boss.complete_phase_transition()
	_expect(boss.max_health == 30, "a vida do chefe sustenta o encontro de três verbos")
	var counters: Array[String] = []
	boss.echo_counter_prepared.connect(func(echo_name: String): counters.append(echo_name))
	boss.phase_two = true
	boss._enter_state(boss.State.NEUTRAL)
	boss.decision_cooldown = 0.0
	boss.react_to_echo("Memória")
	_expect(counters.back() == "Memória", "a segunda fase lê o Eco selecionado")
	boss._process_neutral(0.01)
	_expect(boss.attack_mode == "cleave" and boss._queued_followup == "rupture", "Memória recombina cleave em rupture")
	boss._process_attack(boss.attack_timeline.total_duration() + 0.01)
	_expect(boss.attack_mode == "rupture" and boss._queued_followup.is_empty(), "a continuação da segunda fase substitui um simples aumento de velocidade")
	var sanctuary_source := FileAccess.get_file_as_string("res://godot/scripts/sanctuary_final.gd")
	_expect(sanctuary_source.contains("return_to_checkpoint()"), "a morte reinicia a tentativa completa em vez de preservar atrito")
	_expect(sanctuary_source.contains("camera.set_combat_focus(boss)"), "o despertar do Arauto não ativa enquadramento de duelo")
	var sanctuary := (load("res://godot/scenes/sanctuary_final.tscn") as PackedScene).instantiate()
	_expect(sanctuary.has_node("World/ArenaBounds/Left/CollisionShape2D"), "a arena possui limite físico esquerdo")
	_expect(sanctuary.has_node("World/ArenaBounds/Right/CollisionShape2D"), "a arena possui limite físico direito")
	var left_wall := sanctuary.get_node("World/ArenaBounds/Left") as StaticBody2D
	var right_wall := sanctuary.get_node("World/ArenaBounds/Right") as StaticBody2D
	_expect(left_wall.position.x <= 0.0 and right_wall.position.x >= 1280.0, "os limites da arena protegem o piso pintado sem criar parede interna")
	root.add_child(sanctuary)
	await process_frame
	var sanctuary_boss: LastHerald = sanctuary.get_node("World/LastHerald")
	var sanctuary_player = sanctuary.get_node("World/Player")
	var sanctuary_hud: GameHud = sanctuary.get_node("CanvasLayer/GameHUD")
	var sanctuary_camera: CameraDirector = sanctuary_player.get_node("Camera2D")
	var player_hud_panel := sanctuary.get_node("CanvasLayer/GameHUD/Top") as Control
	var boss_health_trail := sanctuary.get_node("CanvasLayer/BossHUD/HealthTrail") as Control
	_expect(
		boss_health_trail.position.x >= player_hud_panel.position.x + player_hud_panel.size.x + 8.0
		and boss_health_trail.position.x + boss_health_trail.size.x <= 610.0,
		"HUD do Arauto preserva corredor visual entre vida do Vaso e barra do chefe"
	)
	sanctuary_player.global_position = Vector2(570.0, 298.0)
	sanctuary_camera.set_combat_focus(sanctuary_boss)
	sanctuary_camera._process(1.0)
	var duel_center_x: float = sanctuary_player.global_position.x + sanctuary_camera.offset.x
	_expect(
		absf(sanctuary_player.global_position.x - duel_center_x) <= 256.0
		and absf(sanctuary_boss.global_position.x - duel_center_x) <= 256.0
		and sanctuary_camera.offset.x > sanctuary_camera.look_ahead_distance,
		"enquadramento do duelo não mantém Vaso e Arauto dentro da margem de silhueta"
	)
	sanctuary_camera._impact_remaining = 0.0
	sanctuary_player.damage_received.emit(4)
	_expect(sanctuary_camera._impact_remaining > 0.0, "dano real no Santuário aciona reação de câmera")
	sanctuary_boss._enter_state(sanctuary_boss.State.PHASE_TRANSITION)
	await sanctuary._on_phase_changed(2)
	# `physics_frame` é emitido antes de os nós processarem o frame. Um intervalo
	# curto prova que o facade realmente consome o desbloqueio, não apenas a flag.
	await create_timer(0.05).timeout
	var manifestation_glyph: String = get_root().get_node("Accessibility").binding_label(&"eod_divine_manifestation")
	_expect(sanctuary.has_node("World/PhaseTwoArenaFracture"), "a fase dois não altera fisicamente a arena em runtime")
	_expect(sanctuary_player.vessel_stage == 2, "a transição pública não entrega o Estágio 2 ao Vaso")
	_expect(sanctuary_player.divine_manifestation_enabled, "a transição pública não habilita a Manifestação Divina")
	_expect(
		not sanctuary_player.controls_locked
		and sanctuary_player.state != sanctuary_player.PlayerState.LOCKED,
		"a transição pública não devolve controle ao Vaso"
	)
	_expect(
		sanctuary_hud.prompt.text.contains(manifestation_glyph)
		and sanctuary_hud.prompt.text.contains("manifesta a Divindade"),
		"o Santuário não comunica a Manifestação com o glifo remapeado"
	)
	var accessibility = get_root().get_node("Accessibility")
	var original_shake: float = accessibility.shake_intensity
	accessibility.shake_intensity = 1.0
	sanctuary_camera._impact_remaining = 0.0
	sanctuary_player.energy = 20.0
	_expect(sanctuary_player.request_divine_manifestation(), "a Manifestação não ativa no fluxo público da fase dois")
	sanctuary_player._update_echo_cast_state(sanctuary_player.DIVINE_MANIFESTATION_HIT_TIME + 0.01)
	_expect(sanctuary_camera._impact_remaining > 0.0, "a Manifestação pública não dispara seu impacto de câmera")
	accessibility.shake_intensity = original_shake
	sanctuary.queue_free()
	await process_frame

	# A derrota mantém o corpo final em quadro para o encerramento. O contrato
	# impede que a gravidade continue depois de a colisão ser desarmada.
	boss.invulnerability_remaining = 0.0
	var defeat_position := boss.global_position
	boss.take_hit(1.0, boss.health)
	await process_frame
	_expect(
		boss.state == boss.State.DEFEATED
		and boss.is_defeated
		and not boss.attack_hitbox.monitoring
		and boss.get_node("CollisionShape2D").disabled
		and boss.collision_layer == 0,
		"a derrota do Arauto não desarma dano e bloqueio corporal"
	)
	await create_timer(boss.DEATH_DURATION * 0.78).timeout
	_expect(
		boss.global_position.is_equal_approx(defeat_position),
		"o Arauto atravessa o piso depois de perder a colisão"
	)
	_expect(
		boss.sprite.texture == boss._animations["death_kneel"][3],
		"a morte do Arauto não sustenta o quadro final ajoelhado"
	)
	_expect(
		boss.contact_shadow.scale.x < 0.8 and boss.contact_shadow.modulate.a < 0.8,
		"a sombra do Arauto conserva a postura larga após se ajoelhar"
	)

	print("Contrato do Último Arauto: ", "APROVADO" if failures == 0 else "REPROVADO")
	quit(0 if failures == 0 else 1)
