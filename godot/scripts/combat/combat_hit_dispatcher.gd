class_name CombatHitDispatcher
extends RefCounted

## Ponte única entre fontes de contato e alvos antigos/novos. Hitboxes, projéteis
## e hazards compartilham a mesma semântica de hit/block/parry/ignored.

static func resolve(target: Node2D, request: CombatHitRequest) -> CombatHitResult:
	if target.has_method("resolve_combat_hit"):
		var resolved_value: Variant = target.call("resolve_combat_hit", request)
		var typed_result := resolved_value as CombatHitResult
		return typed_result if typed_result != null else CombatHitResult.from_legacy(resolved_value, request.damage)
	if target.has_method("take_damage"):
		return CombatHitResult.from_legacy(target.call("take_damage", request.damage, request.direction), request.damage)
	if target.has_method("take_hit"):
		return CombatHitResult.from_legacy(target.call("take_hit", request.direction, request.damage), request.damage)
	return CombatHitResult.ignored()
