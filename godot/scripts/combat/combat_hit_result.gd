class_name CombatHitResult
extends RefCounted

const HIT: StringName = &"hit"
const BLOCKED: StringName = &"blocked"
const PARRIED: StringName = &"parried"
const IGNORED: StringName = &"ignored"

var outcome: StringName
var accepted: bool
var damage_applied: bool
var applied_damage: int

func _init(
	resolved_outcome: StringName = IGNORED,
	contact_accepted: bool = false,
	did_apply_damage: bool = false,
	resolved_damage: int = 0
) -> void:
	outcome = resolved_outcome
	accepted = contact_accepted
	damage_applied = did_apply_damage
	applied_damage = maxi(0, resolved_damage)

static func hit(damage: int) -> CombatHitResult:
	return CombatHitResult.new(HIT, true, true, damage)

static func blocked() -> CombatHitResult:
	return CombatHitResult.new(BLOCKED, true, false, 0)

static func parried() -> CombatHitResult:
	return CombatHitResult.new(PARRIED, true, false, 0)

static func ignored() -> CombatHitResult:
	return CombatHitResult.new(IGNORED, false, false, 0)

static func from_legacy(value: Variant, requested_damage: int) -> CombatHitResult:
	# Métodos antigos sem retorno representavam dano aceito. Bool false continua
	# significando i-frame/morte e não gera impacto falso.
	if value is bool and not value:
		return ignored()
	return hit(requested_damage)
