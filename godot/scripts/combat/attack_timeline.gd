class_name AttackTimeline
extends RefCounted

## Linha do tempo de um golpe: preparação, janela ativa e recuperação.
## Eventos são emitidos uma vez e podem conduzir hitbox, VFX, som e câmera.

var startup := 0.0
var active := 0.0
var recovery := 0.0
var elapsed := 0.0
var active_started := false
var active_finished := false

func _init(startup_time: float, active_time: float, recovery_time: float) -> void:
	startup = maxf(0.0, startup_time)
	active = maxf(0.01, active_time)
	recovery = maxf(0.0, recovery_time)

func advance(delta: float) -> Dictionary:
	var previous := elapsed
	elapsed += delta
	var active_start := startup
	var active_end := startup + active
	var events := {"active_started": false, "active_ended": false, "finished": false}
	if not active_started and previous < active_start and elapsed >= active_start:
		active_started = true
		events.active_started = true
	if not active_finished and previous < active_end and elapsed >= active_end:
		active_finished = true
		events.active_ended = true
	if elapsed >= total_duration():
		events.finished = true
	return events

func total_duration() -> float:
	return startup + active + recovery
