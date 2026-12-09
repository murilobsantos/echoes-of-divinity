class_name PlayerAbilityRules
extends Node

const ECHO_COST := 5.0
const TITAN_JUMP_COST := 6.0
const MARBLE_WINGS_COST := 8.0
const DIVINE_MANIFESTATION_COST := 20.0

const ECHO_VERBS := {
	"Ordem": "romper",
	"Memória": "marcar",
	"Liberdade": "atravessar",
}

func normalized_echo(echo_name: String) -> String:
	return echo_name if ECHO_VERBS.has(echo_name) else "Ordem"

func verb_for(echo_name: String) -> String:
	return ECHO_VERBS[normalized_echo(echo_name)]

func echo_cost(echo_name: String) -> float:
	if echo_name == EchoOrder.ID:
		return EchoOrder.COST
	return ECHO_COST

# Sem Eco, não há habilidade de Eco: sem isso, use_echo_ability() caía no
# `_start_echo_cast("Ordem")` e o jogador lançava a Ruptura da Ordem antes de
# derrotar o Arauto. O fallback de normalized_echo() para "Ordem" é mantido
# de propósito (player_components_test.gd exige determinismo) e NÃO deve ser
# usado como guarda — a guarda é esta função.
func can_use_echo(echo_name: String) -> bool:
	return ECHO_VERBS.has(echo_name)

func rupture_damage(upgrade_rank: int) -> int:
	return EchoOrder.rupture_damage(upgrade_rank)

## Gancho do Eco da Ordem (o golpe pesado carregado). A regra vive em
## EchoOrder; aqui fica só o acesso a partir do protagonista. DECISÃO
## (integração, Fase 1): o pesado NÃO é travado pelo Eco — o prólogo ensina
## o ataque carregado (§9.2) — mas com a Ordem ele ganha o decreto dourado
## (player.gd, _update_attack_state) e seus números vêm de EchoOrder.
func order_heavy_available(echo_name: String) -> bool:
	return EchoOrder.can_use_heavy(echo_name)

func order_heavy_damage() -> int:
	return EchoOrder.HEAVY_DAMAGE

func order_heavy_knockback() -> float:
	return EchoOrder.HEAVY_KNOCKBACK

func order_heavy_charge_time() -> float:
	return EchoOrder.HEAVY_CHARGE_TIME
