class_name PropFrameAnimator
extends Node

## Reproduz uma sequência de texturas sem tocar no transform ou na física.
##
## Props de mundo precisam conservar massa. Por isso este componente altera
## somente `Sprite2D.texture`; posição, escala, rotação, modulate, collision e
## grounding continuam sob responsabilidade da cena autoral.

const FrameLibrary := preload("res://godot/scripts/animation/frame_animation_library.gd")

@export var target_path: NodePath
@export_dir var frame_directory := ""
@export_range(0.06, 0.8, 0.01) var frame_duration := 0.16
@export_range(0.0, 1.0, 0.01) var phase_offset := 0.0
@export var playing := true

var frames: Array[Texture2D] = []
var current_frame := 0
var _elapsed := 0.0
var _target: Sprite2D

func _ready() -> void:
	_target = get_node_or_null(target_path) as Sprite2D
	assert(_target != null, "PropFrameAnimator requires a Sprite2D target")
	assert(not frame_directory.is_empty(), "PropFrameAnimator requires a frame directory")
	frames = FrameLibrary.load_sequence(frame_directory)
	current_frame = mini(floori(phase_offset * float(frames.size())), frames.size() - 1)
	_target.texture = frames[current_frame]

func _process(delta: float) -> void:
	if not playing or frames.size() <= 1 or _target == null or not _target.is_visible_in_tree():
		return
	_elapsed += delta
	while _elapsed >= frame_duration:
		_elapsed -= frame_duration
		current_frame = (current_frame + 1) % frames.size()
		_target.texture = frames[current_frame]

func set_playing(enabled: bool) -> void:
	playing = enabled
	if not playing and _target != null and not frames.is_empty():
		current_frame = 0
		_elapsed = 0.0
		_target.texture = frames[0]
