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

func echo_cost(_echo_name: String) -> float:
	return ECHO_COST
