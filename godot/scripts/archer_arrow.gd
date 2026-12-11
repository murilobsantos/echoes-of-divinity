extends Area2D

## Flecha do Arqueiro de Bronze — projétil simples, sem rotação.
## Voa reto na direção do alvo, some ao tocar o jogador ou ao expirar.

var direction := Vector2.RIGHT
var speed := 320.0
var damage := 2
var lifetime := 2.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	var request := CombatHitRequest.new(self, damage, signf(direction.x), &"archer_arrow", PackedStringArray(["enemy", "projectile", "arrow"]))
	CombatHitDispatcher.resolve(body, request)
	queue_free()
