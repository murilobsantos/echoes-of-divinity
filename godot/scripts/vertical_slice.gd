extends Node2D

@onready var player: CharacterBody2D = $World/Player
@onready var stats: Label = $CanvasLayer/HUD/Stats

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("080b18"))

func _process(_delta: float) -> void:
	stats.text = "ESSÊNCIA %d/%d   VIGOR %d/%d" % [player.health, player.max_health, player.energy, player.max_energy]
