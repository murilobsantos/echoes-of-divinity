class_name PrometheanPendulum
extends Node2D

## Armadilha votiva reutilizável do Limiar da Liberdade.
## A corrente desenha exatamente a trajetória física do peso: não existe
## hitbox invisível, e amplitude/fase são parâmetros explícitos de graybox.

@export_range(48.0, 180.0, 4.0) var chain_length := 104.0
@export_range(0.15, 1.1, 0.05) var swing_angle := 0.65
@export_range(0.4, 2.4, 0.05) var cadence := 1.15
@export_range(0.0, 6.3, 0.05) var phase := 0.0
@export_range(1, 5, 1) var damage := 1
@export var active := true

@onready var chain: Line2D = $Chain
@onready var chain_highlight: Line2D = $Chain/ChainHighlight
@onready var weight: Area2D = $Weight

var _elapsed := 0.0
var _damage_locks: Dictionary = {}

func _ready() -> void:
	weight.body_entered.connect(_on_weight_body_entered)
	_update_pose()

func _physics_process(delta: float) -> void:
	if not active:
		return
	_elapsed += delta
	for body in _damage_locks.keys():
		_damage_locks[body] = float(_damage_locks[body]) - delta
		if float(_damage_locks[body]) <= 0.0 or not is_instance_valid(body):
			_damage_locks.erase(body)
	_update_pose()

func _update_pose() -> void:
	var angle := sin(_elapsed * cadence * TAU + phase) * swing_angle
	var end := Vector2(sin(angle), cos(angle)) * chain_length
	weight.position = end
	chain.points = PackedVector2Array([Vector2.ZERO, end])
	chain_highlight.points = PackedVector2Array([Vector2(1.0, 0.0), end + Vector2(1.0, 0.0)])
	weight.rotation = -angle * 0.35

func _on_weight_body_entered(body: Node2D) -> void:
	if not active or _damage_locks.has(body) or not body.is_in_group("player"):
		return
	_damage_locks[body] = 0.65
	var knockback := signf(body.global_position.x - weight.global_position.x)
	if is_zero_approx(knockback):
		knockback = 1.0
	var request := CombatHitRequest.new(self, damage, knockback, &"promethean_pendulum", PackedStringArray(["hazard", "contact", "heavy"]))
	CombatHitDispatcher.resolve(body, request)
