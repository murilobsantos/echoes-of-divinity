class_name ActorFrameAnimator
extends Node

## Apresentador de frames para atores de combate.
##
## O diretório é um contrato de produção, não uma exigência de placeholder:
## `animation_root/<estado>/00.png`, `01.png`... Clips ausentes preservam a
## textura autoral da cena. Quando a arte final chega, ela entra sem alterar IA,
## colisão, pivô ou timeline física.

signal state_started(state_name: StringName)
signal frame_entered(state_name: StringName, frame_index: int)
signal animation_finished(state_name: StringName)

const FrameLibrary := preload("res://godot/scripts/animation/frame_animation_library.gd")

@export var target_path: NodePath
@export_dir var animation_root := ""
@export var default_state: StringName = &"idle"
@export_range(0.04, 1.0, 0.01) var default_frame_duration := 0.12
@export var looping_states: PackedStringArray = ["idle", "walk", "hover", "watch", "guard"]
## Duração total opcional por estado. Quando definida, é dividida pelo
## número real de frames entregues e mantém a arte alinhada à timeline física.
@export var state_cycle_durations: Dictionary = {}

var current_state: StringName = &""
var current_frame := 0

var _clips: Dictionary = {}
var _elapsed := 0.0
var _finished_emitted := false
var _resume_state: StringName = &""
var _target: Sprite2D
var _fallback_texture: Texture2D

func _ready() -> void:
	_target = get_node_or_null(target_path) as Sprite2D
	assert(_target != null, "ActorFrameAnimator requires a Sprite2D target")
	_fallback_texture = _target.texture
	_discover_clips()
	set_state(default_state, true)

func _process(delta: float) -> void:
	if _target == null or not _target.is_visible_in_tree() or not has_clip(current_state):
		return
	var clip: Dictionary = _clips[current_state]
	var frames: Array = clip.get("frames", [])
	if frames.size() <= 1:
		return
	var frame_duration: float = float(clip.get("frame_duration", default_frame_duration))
	_elapsed += delta
	while _elapsed >= frame_duration:
		_elapsed -= frame_duration
		var next_frame := current_frame + 1
		if next_frame < frames.size():
			_apply_frame(next_frame, frames)
			continue
		if bool(clip.get("loop", false)):
			_apply_frame(0, frames)
			continue
		_apply_frame(frames.size() - 1, frames)
		if not _finished_emitted:
			_finished_emitted = true
			animation_finished.emit(current_state)
		if not _resume_state.is_empty():
			var resume := _resume_state
			_resume_state = &""
			set_state(resume, true)
		return

func register_clip(state_name: StringName, frames: Array[Texture2D], frame_duration: float, loop: bool) -> bool:
	if state_name.is_empty() or frames.is_empty():
		return false
	_clips[state_name] = {
		"frames": frames,
		"frame_duration": maxf(0.01, frame_duration),
		"loop": loop,
	}
	return true

func has_clip(state_name: StringName) -> bool:
	return _clips.has(state_name) and not (_clips[state_name] as Dictionary).get("frames", []).is_empty()

func set_state(state_name: StringName, restart := false) -> void:
	if state_name == current_state and not restart:
		return
	current_state = state_name
	current_frame = 0
	_elapsed = 0.0
	_finished_emitted = false
	if _target != null:
		if has_clip(state_name):
			var frames: Array = (_clips[state_name] as Dictionary).get("frames", [])
			_target.texture = frames[0] as Texture2D
			frame_entered.emit(state_name, 0)
		else:
			_target.texture = _fallback_texture
	state_started.emit(state_name)

func play_one_shot(state_name: StringName, resume_previous := true) -> bool:
	if not has_clip(state_name):
		return false
	_resume_state = current_state if resume_previous else &""
	set_state(state_name, true)
	return true

func clip_duration(state_name: StringName) -> float:
	if not has_clip(state_name):
		return 0.0
	var clip: Dictionary = _clips[state_name]
	var frames: Array = clip.get("frames", [])
	return float(frames.size()) * float(clip.get("frame_duration", default_frame_duration))

func _discover_clips() -> void:
	if animation_root.is_empty():
		return
	var root := DirAccess.open(animation_root)
	if root == null:
		return
	for directory_name in root.get_directories():
		var state_name := StringName(directory_name)
		var frames := FrameLibrary.try_load_sequence(animation_root.path_join(directory_name))
		if frames.is_empty():
			continue
		var frame_duration := default_frame_duration
		var cycle_duration := float(state_cycle_durations.get(directory_name, 0.0))
		if cycle_duration > 0.0:
			frame_duration = cycle_duration / float(frames.size())
		register_clip(state_name, frames, frame_duration, directory_name in looping_states)

func _apply_frame(frame_index: int, frames: Array) -> void:
	current_frame = clampi(frame_index, 0, frames.size() - 1)
	_target.texture = frames[current_frame] as Texture2D
	frame_entered.emit(current_state, current_frame)
