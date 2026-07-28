class_name CombatActor
extends CharacterBody2D

## Contrato mínimo de combate para entidades físicas.
##
## Estados visuais e decisões de IA continuam no ator concreto. Vida, dano,
## invulnerabilidade e knockback vivem aqui para que cada inimigo não invente
## regras ligeiramente diferentes de derrota.

signal health_changed(current: int, maximum: int)
signal damage_received(amount: int, direction: float)
signal died

@export var maximum_health := 1

var health := 1
var is_defeated := false
var invulnerability_remaining := 0.0

func initialize_combat(initial_health: int = -1) -> void:
	health = initial_health if initial_health >= 0 else maximum_health
	health = clampi(health, 0, maximum_health)
	is_defeated = health == 0
	health_changed.emit(health, maximum_health)

func advance_combat(delta: float) -> void:
	invulnerability_remaining = maxf(0.0, invulnerability_remaining - delta)

func receive_damage(amount: int, source_direction: float, knockback: float = 0.0, invulnerability: float = 0.0) -> bool:
	if amount <= 0 or is_defeated or invulnerability_remaining > 0.0:
		return false
	health = max(0, health - amount)
	velocity.x = source_direction * knockback
	invulnerability_remaining = maxf(0.0, invulnerability)
	damage_received.emit(amount, source_direction)
	health_changed.emit(health, maximum_health)
	if health == 0:
		is_defeated = true
		died.emit()
	return true
