class_name BreakableOathSeal
extends StaticBody2D

signal broken

@export var debris_color := Color(0.31, 0.32, 0.36, 1.0)

@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var sprite: Sprite2D = $Sprite2D

var is_broken := false

func _ready() -> void:
	add_to_group("enemies")

func take_hit(direction: float, _damage: int = 1) -> bool:
	if is_broken:
		return false
	is_broken = true
	remove_from_group("enemies")
	collision.set_deferred("disabled", true)
	_spawn_debris(direction)
	var collapse := create_tween().set_parallel(true)
	collapse.tween_property(sprite, "position:y", sprite.position.y + 12.0, 0.2)
	collapse.tween_property(sprite, "modulate:a", 0.0, 0.24)
	collapse.chain().tween_callback(queue_free)
	broken.emit()
	return true

func disable_from_save() -> void:
	is_broken = true
	remove_from_group("enemies")
	collision.set_deferred("disabled", true)
	visible = false

func _spawn_debris(direction: float) -> void:
	for index in range(9):
		var shard := Polygon2D.new()
		var size := randf_range(1.5, 3.8)
		shard.polygon = PackedVector2Array([
			Vector2(-size, -size * 0.4),
			Vector2(size, -size * 0.2),
			Vector2(size * 0.35, size),
			Vector2(-size * 0.7, size * 0.3),
		])
		shard.color = debris_color.lightened(randf_range(-0.08, 0.16))
		shard.global_position = global_position + Vector2(randf_range(-25.0, 25.0), randf_range(-25.0, 16.0))
		shard.z_index = 7
		get_parent().add_child(shard)
		var travel := Vector2(randf_range(18.0, 52.0) * signf(direction), randf_range(-42.0, -15.0))
		var flight := shard.create_tween().set_parallel(true)
		flight.tween_property(shard, "position", shard.position + travel, randf_range(0.2, 0.34))
		flight.tween_property(shard, "rotation", randf_range(-2.4, 2.4), 0.3)
		flight.chain().tween_property(shard, "modulate:a", 0.0, 0.18)
		flight.chain().tween_callback(shard.queue_free)
