class_name PlayerResources
extends Node

## Fonte única para Essência, Vigor e imunidade temporária. O nó Player segue
## expondo propriedades compatíveis enquanto cenas e HUD migram gradualmente.

var max_health := 30
var health := 30
var max_energy := 20
var energy := 20.0
var invulnerability := 0.0
var is_dead := false

func tick(delta: float, energy_regeneration: float) -> void:
	invulnerability = maxf(0.0, invulnerability - delta)
	energy = minf(float(max_energy), energy + energy_regeneration * delta)

func can_spend(cost: float) -> bool:
	return cost >= 0.0 and energy >= cost

func spend(cost: float) -> bool:
	if not can_spend(cost):
		return false
	energy -= cost
	return true

func receive_damage(amount: int) -> bool:
	if amount <= 0 or invulnerability > 0.0 or is_dead:
		return false
	health = maxi(0, health - amount)
	is_dead = health == 0
	return true

func restore_full(respawn_invulnerability: float = 0.0) -> void:
	health = max_health
	energy = float(max_energy)
	is_dead = false
	invulnerability = maxf(0.0, respawn_invulnerability)
