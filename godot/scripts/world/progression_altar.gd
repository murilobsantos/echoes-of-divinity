class_name ProgressionAltar
extends Area2D

@onready var panel: Panel = $ShopLayer/Panel
@onready var title: Label = $ShopLayer/Panel/Title
@onready var options: Label = $ShopLayer/Panel/Options
@onready var status: Label = $ShopLayer/Panel/Status

var player: CharacterBody2D
var near := false
var open := false
var relic_page := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	panel.visible = false

func _process(_delta: float) -> void:
	if not near:
		return
	if EodInput.interact_just_pressed():
		if open:
			_close()
		else:
			_open()
		return
	if not open:
		return
	if EodInput.attack_just_pressed():
		relic_page = not relic_page
		status.text = ""
		_refresh()
		return
	var choice := EodInput.selected_echo()
	if choice.is_empty():
		return
	var index: int = {"Ordem": 0, "Memória": 1, "Liberdade": 2}[choice]
	_purchase(index)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	player = body as CharacterBody2D
	near = true
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud != null:
		hud.call("set_prompt", "{interact} · comungar no Altar dos Três Dons")

func _on_body_exited(body: Node2D) -> void:
	if body != player:
		return
	near = false
	_close()

func _open() -> void:
	open = true
	player.controls_locked = true
	panel.visible = true
	status.text = ""
	_refresh()
	_activate_checkpoint()

func _activate_checkpoint() -> void:
	var current_scene := get_tree().current_scene
	if current_scene == null or current_scene.scene_file_path.is_empty():
		status.text = "O altar não encontra uma memória estável deste lugar."
		return
	var game_state := get_node("/root/GameState")
	game_state.set_checkpoint(current_scene.scene_file_path, player.global_position)
	player.call("rest_at_checkpoint")
	status.text = "Memória ancorada. Essência e Vigor restaurados."

func _close() -> void:
	open = false
	panel.visible = false
	if is_instance_valid(player):
		player.controls_locked = false

func _refresh() -> void:
	var game_state := get_node("/root/GameState")
	var accessibility := get_node("/root/Accessibility")
	var fragments := int(game_state.profile.get("fragments", 0))
	var order_glyph: String = accessibility.binding_label(&"eod_choice_order")
	var memory_glyph: String = accessibility.binding_label(&"eod_choice_memory")
	var freedom_glyph: String = accessibility.binding_label(&"eod_choice_freedom")
	var attack_glyph: String = accessibility.binding_label(&"eod_attack")
	var interact_glyph: String = accessibility.binding_label(&"eod_interact")
	var relic_glyph: String = accessibility.binding_label(&"eod_relic")
	title.text = "RELÍQUIAS" if relic_page else "ASCENSÃO DO VASO"
	if relic_page:
		options.text = (
			"Fragmentos: %d\n\n"
			+ "%s Coração de Prometeu · 18 · %s libera chama\n"
			+ "%s Óbolo de Caronte · 12 · evita uma morte\n"
			+ "%s Fio de Ariadne · 12 · pressente salas adjacentes\n\n"
			+ "%s · Ascensão     %s · sair"
		) % [fragments, order_glyph, relic_glyph, memory_glyph, freedom_glyph, attack_glyph, interact_glyph]
	else:
		options.text = (
			"Fragmentos: %d\n\n"
			+ "%s ESSÊNCIA · +5 vida · custo %s\n"
			+ "%s VIGOR · +4 reserva · custo %s\n"
			+ "%s ECO · +1 potência · custo %s\n\n"
			+ "%s · Relíquias     %s · sair"
		) % [fragments, order_glyph, _cost_text("essence"), memory_glyph, _cost_text("vigor"), freedom_glyph, _cost_text("echo"), attack_glyph, interact_glyph]

func _cost_text(upgrade_id: String) -> String:
	var cost: int = get_node("/root/GameState").upgrade_cost(upgrade_id)
	return "MÁX." if cost < 0 else str(cost)

func _purchase(index: int) -> void:
	var game_state := get_node("/root/GameState")
	var success := false
	var label := ""
	if relic_page:
		var relic_ids := ["prometheus_heart", "charon_obol", "ariadne_thread"]
		var names := ["Coração de Prometeu", "Óbolo de Caronte", "Fio de Ariadne"]
		success = game_state.purchase_relic(relic_ids[index])
		label = names[index]
	else:
		var upgrade_ids := ["essence", "vigor", "echo"]
		var names := ["Essência", "Vigor", "Sintonia de Eco"]
		success = game_state.purchase_upgrade(upgrade_ids[index])
		label = names[index]
	if success:
		status.text = "%s incorporado ao Vaso." % label
		player.call("_apply_progression_profile")
	else:
		status.text = "O altar recusa a oferta: saldo, limite ou posse inválidos."
	_refresh()
