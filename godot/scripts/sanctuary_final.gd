extends Node2D

## Santuário do Último Arauto — arena do primeiro chefe da Catedral da Ordem.
##
## O Último Arauto (id estável "ultimo_arauto", cf. BossData) concede o Eco da
## Ordem ao ser derrotado. O ponto único de concessão do Eco é o fluxo desta
## sala: o chefe só emite o sinal `defeated`; _on_defeated marca a derrota e
## chama EchoManager.absorb_echo("Ordem") — nenhum outro lugar concede o Eco.
## Após a vitória, o portão da Ordem (leste) abre para o Limiar.
## O jogador chega aqui SEM Eco (a Entrada não concede Eco): a luta é vencível
## com o kit base — take_hit do chefe não exige Eco, a fase 2 é por HP e o
## contra-ataque de Eco do chefe só dispara se o jogador usar um Eco.

const LIMIAR_SCENE := "res://godot/scenes/freedom_threshold.tscn"
const ROOM_ID := "santuario"

@onready var player: CharacterBody2D = $World/Player
@onready var boss: LastHerald = $World/LastHerald
@onready var limiar_gate: Area2D = $World/LimiarGate
@onready var hud: GameHud = $CanvasLayer/GameHUD
@onready var boss_hud: Control = $CanvasLayer/BossHUD
@onready var health: ProgressBar = $CanvasLayer/BossHUD/Health
@onready var health_presenter: Node = $CanvasLayer/BossHealthPresenter
@onready var reveal: Control = $CanvasLayer/BossReveal
@onready var camera: CameraDirector = $World/Player/Camera2D
@onready var ambient: AudioStreamPlayer = $Audio/Ambient
@onready var theme: AudioStreamPlayer = $Audio/BossTheme
@onready var impact: AudioStreamPlayer = $Audio/Impact
@onready var swing: AudioStreamPlayer = $Audio/Swing
@onready var herald_hurt: AudioStreamPlayer = $Audio/HeraldHurt
@onready var herald_defeat: AudioStreamPlayer = $Audio/HeraldDefeat
@onready var game_state: Node = get_node("/root/GameState")
@onready var backdrop: Sprite2D = $Backdrop
@onready var rd_wall: Sprite2D = $RDWall
@onready var rupture_light: PointLight2D = $World/RuptureLight
@onready var echo_delivery: Node2D = $World/EchoDeliveryMotion
@onready var end_card: Control = $CanvasLayer/EndCard
@onready var end_return: Button = $CanvasLayer/EndCard/Panel/Content/Return

var started := false
var respawning := false
var attack_hints_seen := {}

func _ready() -> void:
	game_state.visit_room(ROOM_ID)
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 1280
	camera.limit_bottom = 360
	player.set_echo(str(game_state.profile.get("echo", "Nenhum")))
	hud.bind_player(player)
	hud.set_area("Santuário do Último Arauto")
	hud.set_prompt("O silêncio pesa. Avance quando estiver pronto.")
	player.global_position = game_state.get_checkpoint(scene_file_path, Vector2(150.0, 298.0))
	player.attack_connected.connect(func(_damage): camera.add_impact(4.0))
	player.echo_connected.connect(func(_echo, _damage): camera.add_impact(5.0))
	player.divine_manifestation_released.connect(func(_origin, _damage): camera.add_impact(9.0, 0.16))
	player.damage_received.connect(func(_amount): camera.add_impact(4.8, 0.1))
	player.landed.connect(func(_position, intensity): camera.add_impact(intensity))
	player.died.connect(_on_player_died)
	boss.health_changed.connect(_on_boss_health_changed)
	boss.damage_received.connect(_on_boss_damage_received)
	boss.phase_changed.connect(_on_phase_changed)
	boss.attack_telegraphed.connect(_on_boss_attack_telegraphed)
	boss.attack_phase_entered.connect(_on_boss_attack_phase_entered)
	boss.attack_executed.connect(_on_boss_attack_executed)
	boss.attack_connected.connect(_on_boss_attack_connected)
	boss.echo_counter_prepared.connect(_on_boss_echo_counter_prepared)
	boss.defeated.connect(_on_defeated)
	limiar_gate.body_entered.connect(_on_limiar_gate_entered)
	end_return.pressed.connect(_on_end_card_continue)
	_spawn_arena_ambience()
	if game_state.is_boss_defeated("ultimo_arauto"):
		boss.disable_from_save()
		_unlock_limiar_gate()
		_apply_post_boss_altar()
		hud.set_prompt("A prisão do Arauto se calou. O portão da Ordem está aberto a leste.")
	else:
		if DisplayServer.get_name() != "headless":
			ambient.play()

