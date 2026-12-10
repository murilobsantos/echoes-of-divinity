class_name PlayerPresentationClock
extends Node

signal animation_changed(animation_name: StringName)
signal frame_entered(animation_name: StringName, frame_index: int)
signal phase_changed(animation_name: StringName, phase: StringName)

# Bandas inclusivas curadas a partir das sequências autorais. Proporções
# genéricas falhavam especialmente no ataque aéreo: o impacto existia nos
# quadros 3–5, mas o runtime nunca avançava além do quadro 2.
const ATTACK_FRAME_BANDS := {
	"attack_1": {
		&"startup": Vector2i(0, 1),
		&"active": Vector2i(2, 3),
		&"recovery": Vector2i(4, 5),
	},
	"attack_2": {
		&"startup": Vector2i(0, 1),
		&"active": Vector2i(2, 3),
		&"recovery": Vector2i(4, 4),
	},
	"finisher": {
		&"startup": Vector2i(0, 1),
		&"active": Vector2i(2, 4),
		&"recovery": Vector2i(5, 6),
	},
	"charged_attack": {
		&"startup": Vector2i(0, 1),
		&"active": Vector2i(2, 3),
		&"recovery": Vector2i(4, 5),
	},
	"titan_jump": {
		&"startup": Vector2i(0, 2),
		&"active": Vector2i(3, 5),
		# 6–7 contêm apenas resíduos do impacto; exibi-los como corpo faria o
		# Vaso desaparecer antes de recuperar o controle.
		&"recovery": Vector2i(5, 5),
	},
}

var current_animation: StringName = &""
var current_frame := -1
var current_phase: StringName = &""

func loop_index(elapsed: float, duration: float, frame_count: int) -> int:
	if frame_count <= 1 or duration <= 0.0:
		return 0
	return clampi(int(floor(fmod(maxf(0.0, elapsed), duration) / duration * frame_count)), 0, frame_count - 1)

func one_shot_index(elapsed: float, duration: float, frame_count: int) -> int:
	if frame_count <= 1 or duration <= 0.0:
		return 0
	return clampi(int(floor(minf(maxf(0.0, elapsed) / duration, 0.999) * frame_count)), 0, frame_count - 1)

