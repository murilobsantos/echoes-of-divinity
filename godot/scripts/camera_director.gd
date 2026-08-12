class_name CameraDirector
extends Camera2D

## Câmara reutilizável para a vertical slice.
##
## A composição não pode depender de offsets aleatórios copiados em cada sala.
## O foco acompanha a direção do Vaso, enquanto impactos usam uma oscilação
## determinística curta: legível, filmável e fácil de balancear.

@export var look_ahead_distance := 72.0
@export var look_ahead_response := 9.0
@export var combat_focus_max_shift := 220.0

var _look_direction := 1.0
var _impact_strength := 0.0
var _impact_remaining := 0.0
var _impact_duration := 0.0
var _impact_phase := 0.0
var _combat_focus: Node2D

func set_look_direction(direction: float) -> void:
	if absf(direction) > 0.01:
		_look_direction = signf(direction)

func set_combat_focus(target: Node2D) -> void:
	_combat_focus = target

func clear_combat_focus() -> void:
	_combat_focus = null

func add_impact(strength: float, duration: float = 0.11) -> void:
	var accessibility := get_node_or_null("/root/Accessibility")
	if accessibility != null:
		strength *= float(accessibility.shake_intensity)
	if strength <= 0.01:
		return
	# Um impacto maior substitui um menor; não cria tremores caóticos empilhados.
	if strength >= _impact_strength or _impact_remaining <= 0.0:
		_impact_strength = strength
		_impact_duration = maxf(duration, 0.01)
		_impact_remaining = _impact_duration
		_impact_phase = 0.0

func _process(delta: float) -> void:
	var horizontal_target := _look_direction * look_ahead_distance
	if is_instance_valid(_combat_focus) and get_parent() is Node2D:
		# Em duelo, a informação crítica é o espaço entre os dois corpos. Metade da
		# distância mantém ambos no quadro sem mover a câmera para o chefe ou tirar
		# autoridade do Vaso; o limite preserva o jogador em separações extremas.
		var owner_position := (get_parent() as Node2D).global_position
		var focus_distance := _combat_focus.global_position.x - owner_position.x
		horizontal_target = clampf(focus_distance * 0.5, -combat_focus_max_shift, combat_focus_max_shift)
	elif _combat_focus != null:
		_combat_focus = null
	var target := Vector2(horizontal_target, 0.0)
	if _impact_remaining > 0.0:
		_impact_remaining = maxf(0.0, _impact_remaining - delta)
		_impact_phase += delta * 92.0
		var envelope := _impact_remaining / _impact_duration
		var jitter := Vector2(sin(_impact_phase * 1.9), cos(_impact_phase * 1.23)) * _impact_strength * envelope
		target += jitter
	elif _impact_strength > 0.0:
		_impact_strength = 0.0
	# Camera2D aplica `offset` depois do clamp nativo de `limit_*`. Em salas da
	# largura exata do viewport isso permitia que 72 px de look-ahead revelassem
	# uma faixa preta fora do fundo, mesmo com limites corretos. Limitamos tanto
	# o alvo quanto o resultado interpolado ao centro de tela realmente disponível.
	target = _clamp_offset_to_limits(target)
	offset = _clamp_offset_to_limits(offset.lerp(target, minf(1.0, look_ahead_response * delta)))

func _clamp_offset_to_limits(candidate: Vector2) -> Vector2:
	if not get_parent() is Node2D:
		return candidate
	var viewport_size := get_viewport_rect().size
	var safe_zoom := Vector2(maxf(absf(zoom.x), 0.001), maxf(absf(zoom.y), 0.001))
	var half_view := viewport_size * 0.5 / safe_zoom
	var base_position := global_position
	return Vector2(
		_clamp_axis_to_limits(candidate.x, base_position.x, float(limit_left), float(limit_right), half_view.x),
		_clamp_axis_to_limits(candidate.y, base_position.y, float(limit_top), float(limit_bottom), half_view.y)
	)

func _clamp_axis_to_limits(candidate: float, base_coordinate: float, lower_limit: float, upper_limit: float, half_extent: float) -> float:
	var minimum_center := lower_limit + half_extent
	var maximum_center := upper_limit - half_extent
	if minimum_center > maximum_center:
		# Uma sala menor que o viewport não possui margem segura para deslocamento.
		return 0.0
	var clamped_base := clampf(base_coordinate, minimum_center, maximum_center)
	return clampf(candidate, minimum_center - clamped_base, maximum_center - clamped_base)
