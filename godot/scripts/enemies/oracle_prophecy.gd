extends Area2D

var direction := Vector2.LEFT
var speed := 250.0
var damage := 3
var lifetime := 2.2

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	lifetime -= delta
	rotation += delta * 2.4
	if lifetime <= 0.0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	var request := CombatHitRequest.new(self, damage, signf(direction.x), &"oracle_prophecy", PackedStringArray(["enemy", "projectile", "prophecy"]))
	CombatHitDispatcher.resolve(body, request)
	queue_free()
