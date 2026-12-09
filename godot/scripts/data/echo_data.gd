class_name EchoData
extends Resource

## Dados de um Eco (Bíblia §3, §6.9/Vol. IV Cap. 7).
## "O código nunca sabe qual Eco existe. Ele apenas lê EchoData."
## Esta classe só descreve o formato; os .tres de conteúdo (Eco da Ordem,
## Memória, Liberdade...) são criados por outro agente em
## res://godot/resources/echo_data/.
##
## Regras da Bíblia que este formato cobre:
## - cada Eco tem personalidade, cor, efeitos, sons, partículas e alterações
##   visuais permanentes; "Nunca apenas '+5% de dano'." (Vol. I, §12)
## - todo Eco concede habilidade ativa, passiva, transformação visual e
##   interação ambiental (Vol. X, Cap. 17)
## - cada Eco possui um tema musical próprio / assinatura sonora (Vol. VIII,
##   Cap. 24; Vol. XX, Cap. 9); toda absorção toca um intervalo de três notas
##   (Vol. XX, Apêndice C)
##
## Cores oficiais — decisão de Murilo (2026-12-09), registrada na
## BIBLIA-ESPEC.md §3.5 e §11: Memória = azul/turquesa, Liberdade =
## roxo/violeta, Ordem = dourado. Ver official_color().

const COLOR_ORDER := Color(0.85, 0.65, 0.25)
const COLOR_MEMORY := Color(0.25, 0.75, 0.85)
const COLOR_FREEDOM := Color(0.55, 0.30, 0.85)

## Identificador estável, em minúsculas ("ordem", "memoria", "liberdade").
## Não confundir com o nome de exibição nem com o valor de
## GameState.VALID_ECHOES ("Ordem", "Memória", "Liberdade").
@export var id: String = ""
## Nome exibido ao jogador, ex.: "Eco da Ordem".
@export var display_name: String = ""
## Cor oficial do Eco (ver official_color()).
@export var color: Color = Color.WHITE
## Descrição curta para UI/lore.
@export var description: String = ""
## Habilidade ativa concedida pelo Eco.
@export var ability_name: String = ""
@export var ability_description: String = ""
## Efeito passivo concedido pelo Eco.
@export var passive_description: String = ""
## Transformação visual do protagonista (olhos, tecidos, armadura, aura —
## Bíblia §3.3, ordem da transformação).
@export var visual_signature: String = ""
## Assinatura sonora / leitmotiv do Eco (id ou caminho do áudio).
## A absorção toca sempre um intervalo musical de três notas.
@export var sound_signature: String = ""

## Cor oficial decidida por Murilo para um Eco conhecido.
## Eco desconhecido retorna branco: o conteúdo deve corrigir, não o código.
static func official_color(echo_id: String) -> Color:
	match echo_id.to_lower():
		"ordem":
			return COLOR_ORDER
		"memoria", "memória":
			return COLOR_MEMORY
		"liberdade":
			return COLOR_FREEDOM
		_:
			return Color.WHITE

func is_valid() -> bool:
	return not id.is_empty() and not display_name.is_empty()
