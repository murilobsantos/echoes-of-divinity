extends Node2D

@onready var player: CharacterBody2D = $World/Player
@onready var stats: Label = $CanvasLayer/HUD/Stats
@onready var hint: Label = $CanvasLayer/HUD/Hint
@onready var altar: Area2D = $World/EchoAltar
@onready var dialogue: Control = $CanvasLayer/Dialogue
@onready var dialogue_text: Label = $CanvasLayer/Dialogue/Text
@onready var camera: Camera2D = $World/Player/Camera2D
@onready var ambient: AudioStreamPlayer = $Audio/Ambient
@onready var swing: AudioStreamPlayer = $Audio/Swing
@onready var impact: AudioStreamPlayer = $Audio/Impact
@onready var hurt: AudioStreamPlayer = $Audio/Hurt
@onready var boss_theme: AudioStreamPlayer = $Audio/BossTheme
@onready var boss: LastHerald = $World/LastHerald
@onready var boss_trigger: Area2D = $World/BossTrigger
@onready var boss_hud: Control = $CanvasLayer/BossHUD
@onready var boss_health: ProgressBar = $CanvasLayer/BossHUD/Health
@onready var intro: Control = $CanvasLayer/Intro
@onready var boss_reveal: Control = $CanvasLayer/BossReveal
@onready var boss_reveal_title: Label = $CanvasLayer/BossReveal/Title
@onready var boss_reveal_subtitle: Label = $CanvasLayer/BossReveal/Subtitle
@onready var gardens_exit: Area2D = $World/GardensExit
@onready var game_state: Node = get_node("/root/GameState")

var near_altar := false
var dialogue_open := false
var shake_strength := 0.0
var is_respawning := false
var boss_intro_started := false

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("080b18"))
	altar.body_entered.connect(_on_altar_body_entered)
	altar.body_exited.connect(_on_altar_body_exited)
	player.attack_active.connect(_resolve_player_attack)
	player.echo_ability_active.connect(_resolve_echo_ability)
	player.damage_received.connect(_on_player_damage_received)
	player.landed.connect(_on_player_landed)
	player.died.connect(_on_player_died)
	boss_trigger.body_entered.connect(_on_boss_trigger_body_entered)
	gardens_exit.body_entered.connect(_on_gardens_exit_entered)
	boss.health_changed.connect(_on_boss_health_changed)
	boss.phase_changed.connect(_on_boss_phase_changed)
	boss.defeated.connect(_on_boss_defeated)
	var saved_profile: Dictionary = game_state.get("profile")
	player.set_echo(str(saved_profile.get("echo", "Nenhum")))
	player.global_position = game_state.call("get_checkpoint", scene_file_path, player.global_position)
	if bool(game_state.call("is_boss_defeated", "last_herald")):
		boss.disable_from_save()
		boss_trigger.monitoring = false
	ambient.play()
	player.controls_locked = true
	call_deferred("_play_opening")

func _play_opening() -> void:
	await get_tree().create_timer(0.8).timeout
	var tween := create_tween()
	tween.tween_property(intro, "modulate:a", 0.0, 1.1)
	await tween.finished
	intro.visible = false
	player.controls_locked = false
	hint.text = "A/D mover · Espaço pular · F atacar · Q usar Eco · Shift dash"

func _process(_delta: float) -> void:
	stats.text = "ESSÊNCIA %d/%d   VIGOR %d/%d   ·   ECO: %s" % [player.health, player.max_health, player.energy, player.max_energy, player.active_echo]
	if shake_strength > 0.0:
		camera.offset = Vector2(randf_range(-shake_strength, shake_strength), randf_range(-shake_strength, shake_strength))
		shake_strength = move_toward(shake_strength, 0.0, 36.0 * _delta)
	else:
		camera.offset = Vector2.ZERO

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if dialogue_open:
		if event.keycode == KEY_1:
			_choose_echo("Ordem")
		elif event.keycode == KEY_2:
			_choose_echo("Memória")
		elif event.keycode == KEY_3:
			_choose_echo("Liberdade")
		return
	if event.keycode == KEY_E and near_altar:
		_open_altar()

