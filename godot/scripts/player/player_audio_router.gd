class_name PlayerAudioRouter
extends Node

var step_index := 0
var _last_contact_msec := -1000

const CONTACT_DEBOUNCE_MSEC := 35

func play_one_shot(audio_player: AudioStreamPlayer) -> void:
	if audio_player == null or DisplayServer.get_name() == "headless":
		return
	audio_player.stop()
	audio_player.play()

func play_attack_swing(audio_player: AudioStreamPlayer, attack_variant: String, combo_index: int) -> void:
	if audio_player == null:
		return
	# A mesma lâmina ganha leitura sem multiplicar assets: o carregado desce em
	# frequência para comunicar massa, a execução aérea corta mais agudo e o
	# combo básico cresce antes do finalizador. O evento continua no primeiro
	# frame ativo, nunca no input ou em um timer próprio de cada sala.
	match attack_variant:
		"heavy": audio_player.pitch_scale = 0.82
		"air": audio_player.pitch_scale = 1.10
		_:
			audio_player.pitch_scale = [0.98, 1.04, 0.90][clampi(combo_index, 0, 2)]
	play_one_shot(audio_player)

func play_combat_impact(audio_player: AudioStreamPlayer, contact_kind: String, damage: int) -> bool:
	if audio_player == null:
		return false
	# Um golpe de área pode resolver vários corpos no mesmo tick. Reiniciar o
	# mesmo sample para cada alvo produz clique e volume artificial; uma janela
	# curta conserva um impacto coletivo sem esconder contatos posteriores.
	match contact_kind:
		"Divindade": audio_player.pitch_scale = 0.78
		"Ordem": audio_player.pitch_scale = 0.88
		"Memória": audio_player.pitch_scale = 1.04
		_:
			audio_player.pitch_scale = 0.94 + minf(float(damage), 5.0) * 0.018
	var now := Time.get_ticks_msec()
	if now - _last_contact_msec < CONTACT_DEBOUNCE_MSEC:
		return false
	_last_contact_msec = now
	play_one_shot(audio_player)
	return true

func play_hurt(audio_player: AudioStreamPlayer, damage: int) -> void:
	if audio_player == null:
		return
	audio_player.pitch_scale = clampf(1.0 - float(damage) * 0.02, 0.82, 0.98)
	play_one_shot(audio_player)

func is_footstep_frame(animation_name: StringName, frame_index: int, grounded: bool, horizontal_speed: float) -> bool:
	return animation_name == &"walk" and frame_index in [1, 4] and grounded and absf(horizontal_speed) >= 70.0

func on_frame_entered(host: CharacterBody2D, animation_name: StringName, frame_index: int, players: Array[AudioStreamPlayer]) -> void:
	if players.is_empty() or not is_footstep_frame(animation_name, frame_index, host.is_on_floor(), host.velocity.x):
		return
	var step: AudioStreamPlayer = players[step_index % players.size()]
	step_index += 1
	step.pitch_scale = randf_range(0.94, 1.06)
	play_one_shot(step)