func update(host: CharacterBody2D, delta: float) -> void:
	var animation_name: StringName = &"idle"
	var frames: Array = host._frames("idle")
	var cadence := 1.2
	var animation_elapsed: float = host.action_elapsed
	var target_scale := Vector2.ONE
	var target_position: Vector2 = host._base_sprite_position
	var target_rotation := 0.0
	var idle_ritual_elapsed := fmod(host.action_elapsed, 6.0)
	if host.state == host.PlayerState.IDLE and idle_ritual_elapsed >= 4.8:
		animation_name = &"idle_advanced"
		frames = host._frames("idle_advanced")
		animation_elapsed = idle_ritual_elapsed - 4.8
	elif host.state == host.PlayerState.WALK:
		animation_name = &"walk"
		frames = host._frames("walk")
		cadence = 0.52
	elif host.state == host.PlayerState.ATTACK:
		animation_name = StringName(current_attack_animation(host))
		frames = current_attack_frames(host)
		cadence = host.attack_timeline.total_duration() if host.attack_timeline != null else host.ATTACK_TIMES[host.combo_index]
		var pose := attack_pose_profile(host)
		target_position += pose["position"]
		target_scale = pose["scale"]
		target_rotation = pose["rotation"]
	elif host.state == host.PlayerState.ECHO_CAST:
		animation_name = &"idle_advanced" if host._echo_cast_name == "Memória" else &"stage_2_rite"
		frames = host._frames(String(animation_name))
		cadence = host.DIVINE_MANIFESTATION_CAST_TIME if host._echo_cast_name == "Divindade" else host.ECHO_CAST_TIME
		var cast_progress := clampf(host.action_elapsed / cadence, 0.0, 1.0)
		var pulse := sin(cast_progress * PI)
		target_position += Vector2(-4.0 * host.facing * pulse, -2.0 * pulse)
		target_scale = Vector2(1.0 + pulse * 0.06, 1.0 - pulse * 0.025)
		target_rotation = -0.025 * host.facing * pulse if host._echo_cast_name == "Ordem" else 0.018 * host.facing * pulse
	elif host.state == host.PlayerState.DASH:
		animation_name = &"echo_passage" if host._echo_passage_active else &"dash"
		frames = host._frames(String(animation_name))
		cadence = host.DASH_TIME
		target_scale = Vector2(1.14, 0.9)
	elif host.state == host.PlayerState.HURT:
		animation_name = &"hurt"
		frames = host._frames("hurt")
		cadence = host.HURT_TIME
		target_scale = Vector2(0.96, 1.04)
	elif host.state == host.PlayerState.PARRY:
		animation_name = &"parry"
		frames = host._frames("parry")
		cadence = host.PARRY_TIME
		target_scale = Vector2(0.98, 1.02)
	elif host.state == host.PlayerState.JUMP_START:
		animation_name = &"jump_start"
		frames = host._frames("jump_start")
		cadence = host.JUMP_START_TIME
		target_scale = Vector2(1.04, 0.96)
	elif host.state == host.PlayerState.RISE:
		# O quadro de ápice existe no set autoral mas nunca era exibido: perto
		# do topo do salto (|vy| pequeno) o corpo suspende um instante — a
		# leitura de "flutuar no ápice" antes de cair (Fase 2/assets).
		if host._mobility_visual.is_empty() and absf(host.velocity.y) < 70.0:
			animation_name = &"apex"
			frames = host._frames("apex")
			cadence = 0.12
		else:
			animation_name = StringName(host._mobility_visual if not host._mobility_visual.is_empty() else "rise")
			frames = host._frames(String(animation_name))
			cadence = 0.46 if not host._mobility_visual.is_empty() else 0.28
		target_scale = Vector2(0.98, 1.02)
	elif host.state == host.PlayerState.FALL:
		if host._mobility_visual.is_empty() and absf(host.velocity.y) < 70.0:
			animation_name = &"apex"
			frames = host._frames("apex")
			cadence = 0.12
		else:
			animation_name = StringName(host._mobility_visual if not host._mobility_visual.is_empty() else "fall")
			frames = host._frames(String(animation_name))
			cadence = 0.46 if not host._mobility_visual.is_empty() else 0.3
		target_scale = Vector2(1.02, 0.98)
	elif host.state == host.PlayerState.LAND:
		animation_name = &"land"
		frames = host._frames("land")
		cadence = host.LANDING_TIME
		target_scale = Vector2(1.06, 0.94)
	elif host.state == host.PlayerState.DEAD:
		animation_name = &"death"
		frames = host._frames("death")
		cadence = 0.56
	if host._stage_rite_elapsed >= 0.0:
		animation_name = &"stage_2_rite"
		frames = host._frames("stage_2_rite")
		cadence = 1.2
		animation_elapsed = host._stage_rite_elapsed
		target_position = host._base_sprite_position
		target_scale = Vector2.ONE
		target_rotation = 0.0
	var frame_index: int
	if host._stage_rite_elapsed >= 0.0:
		frame_index = one_shot_index(animation_elapsed, cadence, frames.size())
	elif host.state == host.PlayerState.ATTACK:
		frame_index = attack_frame_index(host)
	elif host.state == host.PlayerState.DEAD or host.state == host.PlayerState.PARRY:
		frame_index = one_shot_index(host.action_elapsed, cadence, frames.size())
	else:
		frame_index = loop_index(animation_elapsed, cadence, frames.size())
	frame_index = clampi(frame_index, 0, frames.size() - 1)
	var physical_phase: StringName = host.attack_timeline.current_phase() if host.state == host.PlayerState.ATTACK and host.attack_timeline != null else &""
	_publish_presentation(animation_name, frame_index, physical_phase)
	host.sprite.texture = frames[frame_index]
	host.sprite.flip_h = host.facing < 0.0
	host.vfx_sockets.scale.x = -1.0 if host.facing < 0.0 else 1.0
	host.sprite.position = host.sprite.position.lerp(target_position, minf(1.0, delta * 24.0))
	host.sprite.scale = host.sprite.scale.lerp(target_scale * host.VISUAL_SCALE, minf(1.0, delta * 22.0))
	host.sprite.rotation = lerpf(host.sprite.rotation, target_rotation, minf(1.0, delta * 26.0))

