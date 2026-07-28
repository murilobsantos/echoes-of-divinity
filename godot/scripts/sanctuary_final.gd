extends Node2D

@onready var player: CharacterBody2D = $World/Player
@onready var boss: LastHerald = $World/LastHerald
@onready var hud: GameHud = $CanvasLayer/GameHUD
@onready var boss_hud: Control = $CanvasLayer/BossHUD
@onready var health: ProgressBar = $CanvasLayer/BossHUD/Health
@onready var reveal: Control = $CanvasLayer/BossReveal
@onready var camera: CameraDirector = $World/Player/Camera2D
@onready var ambient: AudioStreamPlayer = $Audio/Ambient
@onready var theme: AudioStreamPlayer = $Audio/BossTheme
@onready var impact: AudioStreamPlayer = $Audio/Impact
@onready var game_state: Node = get_node("/root/GameState")
@onready var backdrop: Sprite2D = $Backdrop

var started := false
var respawning := false

func _ready() -> void:
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 1280
	camera.limit_bottom = 360
	player.set_echo(str(game_state.profile.get("echo", "Nenhum")))
	hud.bind_player(player)
	hud.set_area("Santuário Final")
	hud.set_prompt("O silêncio pesa. Avance quando estiver pronto.")
	player.global_position = game_state.get_checkpoint(scene_file_path, Vector2(150.0, 240.0))
	player.attack_connected.connect(func(_damage): impact.play(); camera.add_impact(4.0))
	player.echo_connected.connect(func(_echo, _damage): impact.play(); camera.add_impact(5.0))
	player.landed.connect(func(_position, intensity): camera.add_impact(intensity))
	player.died.connect(_on_player_died)
	boss.health_changed.connect(_on_boss_health_changed)
	boss.phase_changed.connect(_on_phase_changed)
	boss.attack_telegraphed.connect(_on_boss_attack_telegraphed)
	boss.attack_landed.connect(_on_boss_attack_landed)
	boss.defeated.connect(_on_defeated)
	_spawn_arena_ambience()
	if game_state.is_boss_defeated("last_herald"):
		boss.disable_from_save()
		hud.set_prompt("A prisão do Arauto se calou. A demo termina aqui.")
	else:
		ambient.play()

func _process(_delta: float) -> void:
	camera.set_look_direction(player.facing)
	if not started and player.global_position.x >= 520.0:
		start_encounter()

func start_encounter() -> void:
	started = true
	player.controls_locked = true
	reveal.visible = true
	reveal.modulate.a = 1.0
	ambient.volume_db = -35.0
	await get_tree().create_timer(1.15).timeout
	boss.awaken()
	boss_hud.visible = true
	health.max_value = boss.maximum_health
	health.value = boss.health
	theme.play()
	var fade := create_tween()
	fade.tween_property(reveal, "modulate:a", 0.0, 0.7)
	await fade.finished
	reveal.visible = false
	player.controls_locked = false
	hud.set_prompt("O Último Arauto · leia o golpe, recue, responda.")

func _on_boss_health_changed(current: int, maximum: int) -> void:
	health.max_value = maximum
	health.value = current

func _on_phase_changed(_phase: int) -> void:
	player.controls_locked = true
	_spawn_rupture_debris()
	var arena_flash := create_tween()
	arena_flash.tween_property(backdrop, "modulate", Color(0.63, 0.53, 0.44, 0.98), 0.08)
	arena_flash.tween_property(backdrop, "modulate", Color(0.42, 0.43, 0.47, 0.93), 0.48)
	reveal.get_node("Title").text = "A PRISÃO SE ROMPE"
	reveal.get_node("Subtitle").text = "O ECO DEVORA O ARAUTO"
	reveal.visible = true
	reveal.modulate.a = 1.0
	camera.add_impact(7.0)
	await get_tree().create_timer(0.7).timeout
	boss.complete_phase_transition()
	var fade := create_tween()
	fade.tween_property(reveal, "modulate:a", 0.0, 0.5)
	await fade.finished
	reveal.visible = false
	player.controls_locked = false

func _on_boss_attack_telegraphed(mode: String) -> void:
	# A preparação é uma promessa legível: o jogador tem um instante para ler a
	# intenção antes de o peso do golpe tomar a arena.
	hud.set_prompt("O Arauto baixa o ombro." if mode == "charge" else "O Arauto puxa a lâmina para trás.")
	camera.add_impact(1.4, 0.06)

func _on_boss_attack_landed(mode: String) -> void:
	impact.play()
	camera.add_impact(8.0 if mode == "charge" else 6.0, 0.14)
	_spawn_attack_dust(10 if mode == "charge" else 6)

func _on_defeated(_actor: CharacterBody2D) -> void:
	game_state.mark_boss_defeated("last_herald")
	boss_hud.visible = false
	theme.stop()
	hud.set_prompt("O Arauto caiu. O Vaso carrega o que restou.")
	camera.add_impact(7.0)

func _on_player_died() -> void:
	if respawning: return
	respawning = true
	await get_tree().create_timer(1.1).timeout
	player.respawn(game_state.get_checkpoint(scene_file_path, Vector2(150.0, 240.0)))
	respawning = false

func _spawn_arena_ambience() -> void:
	# Poeira fria e cinza de pedra ocupam o vazio da arena sem roubar leitura do
	# Vaso ou do Arauto. A cena permanece viva mesmo durante a observação inicial.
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
