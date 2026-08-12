extends Node2D

## Bancada não canônica para validar habilidades de travessia antes que elas
## criem fechaduras no mapa. Nenhum save, coletável ou transição é escrito.

@onready var player: CharacterBody2D = $World/Player
@onready var hud: GameHud = $CanvasLayer/GameHUD

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("090d16"))
	player.mobility_prototypes_enabled = true
	player.energy = player.max_energy
	hud.bind_player(player)
	hud.set_area("Átrio das Medidas · QA")
	hud.set_prompt("R · solo: Salto do Titã (6) · ar: Asas de Mármore (8)")
	player.vitals_changed.connect(_on_vitals_changed)

func _on_vitals_changed(_health: int, _max_health: int, energy: int, _max_energy: int, _echo: String) -> void:
	if energy < 6:
		hud.set_prompt("Vigor insuficiente · aguarde a recuperação")
	else:
		hud.set_prompt("R · solo: Salto do Titã (6) · ar: Asas de Mármore (8)")
