class_name PlayerMovementModel
extends Node

var gravity := 1800.0
var fall_gravity := 2460.0

func vertical_acceleration(vertical_velocity: float, jump_held: bool, grounded: bool) -> float:
	if grounded:
		return 0.0
	if vertical_velocity < 0.0 and jump_held:
		return gravity
	return fall_gravity

func approach_horizontal(current: float, target: float, speed: float, response: float, delta: float) -> float:
	return move_toward(current, target, speed * response * delta)
