class_name GameHud
extends Control

## HUD de runtime. Não decide regras: observa o Vaso e apresenta estado,
## local e prompt contextual. Salas só definem contexto, nunca desenham HUD.

@onready var area_label: Label = $Top/Area
@onready var echo_label: Label = $Top/Echo
@onready var health_fill: ProgressBar = $Top/Health
@onready var energy_fill: ProgressBar = $Top/Energy
@onready var health_value: Label = $Top/HealthValue
@onready var energy_value: Label = $Top/EnergyValue
@onready var prompt: Label = $Prompt/Label

var player: Node

func bind_player(actor: Node) -> void:
	player = actor

func set_area(title: String) -> void:
	area_label.text = title.to_upper()

func set_prompt(text: String) -> void:
	prompt.text = text

func _process(_delta: float) -> void:
	if player == null:
		return
	var health := int(player.get("health"))
	var max_health := int(player.get("max_health"))
	var energy := int(round(float(player.get("energy"))))
	var max_energy := int(player.get("max_energy"))
	health_fill.max_value = max_health
	health_fill.value = health
	energy_fill.max_value = max_energy
	energy_fill.value = energy
	health_value.text = "%d / %d" % [health, max_health]
	energy_value.text = "%d / %d" % [energy, max_energy]
	echo_label.text = "ECO · %s" % str(player.get("active_echo"))
