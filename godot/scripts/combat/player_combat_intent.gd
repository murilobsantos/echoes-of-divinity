class_name PlayerCombatIntent
extends Node

## Estado puro de intenção do combate. Separa a semântica de press/hold/buffer
## da física e da apresentação do Vaso, permitindo medir responsividade sem
## simular teclado ou renderização.

const DEFAULT_CHARGE_THRESHOLD := 0.16
const DEFAULT_COMBO_BUFFER := 0.18

var charge_threshold := DEFAULT_CHARGE_THRESHOLD
var combo_buffer_duration := DEFAULT_COMBO_BUFFER
var hold_elapsed := 0.0
var combo_buffer_remaining := 0.0
var charge_branch_open := false

func begin_primary() -> void:
	hold_elapsed = 0.0
	charge_branch_open = true

func advance(delta: float, attack_held: bool) -> bool:
	combo_buffer_remaining = maxf(0.0, combo_buffer_remaining - delta)
	if not charge_branch_open:
		return false
	if not attack_held:
		charge_branch_open = false
		return false
	hold_elapsed += delta
	if hold_elapsed < charge_threshold:
		return false
	charge_branch_open = false
	return true

func close_charge_branch() -> void:
	charge_branch_open = false

func buffer_combo() -> void:
	combo_buffer_remaining = combo_buffer_duration

func consume_combo_buffer() -> bool:
	if combo_buffer_remaining <= 0.0:
		return false
	combo_buffer_remaining = 0.0
	return true

func reset() -> void:
	hold_elapsed = 0.0
	combo_buffer_remaining = 0.0
	charge_branch_open = false
