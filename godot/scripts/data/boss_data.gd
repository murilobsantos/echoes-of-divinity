class_name BossData
extends Resource

## Dados de um chefe (Bíblia §4.1, §6.9/Vol. IV Cap. 7).
## "O código nunca sabe qual boss existe. Ele apenas lê BossData."
## Esta classe só descreve o formato; os .tres de conteúdo (Último Arauto,
## etc.) são criados por outro agente em res://godot/resources/boss_data/.
## Campos conforme a lista da Bíblia §4.1: Nome, HP, Ataques, Cooldown, Arena,
## Lore, Sprites, Partículas, Drops, Eco, Música.
##
## Regras da Bíblia que este formato cobre:
## - idealmente 2 ou 3 fases; cada fase muda ataques, arena, música,
##   velocidade, visual e narrativa — "Nunca apenas dano maior." (Vol. XIV,
##   Cap. 11; Vol. V, Caps. 15–16)
## - a recompensa principal é sempre: Eco → nova habilidade → nova região →
##   lore → mudança visual (Vol. V, Cap. 21; Vol. XIV, Cap. 18)
## - chefes não morrem: ao serem derrotados, desfazem-se (pedra, cinzas, luz,
##   raízes, cristais, Ecos) e entregam seu Eco (Vol. V, Cap. 20; Vol. XIV,
##   Cap. 14)
## - "Toda arena comunica quem era o chefe. Nada aleatório." (Vol. V, Cap. 19)

## Identificador estável, em minúsculas ("ultimo_arauto").
@export var id: String = ""
## Nome exibido ao jogador, ex.: "Último Arauto".
@export var display_name: String = ""
## Vida máxima. Chefes obedecem às mesmas regras do jogador: "Se um ataque
## parece lento. Ele realmente é lento. [...] Nada de exceções invisíveis."
## (Vol. XXIII, Cap. 43)
@export var max_hp: int = 100
## Identificadores dos ataques do chefe, na ordem de desbloqueio.
## Os dados de cada ataque (telegraph, dano, alcance) vivem num AttackData —
## recurso a ser criado na Fase 2; aqui ficam só os ids, para o formato não
## travar o conteúdo do Arauto.
@export var attacks: Array[String] = []
## Cooldown base entre ataques, em segundos.
@export var base_cooldown: float = 1.0
## Número de fases (idealmente 2 ou 3; mais do que isso, só com justificativa
## narrativa — Vol. XIV, Cap. 11).
@export var phase_count: int = 2
## Cena da arena do chefe (PackedScene). "A arena também luta." (Vol. XIV,
## Cap. 12)
@export var arena_scene: String = ""
## Lore do chefe: quem ele era, quem ele é, por que continua vivo, o que
## protege, qual Eco carrega (Vol. I, §14).
@export var lore: String = ""
## Sprite principal do chefe.
@export var sprite: Texture2D
## Identificador das partículas/efeitos do chefe (id ou caminho; o formato
## exato do VFX é Fase 2 — nada cria partículas diretamente, sempre via
## VFXManager, Vol. IV, Caps. 13–14).
@export var particles: String = ""
## Drops / recompensas secundárias (ids). A recompensa principal é sempre o
## Eco (echo_reward); jamais "+300 Ouro" ou "+500 XP" (Vol. XIV, Cap. 18).
@export var drops: Array[String] = []
## Eco concedido ao derrotar o chefe — nome como em GameState.VALID_ECHOES
## ("Ordem", "Memória", "Liberdade") ou vazio se o chefe não concede Eco.
## Ex.: o Último Arauto concede o Eco da Ordem (Vol. XII, Cap. 7).
@export var echo_reward: String = ""
## Música do chefe (id ou caminho do áudio). Cada fase possui pequenas
## alterações; "nunca trocar completamente de música. Ela evolui junto com
## o chefe." (Vol. XIV, Cap. 13)
@export var music_track: String = ""

func is_valid() -> bool:
	if id.is_empty() or display_name.is_empty():
		return false
	if max_hp <= 0:
		return false
	if phase_count < 1 or phase_count > 3:
		return false
	if not echo_reward.is_empty() and echo_reward not in ["Ordem", "Memória", "Liberdade"]:
		return false
	return true
