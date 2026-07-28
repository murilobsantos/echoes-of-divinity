class_name CameraDirector
extends Camera2D

## Câmara reutilizável para a vertical slice.
##
## A composição não pode depender de offsets aleatórios copiados em cada sala.
## O foco acompanha a direção do Vaso, enquanto impactos usam uma oscilação
## determinística curta: legível, filmável e fácil de balancear.

@export var look_ahead_distance := 22.0
@export var look_ahead_response := 9.0

var _look_direction := 1.0
var _impact_strength := 0.0
var _impact_remaining := 0.0
var _impact_duration := 0.0
var _impact_phase := 0.0

func set_look_direction(direction: float) -> void:
	if absf(direction) > 0.01:
		_look_direction = signf(direction)

func add_impact(strength: float, duration: float = 0.11) -> void:
	# Um impacto maior substitui um menor; não cria tremores caóticos empilhados.
	if strength >= _impact_strength or _impact_remaining <= 0.0:
		_impact_strength = strength
		_impact_duration = maxf(duration, 0.01)
		_impact_remaining = _impact_duration
		_impact_phase = 0.0

func _process(delta: float) -> void:
	var target := Vector2(_look_direction * look_ahead_distance, 0.0)
	if _impact_remaining > 0.0:
		_impact_remaining = maxf(0.0, _impact_remaining - delta)
		_impact_phase += delta * 92.0
		var envelope := _impact_remaining / _impact_duration
		var jitter := Vector2(sin(_impact_phase * 1.9), cos(_impact_phase * 1.23)) * _impact_strength * envelope
		target += jitter
	elif _impact_strength > 0.0:
		_impact_strength = 0.0
	offset = offset.lerp(target, minf(1.0, look_ahead_response * delta))
