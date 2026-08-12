extends Node2D

## Sala interna de QA. Não é conteúdo de campanha nem cena principal.
## Serve para validar relações de combate e impedir que regressões escapem para
## as áreas autorais da vertical slice.

@onready var player: CharacterBody2D = $World/Player
@onready var hud: GameHud = $CanvasLayer/GameHUD
@onready var boss: LastHerald = $World/LastHerald

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("080b18"))
	# A bancada percorre todos os seis inimigos em sequência. O limite do prefab
	# do Vaso atende a campanha; a extensão maior pertence somente à cena interna.
	(player.get_node("Camera2D") as Camera2D).limit_right = 3400
	player.set_echo("Ordem")
	hud.bind_player(player)
	hud.set_area("Câmara de Combate · QA")
	hud.set_prompt("QA · {attack} combo · {echo} Ruptura · {dash} dash · {manifestation} Manifestação (Stage 2, 20)")
	boss.awaken()
	# O laboratório expõe o Stage 2 desde o início para inspeção visual e regressão.
	player.set_vessel_stage(2, false)
	player.divine_manifestation_enabled = true
	player.divine_manifestation_released.connect(func(_origin, _damage): player.get_node("Camera2D").add_impact(9.0))
