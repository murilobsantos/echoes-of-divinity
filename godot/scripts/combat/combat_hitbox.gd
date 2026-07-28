class_name CombatHitbox
extends Area2D

## Hitbox temporária e orientada. Não conhece animação, IA ou HUD: apenas
## traduz uma janela ativa em um único acerto por alvo.

signal connected(target: Node2D, damage: int)

@export var target_group := "enemies"

var _source: Node2D
var _damage := 0
var _direction := 1.0
var _remaining := 0.0
var _already_hit: Dictionary = {}

func _ready() -> void:
	monitoring = false

func begin_strike(source: Node2D, damage: int, direction: float, duration: float, local_offset: Vector2) -> void:
	_source = source
	_damage = damage
	_direction = signf(direction) if absf(direction) > 0.01 else 1.0
	_remaining = maxf(duration, 0.01)
	_already_hit.clear()
	position = Vector2(absf(local_offset.x) * _direction, local_offset.y)
	monitoring = true

func _physics_process(delta: float) -> void:
	if _remaining <= 0.0:
		return
	_remaining = maxf(0.0, _remaining - delta)
	for body in get_overlapping_bodies():
		if not (body is Node2D) or body == _source or not body.is_in_group(target_group):
			continue
		if _already_hit.has(body.get_instance_id()):
			continue
		_already_hit[body.get_instance_id()] = true
		if target_group == "player" and body.has_method("take_damage"):
			body.call("take_damage", _damage, _direction)
		elif body.has_method("take_hit"):
			body.call("take_hit", _direction, _damage)
		else:
			continue
		connected.emit(body, _damage)
	if _remaining <= 0.0:
		monitoring = false
