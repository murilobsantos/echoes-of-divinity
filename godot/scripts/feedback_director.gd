extends Node

## Contrato global de impacto.
##
## O congelamento é medido em tempo real e não em tempo de jogo; caso
## contrário, reduzir `time_scale` também alongaria o próprio hitstop. Golpes
## sobrepostos só renovam a pausa quando trazem uma sensação mais forte.

var _restore_timer: Timer
var _active_scale := 1.0

func _ready() -> void:
	# Hit-stop pertence ao relógio real. O diretor e seu timer precisam continuar
	# processando mesmo se a pausa for aberta no mesmo frame de um impacto.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_restore_timer = Timer.new()
	_restore_timer.one_shot = true
	_restore_timer.ignore_time_scale = true
	_restore_timer.process_mode = Node.PROCESS_MODE_ALWAYS
	_restore_timer.process_callback = Timer.TIMER_PROCESS_IDLE
	_restore_timer.timeout.connect(_restore_time_scale)
	add_child(_restore_timer)

func hit_stop(real_duration: float, slow_scale: float = 0.06) -> void:
	if real_duration <= 0.0:
		return
	var remaining := _restore_timer.time_left if not _restore_timer.is_stopped() else 0.0
	if real_duration <= remaining and slow_scale >= _active_scale:
		return
	_active_scale = minf(_active_scale, clampf(slow_scale, 0.01, 1.0))
	Engine.time_scale = _active_scale
	_restore_timer.start(maxf(real_duration, remaining))

func _restore_time_scale() -> void:
	Engine.time_scale = 1.0
	_active_scale = 1.0

func cancel_hit_stop() -> void:
	if is_instance_valid(_restore_timer):
		_restore_timer.stop()
	_active_scale = 1.0
	Engine.time_scale = 1.0

func _exit_tree() -> void:
	Engine.time_scale = 1.0