func _on_altar_body_entered(body: Node2D) -> void:
	if body == player:
		near_altar = true
		hint.text = "E · ouvir o Eco do altar"

func _on_altar_body_exited(body: Node2D) -> void:
	if body == player:
		near_altar = false
		if not dialogue_open:
			hint.text = "A/D mover · Espaço pular · F atacar · Q Ruptura · Shift dash"

func _open_altar() -> void:
	dialogue_open = true
	dialogue.visible = true
	dialogue_text.text = "O altar desperta. Uma voz sem rosto pergunta:\n\n[1] ORDEM — ruptura precisa e luz rúnica\n[2] MEMÓRIA — revelação espectral\n[3] LIBERDADE — mobilidade e vento\n\nEscolha o Eco que ocupará o Vaso."
	hint.text = "1 · Ordem     2 · Memória     3 · Liberdade"

func _choose_echo(echo_name: String) -> void:
	player.set_echo(echo_name)
	game_state.call("set_echo", echo_name)
	game_state.call("set_checkpoint", scene_file_path, altar.global_position + Vector2(-78.0, 0.0))
	dialogue_open = false
	dialogue.visible = false
	hint.text = "Eco de %s aceito · Q: %s · E no altar para trocar" % [echo_name, _echo_ability_label(echo_name)]

func _resolve_player_attack(origin: Vector2, facing_direction: float, damage: int) -> void:
	swing.play()
	var connected := _resolve_damage(origin, facing_direction, damage, 124.0, false)
	if connected:
		impact.play()
		_shake_camera(3.0 if damage == 1 else 5.0)

func _resolve_echo_ability(origin: Vector2, facing_direction: float, echo_name: String, damage: int, reach: float, hit_behind: bool) -> void:
	var connected := _resolve_damage(origin, facing_direction, damage, reach, hit_behind)
	if connected:
		impact.play()
		_shake_camera(5.0 if echo_name == "Ordem" else 3.0)

func _resolve_damage(origin: Vector2, facing_direction: float, damage: int, reach: float, hit_behind: bool) -> bool:
	var connected := false
	for enemy_node in get_tree().get_nodes_in_group("enemies"):
		var enemy := enemy_node as Node2D
		if enemy == null or bool(enemy.get("is_defeated")):
			continue
		var horizontal_distance: float = enemy.global_position.x - origin.x
		var is_in_front: bool = horizontal_distance * facing_direction > -8.0
		if (hit_behind or is_in_front) and absf(horizontal_distance) < reach and absf(enemy.global_position.y - origin.y) < 112.0:
			enemy.call("take_hit", facing_direction, damage)
			connected = true
	return connected

func _on_player_damage_received(_amount: int) -> void:
	hurt.play()
	_shake_camera(4.0)

func _on_player_landed(_position: Vector2, intensity: float) -> void:
	_shake_camera(intensity)

func _shake_camera(strength: float) -> void:
	shake_strength = maxf(shake_strength, strength)

func _on_boss_trigger_body_entered(body: Node2D) -> void:
	if body != player or boss.active or boss_intro_started:
		return
	boss_intro_started = true
	boss_trigger.monitoring = false
	_start_boss_encounter()

func _start_boss_encounter() -> void:
	player.controls_locked = true
	boss_reveal_title.text = "O ÚLTIMO ARAUTO"
	boss_reveal_subtitle.text = "CHEFE DO SANTUÁRIO"
	boss_reveal.visible = true
	boss_reveal.modulate.a = 1.0
	var fade_ambient := create_tween()
	fade_ambient.tween_property(ambient, "volume_db", -35.0, 0.6)
	await get_tree().create_timer(1.25).timeout
	boss.awaken()
	boss_hud.visible = true
	boss_health.max_value = boss.max_health
	boss_health.value = boss.health
	boss_theme.play()
	var reveal_tween := create_tween()
	reveal_tween.tween_property(boss_reveal, "modulate:a", 0.0, 0.75)
	await reveal_tween.finished
	boss_reveal.visible = false
	player.controls_locked = false
	hint.text = "O ÚLTIMO ARAUTO · corte, recue e sobreviva"
	_shake_camera(2.0)

