extends Node2D

@onready var player: CharacterBody2D = $World/Player
@onready var stats: Label = $CanvasLayer/HUD/Stats
@onready var hint: Label = $CanvasLayer/HUD/Hint
@onready var altar: Area2D = $World/EchoAltar
@onready var dialogue: Control = $CanvasLayer/Dialogue
@onready var dialogue_text: Label = $CanvasLayer/Dialogue/Text

var near_altar := false
var dialogue_open := false

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("080b18"))
	altar.body_entered.connect(_on_altar_body_entered)
	altar.body_exited.connect(_on_altar_body_exited)

func _process(_delta: float) -> void:
	stats.text = "ESSÊNCIA %d/%d   VIGOR %d/%d   ·   ECO: %s" % [player.health, player.max_health, player.energy, player.max_energy, player.active_echo]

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
	dialogue_open = false
	dialogue.visible = false
	hint.text = "Eco de %s aceito · E no altar para escolher novamente" % echo_name
