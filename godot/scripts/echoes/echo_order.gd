class_name EchoOrder
extends RefCounted

## Eco da Ordem — definição canônica (Reescrita Bíblia/Steam, Fase 1).
##
## Bíblia: Vol. II, Cap. 17 (golpes pesados, escudos, contra-ataques; linhas
## douradas, runas, partículas); Vol. III, Cap. 1 (Ordem = a capacidade do
## universo de permanecer unido); Vol. XII, Cap. 7 (recompensa do Último
## Arauto, representa Persistência). Decisão de Murilo (2026-12-09): o Eco da
## Ordem é a recompensa do Último Arauto, primeiro chefe da Catedral da Ordem,
## e o único Eco funcional da demo. Cores: Ordem = dourado (Memória = azul,
## Liberdade = roxo).
##
## A execução da habilidade vive em player.gd (_start_echo_cast /
## _release_echo_cast: "Ruptura da Ordem", golpe frontal em área) e a
## transformação visual em player.gd (_build_order_marks: brasão + marcas
## douradas). Este módulo é a fonte única dos números e da identidade do Eco,
## para que nenhum outro script espalhe constantes da Ordem pelo projeto.

const ID := "Ordem"
const DISPLAY_NAME := "Eco da Ordem"
const VERB := "romper"
const COLOR := Color(0.9, 0.66, 0.27)
const COLOR_LIGHT := Color(1.0, 0.8, 0.45)
const COST := 5.0
const RUPTURE_DAMAGE_BASE := 2
const RUPTURE_ACTIVE_TIME := 0.16
const DESCRIPTION := "A vontade do universo de permanecer unido. Golpes pesados, contra-ataques e a persistência de quem nunca abandona o posto."


static func can_cast(active_echo: String) -> bool:
	return active_echo == ID


static func rupture_damage(upgrade_rank: int) -> int:
	return RUPTURE_DAMAGE_BASE + maxi(0, upgrade_rank)