func _exit_tree() -> void:
	for audio_player in [ambient, theme, impact, swing, herald_hurt, herald_defeat]:
		audio_player.stop()
		audio_player.stream = null

func _play_impact() -> void:
	if DisplayServer.get_name() != "headless":
		impact.play()

func _play_swing(pitch: float = 1.0) -> void:
	if DisplayServer.get_name() == "headless":
		return
	swing.pitch_scale = pitch
	swing.play()

func _process(_delta: float) -> void:
	# Rede de segurança contra quedas para fora da sala (mesmo padrão da
	# Entrada, fix 3a6bf5b): as paredes da arena (ArenaBounds) fecham as
	# bordas, mas se o receptáculo passar de y 420 ele volta ao checkpoint
	# em vez de cair para sempre fora da tela.
	if not respawning and player.global_position.y > 420.0:
		_on_player_died()
		return
	if not started and player.global_position.x >= 520.0:
		start_encounter()

func start_encounter() -> void:
	started = true
	camera.set_combat_focus(boss)
	player.controls_locked = true
	reveal.visible = true
	reveal.modulate.a = 1.0
	ambient.volume_db = -35.0
	# A entrada do chefe tem luz própria (Fase 2): o dourado se concentra no
	# Arauto enquanto ele se ergue — a arena escurece ao redor e o ponto
	# focal é ele. Os quadros novos de entrada (ajoelhado → ergue-se) são de
	# outro agente e ancoram em $World/HeraldAwakenAnchor; esta luz não
	# depende deles. Ao fim da revelação a luz assenta num dourado contido.
	var focus_light := create_tween()
	focus_light.tween_property(rupture_light, "energy", 1.3, 1.15)
	await get_tree().create_timer(1.15).timeout
	boss.awaken()
	boss_hud.visible = true
	health_presenter.snap_to(boss.health, boss.maximum_health)
	if DisplayServer.get_name() != "headless":
		theme.play()
	var fade := create_tween()
	fade.tween_property(reveal, "modulate:a", 0.0, 0.7)
	await fade.finished
	reveal.visible = false
	var settle_light := create_tween()
	settle_light.tween_property(rupture_light, "energy", 0.7, 0.8)
	player.controls_locked = false
	hud.set_prompt("O Último Arauto · leia o golpe, recue, responda.")

func _on_boss_health_changed(current: int, maximum: int) -> void:
	health_presenter.set_vital(current, maximum)

func _on_boss_damage_received(amount: int, _direction: float) -> void:
	# O golpe do protagonista precisa deslocar a percepção da massa do chefe mesmo
	# quando não produz stagger completo.
	camera.add_impact(3.2 if amount <= 1 else 4.6, 0.08)
	if DisplayServer.get_name() != "headless":
		herald_hurt.pitch_scale = 0.92 + minf(float(amount), 5.0) * 0.025
		herald_hurt.play()

func _on_phase_changed(_phase: int) -> void:
	player.controls_locked = true
	_spawn_rupture_debris()
	_raise_phase_two_ruins()
	# Fase 2: o dourado do Arauto esquenta — o Avatar da Ordem carrega o Eco
	# à mostra. A luz do chefe sobe junto com a arena que reage.
	rupture_light.energy = 1.0
	if not get_node("/root/Accessibility").reduce_flashes:
		var arena_flash := create_tween()
		# CanvasModulate 0.58-0.67 na sala: os valores antigos de flash/assentamento
		# deixariam o fundo em ~0.22 liquido. Mesma leitura (clarão quente, depois
		# escuro), recalibrada para a nova base de luz.
		arena_flash.tween_property(backdrop, "modulate", Color(0.95, 0.85, 0.7, 0.98), 0.08)
		arena_flash.parallel().tween_property(rd_wall, "modulate", Color(0.95, 0.85, 0.7, 0.98), 0.08)
		arena_flash.tween_property(backdrop, "modulate", Color(0.78, 0.8, 0.86, 0.95), 0.48)
		arena_flash.parallel().tween_property(rd_wall, "modulate", Color(0.78, 0.8, 0.86, 0.95), 0.48)
	reveal.get_node("Title").text = "A PRISÃO SE ROMPE"
	reveal.get_node("Subtitle").text = "O ECO DEVORA O ARAUTO"
	reveal.visible = true
	reveal.modulate.a = 1.0
	camera.add_impact(7.0)
	await get_tree().create_timer(0.7).timeout
	player.set_vessel_stage(2)
	player.divine_manifestation_enabled = true
	boss.complete_phase_transition()
	var fade := create_tween()
	fade.tween_property(reveal, "modulate:a", 0.0, 0.5)
	await fade.finished
	reveal.visible = false
	player.controls_locked = false
	hud.set_prompt("STAGE 2 · {manifestation} manifesta a Divindade; o Arauto agora responde ao seu Eco.")

