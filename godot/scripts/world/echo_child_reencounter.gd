extends Area2D

const REENCOUNTER_ID := "echo_child_reencounter"

@onready var sprite: Sprite2D = $Sprite2D
@onready var scar: Polygon2D = $WorldScar
@onready var panel: Panel = $DialogueLayer/Panel
@onready var text: Label = $DialogueLayer/Panel/Text

var player: CharacterBody2D
var near := false
var open := false
var decision := ""

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	panel.visible = false
	decision = str(get_node("/root/GameState").profile.get("archive_decision", ""))
	_apply_persistent_consequence()

func _process(_delta: float) -> void:
	if not near or not EodInput.interact_just_pressed():
		return
	if open:
		_close_dialogue()
	else:
		_open_dialogue()

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	player = body as CharacterBody2D
	near = true
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud != null:
		hud.call("set_prompt", "{interact} · ouvir novamente a Criança dos Ecos")

func _on_body_exited(body: Node2D) -> void:
	if body != player:
		return
	near = false
	_close_dialogue()

func _open_dialogue() -> void:
	open = true
	player.controls_locked = true
	panel.visible = true
	text.text = "CRIANÇA DOS ECOS\n\n%s" % _line_for_decision()
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud != null:
		hud.call("set_prompt", "{interact} · guardar a consequência")

func _close_dialogue() -> void:
	open = false
	panel.visible = false
	if is_instance_valid(player):
		player.controls_locked = false
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud != null:
		hud.call("set_prompt", "{interact} · ouvir novamente a Criança dos Ecos" if near else "")
	get_node("/root/GameState").collect(REENCOUNTER_ID)

func _line_for_decision() -> String:
	match decision:
		"absorver": return "‘Agora há duas vozes quando você diz eu. O Arauto ouvirá ambas.’"
		"destruir": return "‘Você chamou de silêncio o som de algo quebrando. Ele o seguiu até aqui.’"
		"ignorar": return "‘O Eco que você deixou para trás abriu uma porta que força alguma jamais abriria.’"
		_: return "‘Você chegou ao último voto sem responder ao primeiro.’"

func _apply_persistent_consequence() -> void:
	match decision:
		"absorver":
			sprite.modulate = Color(0.68, 0.48, 0.92, 0.92)
			scar.color = Color(0.58, 0.36, 0.9, 0.35)
		"destruir":
			sprite.modulate = Color(0.82, 0.58, 0.48, 0.82)
			scar.color = Color(0.72, 0.3, 0.22, 0.4)
		"ignorar":
			sprite.modulate = Color(0.5, 0.9, 0.94, 0.96)
			scar.color = Color(0.2, 0.8, 0.9, 0.28)
		_:
			sprite.modulate = Color(0.65, 0.68, 0.72, 0.72)
			scar.color = Color(0.4, 0.42, 0.46, 0.22)