func _on_boss_health_changed(current: int, maximum: int) -> void:
	boss_health.max_value = maximum
	boss_health.value = current

func _on_boss_phase_changed(_phase: int) -> void:
	# A segunda fase é anunciada e trava os dois combatentes por um instante.
	# Isso torna a quebra da "armadura-prisão" legível e dá espaço para os
	# futuros sprites de fase dois, sem duplicar ou trocar o personagem atual.
	player.controls_locked = true
	boss_reveal_title.text = "A PRISÃO SE ROMPE"
	boss_reveal_subtitle.text = "O ECO DEVORA O ARAUTO"
	boss_reveal.visible = true
	boss_reveal.modulate.a = 1.0
	_spawn_prison_rupture(boss.global_position + Vector2(0.0, -62.0))
	_shake_camera(7.0)
	await get_tree().create_timer(0.7).timeout
	boss.complete_phase_transition()
	var reveal_tween := create_tween()
	reveal_tween.tween_property(boss_reveal, "modulate:a", 0.0, 0.5)
	await reveal_tween.finished
	boss_reveal.visible = false
	player.controls_locked = false
	hint.text = "O Arauto se desfaz. Seus golpes aceleram."

func _spawn_prison_rupture(origin: Vector2) -> void:
	# A geração de VFX ainda está em revisão. Esta versão procedural entrega leitura
	# de ruptura (mármore, ouro e Eco violeta) sem introduzir um asset inconsistente.
	var burst := Node2D.new()
	burst.name = "PrisonRupture"
	burst.z_index = 8
	$World.add_child(burst)
	for index in range(16):
		var shard := Polygon2D.new()
		var size := randf_range(2.0, 5.5)
		shard.polygon = PackedVector2Array([
			Vector2(-size, 0.0), Vector2(0.0, -size * 0.65),
			Vector2(size, 0.0), Vector2(0.0, size * 0.65),
		])
		var is_gold := index % 3 == 0
		shard.color = Color(0.95, 0.69, 0.24, 1.0) if is_gold else Color(0.58, 0.33, 0.84, 1.0)
		shard.position = origin + Vector2(randf_range(-26.0, 26.0), randf_range(-32.0, 24.0))
		burst.add_child(shard)
		var travel := Vector2(randf_range(-86.0, 86.0), randf_range(-102.0, 36.0))
		var shard_tween := create_tween().set_parallel(true)
		shard_tween.tween_property(shard, "position", shard.position + travel, randf_range(0.35, 0.64))
		shard_tween.tween_property(shard, "rotation", randf_range(-5.0, 5.0), 0.5)
		shard_tween.tween_property(shard, "modulate:a", 0.0, 0.54)
	var cleanup := create_tween()
	cleanup.tween_interval(0.72)
	cleanup.tween_callback(burst.queue_free)

func _on_boss_defeated(_boss: LastHerald) -> void:
	game_state.call("mark_boss_defeated", "last_herald")
	boss_hud.visible = false
	boss_theme.stop()
	ambient.volume_db = -17.0
	ambient.play()
	hint.text = "O Arauto caiu. O Eco aguarda além da arena."
	_shake_camera(7.0)

func _on_gardens_exit_entered(body: Node2D) -> void:
	if body != player:
		return
	if not boss.is_defeated:
		hint.text = "Uma força antiga fecha o caminho. O Arauto ainda vigia."
		return
	game_state.call("set_checkpoint", "res://godot/scenes/gardens_dead.tscn", Vector2(108.0, 240.0))
	get_tree().change_scene_to_file("res://godot/scenes/gardens_dead.tscn")

func _on_player_died() -> void:
	if is_respawning:
		return
	is_respawning = true
	hint.text = "O Vaso se desfaz. O altar chama de volta..."
	await get_tree().create_timer(1.15).timeout
	player.respawn(game_state.call("get_checkpoint", scene_file_path, Vector2(130.0, 240.0)))
	hint.text = "A/D mover · Espaço pular · F atacar · Q Ruptura · Shift dash"
	is_respawning = false

func _echo_ability_label(echo_name: String) -> String:
	match echo_name:
		"Memória": return "Revelação"
		"Liberdade": return "Eco Dash"
		_: return "Ruptura"