func _on_boss_echo_counter_prepared(echo_name: String) -> void:
	match echo_name:
		"Ordem": hud.set_prompt("O Arauto quebra o chão para negar sua Ordem.")
		"Memória": hud.set_prompt("O Arauto grava seu gesto e o devolve em sequência.")
		"Liberdade": hud.set_prompt("O Arauto abaixa o ombro e caça sua fuga.")

func _raise_phase_two_ruins() -> void:
	var fracture := Node2D.new()
	fracture.name = "PhaseTwoArenaFracture"
	$World.add_child(fracture)
	for data in [[315.0, 34.0], [1165.0, 42.0]]:
		var body := StaticBody2D.new()
		body.position = Vector2(float(data[0]), 310.0)
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(86.0, float(data[1]))
		collision.position.y = -float(data[1]) * 0.5
		collision.shape = shape
		body.add_child(collision)
		var rubble := Polygon2D.new()
		rubble.polygon = PackedVector2Array([
			Vector2(-43, 0), Vector2(-39, -float(data[1]) * 0.62),
			Vector2(-13, -float(data[1])), Vector2(8, -float(data[1]) * 0.72),
			Vector2(34, -float(data[1]) * 0.88), Vector2(43, 0),
		])
		rubble.color = Color(0.24, 0.22, 0.22, 1.0)
		body.add_child(rubble)
		fracture.add_child(body)
		body.scale = Vector2(1.0, 0.05)
		var rise := body.create_tween()
		rise.tween_property(body, "scale:y", 1.0, 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _on_boss_attack_telegraphed(mode: String) -> void:
	# A preparação é uma promessa legível: o jogador tem um instante para ler a
	# intenção antes de o peso do golpe tomar a arena.
	_play_swing(0.76 if mode == "rupture" else (0.84 if mode == "charge" else 0.94))
	if not attack_hints_seen.has(mode):
		attack_hints_seen[mode] = true
		match mode:
			"charge":
				hud.set_prompt("O Arauto baixa o ombro · atravesse ou salte a investida.")
			"rupture":
				hud.set_prompt("O mármore responde sob seus pés · salte.")
			_:
				hud.set_prompt("O Arauto puxa a lâmina para trás · recue e responda.")
	camera.add_impact(1.4, 0.06)

func _on_boss_attack_phase_entered(mode: String, phase: StringName) -> void:
	# O som de execução pertence ao primeiro frame ativo. O som grave do
	# telegraph continua antecipando intenção; esta segunda camada confirma que
	# a janela física realmente começou, sem inferência por timer da sala.
	if phase != &"active":
		return
	_play_swing(0.9 if mode == "rupture" else (0.98 if mode == "charge" else 1.08))

func _on_boss_attack_executed(mode: String) -> void:
	# O primeiro frame ativo move a arena, mas não finge contato com o protagonista. A
	# ruptura realmente golpeia o piso; corte e investida conservam apenas o peso
	# corporal, deixando o impacto forte para `attack_connected`.
	var strength := 2.8
	var debris := 4
	if mode == "charge":
		strength = 3.4
		debris = 7
	elif mode == "rupture":
		strength = 7.2
		debris = 14
		_play_impact()
	camera.add_impact(strength, 0.1 if mode != "rupture" else 0.14)
	_spawn_attack_dust(debris)

func _on_boss_attack_connected(_mode: String, _target: Node2D, _damage: int) -> void:
	_play_impact()

func _on_defeated(_actor: CharacterBody2D) -> void:
	# Guarda contra dupla concessão: o sinal `defeated` só deve produzir um
	# Eco, mesmo que dispare mais de uma vez ou a sala seja reentrada.
	if game_state.is_boss_defeated("ultimo_arauto"):
		return
	game_state.mark_boss_defeated("ultimo_arauto")
	_grant_order_echo()
	boss_hud.visible = false
	theme.stop()
	if DisplayServer.get_name() != "headless":
		herald_defeat.play()
	hud.set_prompt("O Arauto caiu. Você carrega o que restou.")
	camera.add_impact(7.0)
	player.controls_locked = true
	# A entrega do Eco tem luz própria (Fase 2): o ponto dourado se abre no
	# peito do Arauto — motes dourados sobem do lugar da entrega enquanto o
	# wisp (last_herald.gd) faz o ritual. A luz e os motes são da sala; o
	# ritual em si continua sendo do chefe.
	echo_delivery.visible = true
	var delivery_light := create_tween()
	delivery_light.tween_property(rupture_light, "energy", 1.8, 0.6)
	_unlock_limiar_gate()
	_apply_post_boss_altar()
	await get_tree().create_timer(1.45).timeout
	_show_end_card(true)

# Ponto único de concessão do Eco da Ordem (integração, adendo do
# coordenador): o chefe só emite o sinal `defeated`; quem concede o Eco é
# este fluxo — nem o chefe, nem a reentrada na sala, nem outro agente.
func _grant_order_echo() -> void:
	var echo_manager := get_node_or_null("/root/EchoManager")
	if echo_manager != null and echo_manager.has_method("absorb_echo"):
		echo_manager.call("absorb_echo", "Ordem")
		return
	# Fallback se o autoload não estiver registrado: persiste via GameState e
	# emite o mesmo evento, sem duplicar a concessão.
	game_state.set_echo("Ordem")
	game_state.progression_event.emit(GameState.EVENT_ECHO_ABSORBED, {"echo": "Ordem"})

func _unlock_limiar_gate() -> void:
	var seal := limiar_gate.get_node_or_null("Seal") as Polygon2D
	if seal != null:
		var fade := create_tween()
		fade.tween_property(seal, "modulate:a", 0.12, 0.6)

func _apply_post_boss_altar() -> void:
	# O altar do santuário acende dourado após o chefe (Bíblia Vol. IV,
	# Cap. 20: checkpoint → luz dourada / luz quente).
	var altar := get_node_or_null("World/ProgressionAltar") as Node2D
	if altar == null:
		return
	var light := altar.get_node_or_null("AltarLight") as PointLight2D
	if light != null:
		light.energy = 1.4

func _on_limiar_gate_entered(body: Node2D) -> void:
	if body != player:
		return
	if not game_state.is_boss_defeated("ultimo_arauto"):
		hud.set_prompt("O portão da Ordem só se abre para quem venceu o Arauto.")
		return
	game_state.set_checkpoint(LIMIAR_SCENE, Vector2(80.0, 298.0))
	game_state.transition_to("limiar", ROOM_ID, LIMIAR_SCENE)

func _on_end_card_continue() -> void:
	# O epílogo não encerra a demo no menu: atravessa para o Limiar, a sala
	# de contemplação pós-chefe. A saída para regiões futuras fica selada lá.
	game_state.transition_to("limiar", ROOM_ID, LIMIAR_SCENE)

func _show_end_card(with_focus: bool) -> void:
	_configure_epilogue()
	end_card.visible = true
	end_card.modulate.a = 0.0
	var fade := create_tween()
	fade.tween_property(end_card, "modulate:a", 1.0, 0.65)
	if with_focus:
		end_return.grab_focus()

func _configure_epilogue() -> void:
	var title := end_card.get_node("Panel/Content/Title") as Label
	var body := end_card.get_node("Panel/Content/Body") as Label
	var decision := str(game_state.profile.get("archive_decision", ""))
	var child_heard: bool = game_state.has_collectible("echo_child_reencounter")
	match decision:
		"absorver":
			title.text = "DUAS VOZES HERDAM O POSTO"
			body.text = "O Arauto caiu, mas o Eco absorvido responde de dentro.\n%s" % ("A Criança já havia reconhecido a segunda voz." if child_heard else "Ninguém avisou qual delas venceria.")
		"destruir":
			title.text = "O SILÊNCIO TEM ESTILHAÇOS"
			body.text = "O voto termina, mas o Scriptorium permanece quebrado.\n%s" % ("A Criança nomeou o som antes da batalha." if child_heard else "Você só agora escuta o que destruiu.")
		"ignorar":
			title.text = "A PORTA QUE NÃO FOI FORÇADA"
			body.text = "O Eco deixado no Scriptorium abre caminhos sem dono.\n%s" % ("A Criança esperou para ver esta escolha chegar." if child_heard else "A liberdade sobrevive sem testemunha.")
		_:
			title.text = "O POSTO ESTÁ VAZIO"
			body.text = "Ele não guardava um deus.\nGuardava o dever de continuar."

func _on_player_died() -> void:
	if respawning:
		return
	respawning = true
	# Uma tentativa de chefe é uma unidade reproduzível: vida, fase, sequência de
	# ataques e as ruínas erguidas precisam recomeçar juntas. Ressuscitar somente
	# o Player permitia vencer por atrito e deixava o Arauto atacando durante o
	# retorno. Recarregar a sala preserva o checkpoint no GameState e elimina todo
	# estado efêmero da tentativa.
	player.controls_locked = true
	await get_tree().create_timer(1.1).timeout
	game_state.return_to_checkpoint()

func _spawn_arena_ambience() -> void:
	# Poeira fria e cinza de pedra ocupam o vazio da arena sem roubar leitura do
	# protagonista ou do Arauto. A cena permanece viva mesmo durante a observação inicial.
	var ambience := Node2D.new()
	ambience.name = "ArenaAmbience"
	ambience.z_index = -2
	$World.add_child(ambience)
	for index in range(36):
		var mote := Polygon2D.new()
		var size := randf_range(0.45, 1.15)
		mote.polygon = PackedVector2Array([
			Vector2(-size, 0.0), Vector2(0.0, -size),
			Vector2(size, 0.0), Vector2(0.0, size),
		])
		mote.color = Color(0.66, 0.62, 0.53, randf_range(0.14, 0.35)) if index % 5 else Color(0.78, 0.57, 0.26, randf_range(0.10, 0.24))
		mote.position = Vector2(randf_range(28.0, 1252.0), randf_range(48.0, 292.0))
		ambience.add_child(mote)
		var drift := Vector2(randf_range(-46.0, 46.0), randf_range(-18.0, 12.0))
		var motion := create_tween().set_loops()
		motion.tween_property(mote, "position", mote.position + drift, randf_range(4.5, 8.5))
		motion.tween_property(mote, "position", mote.position, randf_range(4.5, 8.5))

func _spawn_rupture_debris() -> void:
	# A fase dois precisa alterar o espaço além da barra de vida: fragmentos da
	# prisão caem do Arauto e reforçam que sua armadura era uma contenção.
	for index in range(13):
		var shard := Polygon2D.new()
		var size := randf_range(1.5, 4.0)
		shard.polygon = PackedVector2Array([
			Vector2(-size, -size * 0.45), Vector2(size, -size * 0.2),
			Vector2(size * 0.35, size), Vector2(-size * 0.6, size * 0.35),
		])
		shard.color = Color(0.68, 0.57, 0.36, randf_range(0.62, 0.95)) if index % 3 else Color(0.49, 0.42, 0.5, 0.9)
		shard.global_position = boss.global_position + Vector2(randf_range(-38.0, 38.0), randf_range(-110.0, -34.0))
		shard.z_index = 4
		$World.add_child(shard)
		var fall := create_tween()
		fall.parallel().tween_property(shard, "position", shard.position + Vector2(randf_range(-64.0, 64.0), randf_range(80.0, 156.0)), randf_range(0.36, 0.68))
		fall.parallel().tween_property(shard, "rotation", randf_range(-2.4, 2.4), 0.5)
		fall.tween_property(shard, "modulate:a", 0.0, 0.24)
		fall.tween_callback(shard.queue_free)

func _spawn_attack_dust(amount: int) -> void:
	# Impacto físico de um corpo colossal: pedra e poeira viajam baixo, sem
	# substituir o feedback de colisão ou esconder a silhueta do jogador.
	for index in range(amount):
		var chip := Polygon2D.new()
		var size := randf_range(0.9, 2.8)
		chip.polygon = PackedVector2Array([
			Vector2(-size, 0.0), Vector2(0.0, -size * 0.55),
			Vector2(size, 0.0), Vector2(0.0, size * 0.42),
		])
		chip.color = Color(0.56, 0.52, 0.44, randf_range(0.42, 0.8))
		chip.global_position = boss.global_position + Vector2(randf_range(-54.0, 54.0), -5.0)
		chip.z_index = 2
		$World.add_child(chip)
		var burst := create_tween()
		burst.parallel().tween_property(chip, "position", chip.position + Vector2(randf_range(-72.0, 72.0), randf_range(-18.0, 10.0)), randf_range(0.2, 0.38))
		burst.parallel().tween_property(chip, "rotation", randf_range(-1.7, 1.7), 0.3)
		burst.tween_property(chip, "modulate:a", 0.0, 0.18)
		burst.tween_callback(chip.queue_free)
