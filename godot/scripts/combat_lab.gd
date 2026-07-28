extends Node2D

## Sala interna de QA. Não é conteúdo de campanha nem cena principal.
## Serve para validar relações de combate e impedir que regressões escapem para
## as áreas autorais da vertical slice.

@onready var player: CharacterBody2D = $World/Player
@onready var hud: GameHud = $CanvasLayer/GameHUD
@onready var boss: LastHerald = $World/LastHerald

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("080b18"))
	player.set_echo("Ordem")
	hud.bind_player(player)
	hud.set_area("Câmara de Combate · QA")
	hud.set_prompt("QA · F combo · Q Ruptura · Shift dash · teste cada janela de ataque")
	boss.awaken()
