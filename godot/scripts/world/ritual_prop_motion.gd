class_name RitualPropMotion
extends Node2D

## Movimento secundário reutilizável para props rituais estáticos.
##
## A arquitetura nunca é deslocada: apenas energia, fuligem e pequenos
## fragmentos luminosos se movem. Isso preserva peso e contato com o cenário,
## evitando o aspecto de ícone flutuante que os primeiros protótipos tinham.

@export var accent_color := Color(0.32, 0.86, 0.94, 0.82)
@export var secondary_color := Color(0.92, 0.58, 0.2, 0.56)
@export var emission_offset := Vector2(0.0, -18.0)
@export var emission_size := Vector2(30.0, 30.0)
@export_range(2, 12, 1) var mote_count := 6
@export_range(0.15, 2.0, 0.05) var rise_speed := 0.55
@export_range(0.1, 2.0, 0.05) var pulse_speed := 0.8
@export_range(0, 9999, 1) var seed := 1
@export var show_ritual_ticks := true

var _elapsed := 0.0
var _phases := PackedFloat32Array()

func _ready() -> void:
	for index in range(mote_count):
		_phases.append(fposmod(float(seed * 37 + index * 61) * 0.0137, 1.0))
	queue_redraw()

func _process(delta: float) -> void:
	_elapsed = fposmod(_elapsed + delta, 120.0)
	queue_redraw()

func _draw() -> void:
	var pulse := 0.5 + sin(_elapsed * pulse_speed * TAU) * 0.5
	var center := emission_offset.round()
	# Reflexo baixo e interrompido: uma inscrição de mundo, não um círculo de UI.
	if show_ritual_ticks:
		var half_width := floorf(emission_size.x * 0.36)
		var tick_color := secondary_color
		tick_color.a *= 0.35 + pulse * 0.34
		draw_rect(Rect2(center + Vector2(-half_width, emission_size.y * 0.36), Vector2(half_width * 0.55, 1.0)), tick_color)
		draw_rect(Rect2(center + Vector2(half_width * 0.45, emission_size.y * 0.36), Vector2(half_width * 0.55, 1.0)), tick_color)
		draw_rect(Rect2(center + Vector2(-1.0, emission_size.y * 0.36 - 2.0), Vector2(2.0, 2.0)), accent_color * Color(1.0, 1.0, 1.0, 0.45 + pulse * 0.35))

	for index in range(mote_count):
		var phase := fposmod(_phases[index] + _elapsed * rise_speed * (0.105 + float(index % 3) * 0.013), 1.0)
		var lateral := sin(phase * TAU + float(index) * 1.71) * emission_size.x * (0.18 + float(index % 2) * 0.08)
		var position := center + Vector2(lateral, emission_size.y * 0.5 - phase * emission_size.y)
		position = position.round()
		var fade := sin(phase * PI)
		var color := accent_color if index % 3 else secondary_color
		color.a *= fade * (0.42 + pulse * 0.32)
		var pixel_size := Vector2(2.0, 2.0) if index % 4 == 0 else Vector2(1.0, 2.0)
		draw_rect(Rect2(position, pixel_size), color)
