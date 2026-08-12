class_name AttackTimeline
extends RefCounted

## Linha do tempo de um golpe: preparação, janela ativa e recuperação.
## Eventos são emitidos uma vez e podem conduzir hitbox, VFX, som e câmera.

const PHASE_STARTUP: StringName = &"startup"
const PHASE_ACTIVE: StringName = &"active"
const PHASE_RECOVERY: StringName = &"recovery"
const PHASE_COMPLETE: StringName = &"complete"

var startup := 0.0
var active := 0.0
var recovery := 0.0
var elapsed := 0.0
var active_started := false
var active_finished := false
var completed := false

func _init(startup_time: float, active_time: float, recovery_time: float) -> void:
	startup = maxf(0.0, startup_time)
	active = maxf(0.01, active_time)
	recovery = maxf(0.0, recovery_time)

func advance(delta: float) -> Dictionary:
	var events := {"active_started": false, "active_ended": false, "finished": false}
	if completed:
		return events
	elapsed += maxf(0.0, delta)
	var active_start := startup
	var active_end := startup + active
	# As flags são a fronteira de idempotência. Comparar apenas `previous <`
	# perdia o início de golpes com startup zero e `finished` era publicado em
	# toda chamada posterior, contrariando o contrato de evento único.
	if not active_started and elapsed >= active_start:
		active_started = true
		events.active_started = true
	if not active_finished and elapsed >= active_end:
		active_finished = true
		events.active_ended = true
	if not completed and elapsed >= total_duration():
		completed = true
		events.finished = true
	return events

func total_duration() -> float:
	return startup + active + recovery

func current_phase() -> StringName:
	if elapsed < startup:
		return PHASE_STARTUP
	if elapsed < startup + active:
		return PHASE_ACTIVE
	if elapsed < total_duration():
		return PHASE_RECOVERY
	return PHASE_COMPLETE

func phase_progress() -> float:
	## Progresso normalizado dentro da fase atual. Esse valor alinha poses,
	## áudio e VFX à mesma janela que governa a hitbox, em vez de inferi-los
	## novamente a partir da duração total do golpe.
	match current_phase():
		PHASE_STARTUP:
			return _normalized_interval(elapsed, 0.0, startup)
		PHASE_ACTIVE:
			return _normalized_interval(elapsed, startup, active)
		PHASE_RECOVERY:
			return _normalized_interval(elapsed, startup + active, recovery)
		_:
			return 1.0

func _normalized_interval(value: float, interval_start: float, duration: float) -> float:
	if duration <= 0.0:
		return 1.0
	return clampf((value - interval_start) / duration, 0.0, 1.0)