func _publish_presentation(animation_name: StringName, frame_index: int, physical_phase: StringName) -> void:
	if animation_name != current_animation:
		current_animation = animation_name
		current_frame = -1
		current_phase = &""
		animation_changed.emit(animation_name)
	if physical_phase != current_phase:
		current_phase = physical_phase
		if not physical_phase.is_empty():
			phase_changed.emit(animation_name, physical_phase)
	if frame_index != current_frame:
		current_frame = frame_index
		frame_entered.emit(animation_name, frame_index)

func current_attack_frames(host: CharacterBody2D) -> Array:
	return host._frames(current_attack_animation(host))

func current_attack_animation(host: CharacterBody2D) -> String:
	if host.attack_variant == "air":
		return "titan_jump"
	if host.attack_variant == "heavy":
		return "charged_attack"
	if host.combo_index >= 2:
		return "finisher"
	if host.combo_index == 1:
		return "attack_2"
	return "attack_1"

func attack_frame_index(host: CharacterBody2D) -> int:
	if host.attack_timeline == null:
		return 0
	var attack_frames := current_attack_frames(host)
	var frame_count := attack_frames.size()
	if frame_count <= 1:
		return 0
	var animation_name := current_attack_animation(host)
	var profile: Dictionary = ATTACK_FRAME_BANDS.get(animation_name, {})
	var phase: StringName = host.attack_timeline.current_phase()
	if phase == &"complete":
		return frame_count - 1
	var fallback := Vector2i(0, frame_count - 1)
	var band: Vector2i = profile.get(phase, fallback)
	var first := clampi(band.x, 0, frame_count - 1)
	var last := clampi(band.y, first, frame_count - 1)
	var span := last - first + 1
	return first + mini(floori(host.attack_timeline.phase_progress() * float(span)), span - 1)

func attack_pose_profile(host: CharacterBody2D) -> Dictionary:
	if host.attack_timeline == null:
		return {"position": Vector2.ZERO, "scale": Vector2.ONE, "rotation": 0.0}
	var offset := Vector2.ZERO
	var pose_scale := Vector2.ONE
	var pose_rotation := 0.0
	var phase: StringName = host.attack_timeline.current_phase()
	var phase_progress: float = host.attack_timeline.phase_progress()
	if phase == &"startup":
		var anticipation := phase_progress
		var recoil: float = 5.0 + host.combo_index * 1.5
		if host.attack_variant == "heavy":
			recoil = 9.0
			pose_scale = Vector2(0.94, 1.045).lerp(Vector2(1.04, 0.96), anticipation)
		else:
			pose_scale = Vector2(0.98, 1.02)
		offset = Vector2(-host.facing * recoil * anticipation, 1.5 * anticipation)
		pose_rotation = -host.facing * (0.018 + host.combo_index * 0.006) * anticipation
	elif phase == &"active":
		var strike := phase_progress
		var reach: float = 8.0 + host.combo_index * 2.5
		if host.attack_variant == "heavy":
			reach = 15.0
			pose_scale = Vector2(1.12, 0.92)
			pose_rotation = -host.facing * 0.065
		elif host.attack_variant == "air":
			reach = 5.0
			pose_scale = Vector2(0.94, 1.1)
			pose_rotation = host.facing * 0.04
		else:
			pose_scale = Vector2(1.045 + host.combo_index * 0.018, 0.97 - host.combo_index * 0.012)
			pose_rotation = host.facing * host.ATTACK_POSE_ROTATIONS[host.combo_index]
		offset = Vector2(host.facing * reach * sin(strike * PI * 0.72), -2.0 - host.combo_index)
	else:
		var recovery_progress := phase_progress
		var settle := 1.0 - recovery_progress
		offset = Vector2(host.facing * (5.0 + host.combo_index) * settle, 2.0 * settle)
		pose_scale = Vector2(1.0 + 0.025 * settle, 1.0 - 0.018 * settle)
		pose_rotation = host.facing * 0.018 * settle
	return {"position": offset, "scale": pose_scale, "rotation": pose_rotation}
