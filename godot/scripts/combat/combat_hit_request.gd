class_name CombatHitRequest
extends RefCounted

## Dados imutáveis de uma tentativa de contato físico.
##
## A hitbox não decide defesa. Ela descreve o golpe; o alvo pode futuramente
## responder com hit, block ou parry sem conhecer IA, animação ou input.

var source: Node2D
var damage: int
var direction: float
var attack_id: StringName
var tags: PackedStringArray

func _init(
	from_source: Node2D,
	base_damage: int,
	impact_direction: float,
	request_attack_id: StringName = &"",
	request_tags: PackedStringArray = PackedStringArray()
) -> void:
	source = from_source
	damage = maxi(0, base_damage)
	direction = signf(impact_direction) if absf(impact_direction) > 0.01 else 1.0
	attack_id = request_attack_id
	tags = request_tags.duplicate()

func has_tag(tag: String) -> bool:
	return tags.has(tag)
