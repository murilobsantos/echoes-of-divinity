class_name VitalBarPresenter
extends Node

## Apresenta uma perda de vitalidade em duas camadas. A barra principal sempre
## obedece ao estado de gameplay no mesmo frame; a camada residual segura o
## valor anterior por um instante e então o alcança. Assim o jogador lê quanto
## perdeu sem introduzir latência na informação que afeta suas decisões.

@export_node_path("ProgressBar") var immediate_path: NodePath
@export_node_path("ProgressBar") var trail_path: NodePath
@export_range(0.0, 1.0, 0.01) var loss_hold_seconds := 0.16
@export_range(0.01, 1.5, 0.01) var loss_fall_seconds := 0.34

@onready var immediate: ProgressBar = get_node(immediate_path)
@onready var trail: ProgressBar = get_node(trail_path)

var _initialized := false
var _trail_tween: Tween

func set_vital(current: int, maximum: int) -> void:
	var safe_maximum := maxi(maximum, 1)
	var target := clampi(current, 0, safe_maximum)
	var previous_immediate := float(immediate.value)
	var maximum_changed := not is_equal_approx(immediate.max_value, float(safe_maximum))

	immediate.max_value = safe_maximum
	trail.max_value = safe_maximum

	if not _initialized or maximum_changed or target >= previous_immediate:
		_cancel_trail_tween()
		immediate.value = target
		trail.value = target
		_initialized = true
		return

	# Dano: o valor autoritativo muda já; somente a memória visual fica para
	# trás. Golpes sucessivos retomam do ponto atual do rastro em vez de fazê-lo
	# saltar de volta ao valor mais antigo.
	immediate.value = target
	_cancel_trail_tween()
	_trail_tween = trail.create_tween()
	if loss_hold_seconds > 0.0:
		_trail_tween.tween_interval(loss_hold_seconds)
	_trail_tween.tween_property(trail, "value", float(target), loss_fall_seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func snap_to(current: int, maximum: int) -> void:
	_cancel_trail_tween()
	var safe_maximum := maxi(maximum, 1)
	var target := clampi(current, 0, safe_maximum)
	immediate.max_value = safe_maximum
	trail.max_value = safe_maximum
	immediate.value = target
	trail.value = target
	_initialized = true

func _cancel_trail_tween() -> void:
	if _trail_tween != null and _trail_tween.is_valid():
		_trail_tween.kill()
	_trail_tween = null
