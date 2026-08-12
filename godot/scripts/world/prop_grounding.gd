class_name PropGrounding
extends Node2D

## Integra um prop ao plano físico: sombra de contato, base quebrada e detritos.
## O nó deve ficar na altura exata da superfície, como filho do Area2D do prop.

enum GroundStyle { MARBLE_ROOTS, ARCHIVE_STONE, WIND_RUIN, MEMORY_SOCKET }

@export var footprint := Vector2(42.0, 10.0)
@export var ground_style := GroundStyle.MARBLE_ROOTS
@export var seed := 1
@export var active_glow := false

func _ready() -> void:
	z_index = -1
	queue_redraw()

func _draw() -> void:
	var palette := _palette()
	# Sombra assimétrica e curta: contato, não uma elipse de UI.
	draw_colored_polygon(
		PackedVector2Array([
			Vector2(-footprint.x * 0.58, -2.0),
			Vector2(footprint.x * 0.48, -2.8),
			Vector2(footprint.x * 0.62, 2.0),
			Vector2(-footprint.x * 0.46, 3.2),
		]),
		Color(0.01, 0.012, 0.018, 0.66)
	)
	# Laje/socket parcialmente enterrado.
	draw_colored_polygon(
		PackedVector2Array([
			Vector2(-footprint.x * 0.42, -4.0),
			Vector2(footprint.x * 0.34, -5.0),
			Vector2(footprint.x * 0.48, -1.0),
			Vector2(footprint.x * 0.36, 3.0),
			Vector2(-footprint.x * 0.48, 2.0),
		]),
		palette.base
	)
	draw_line(
		Vector2(-footprint.x * 0.38, -3.7),
		Vector2(footprint.x * 0.3, -4.7),
		palette.edge,
		1.0
	)
	var random := RandomNumberGenerator.new()
	random.seed = seed
	for index in range(7):
		var side := -1.0 if index % 2 == 0 else 1.0
		var x := side * random.randf_range(footprint.x * 0.34, footprint.x * 0.68)
		var size := random.randf_range(1.5, 4.0)
		var y := random.randf_range(-1.0, 4.0)
		draw_colored_polygon(
			PackedVector2Array([
				Vector2(x - size, y),
				Vector2(x, y - size * 0.55),
				Vector2(x + size * 0.8, y + 1.0),
				Vector2(x - size * 0.35, y + size * 0.55),
			]),
			palette.debris
		)
	if ground_style == GroundStyle.MARBLE_ROOTS:
		for side in [-1.0, 1.0]:
			var start := Vector2(side * footprint.x * 0.18, -2.0)
			var middle := Vector2(side * footprint.x * 0.5, 1.0)
			var finish := Vector2(side * footprint.x * 0.72, 4.0)
			draw_polyline(PackedVector2Array([start, middle, finish]), palette.root, 2.0)
	if active_glow:
		draw_arc(Vector2(0.0, -2.0), footprint.x * 0.34, PI, TAU, 18, palette.glow, 1.0)

func _palette() -> Dictionary:
	match ground_style:
		GroundStyle.ARCHIVE_STONE:
			return {
				"base": Color(0.13, 0.12, 0.18, 0.96),
				"edge": Color(0.4, 0.34, 0.5, 0.76),
				"debris": Color(0.2, 0.18, 0.27, 0.94),
				"root": Color(0.16, 0.13, 0.18, 0.9),
				"glow": Color(0.48, 0.34, 0.68, 0.42),
			}
		GroundStyle.WIND_RUIN:
			return {
				"base": Color(0.16, 0.2, 0.23, 0.96),
				"edge": Color(0.5, 0.57, 0.61, 0.72),
				"debris": Color(0.24, 0.29, 0.31, 0.92),
				"root": Color(0.18, 0.2, 0.2, 0.9),
				"glow": Color(0.5, 0.84, 0.84, 0.36),
			}
		GroundStyle.MEMORY_SOCKET:
			return {
				"base": Color(0.2, 0.14, 0.09, 0.96),
				"edge": Color(0.66, 0.43, 0.19, 0.78),
				"debris": Color(0.26, 0.18, 0.11, 0.92),
				"root": Color(0.19, 0.12, 0.08, 0.9),
				"glow": Color(0.94, 0.62, 0.22, 0.46),
			}
		_:
			return {
				"base": Color(0.22, 0.2, 0.16, 0.96),
				"edge": Color(0.53, 0.46, 0.34, 0.76),
				"debris": Color(0.28, 0.24, 0.18, 0.94),
				"root": Color(0.16, 0.11, 0.08, 0.94),
				"glow": Color(0.68, 0.54, 0.28, 0.38),
			}
