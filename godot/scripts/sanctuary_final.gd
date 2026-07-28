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
	boss.defeated.connect(_on_defeated)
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
