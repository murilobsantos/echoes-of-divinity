class_name SceneTransitionDirector
extends CanvasLayer

## Carregamento de cena coberto por uma transição persistente.
##
## A tela anterior continua viva enquanto ResourceLoader prepara o PackedScene
## em thread. A troca só ocorre sob cobertura total; dois frames da nova cena
## são apresentados ainda cobertos para esconder upload inicial e snap de câmera.

signal transition_started(scene_path: String)
signal transition_finished(scene_path: String)

@export var cover_duration := 0.16
@export var reveal_duration := 0.22
@export var minimum_cover_time := 0.10

var _veil: ColorRect
var _target_path := ""
var _transitioning := false
var _committing := false
var _aborting := false
var _covered_elapsed := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 1000
	_veil = ColorRect.new()
	_veil.name = "SceneVeil"
	_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_veil.color = Color(0.006, 0.008, 0.014, 1.0)
	_veil.mouse_filter = Control.MOUSE_FILTER_STOP
	_veil.modulate.a = 0.0
	_veil.visible = false
	add_child(_veil)
	set_process(false)
	set_process_input(false)

func change_scene(scene_path: String) -> Error:
	if _transitioning:
		return ERR_BUSY
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path, "PackedScene"):
		return ERR_FILE_NOT_FOUND
	var request_error := ResourceLoader.load_threaded_request(scene_path, "PackedScene", true)
	if request_error != OK:
		return request_error
	var feedback := get_node_or_null("/root/FeedbackDirector")
	if feedback != null:
		feedback.cancel_hit_stop()
	_target_path = scene_path
	_transitioning = true
	_committing = false
	_aborting = false
	_covered_elapsed = 0.0
	_veil.visible = true
	_veil.modulate.a = 0.0
	set_process(true)
	set_process_input(true)
	var cover := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	cover.tween_property(_veil, "modulate:a", 1.0, cover_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	transition_started.emit(scene_path)
	return OK

func is_transitioning() -> bool:
	return _transitioning

func _process(delta: float) -> void:
	if not _transitioning or _committing:
		return
	_covered_elapsed += delta
	var progress: Array = []
	var status := ResourceLoader.load_threaded_get_status(_target_path, progress)
	if status in [ResourceLoader.THREAD_LOAD_FAILED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE]:
		_abort_transition("Falha ao carregar cena em thread: %s" % _target_path)
		return
	if status != ResourceLoader.THREAD_LOAD_LOADED:
		return
	if _veil.modulate.a < 0.995 or _covered_elapsed < minimum_cover_time:
		return
	var packed := ResourceLoader.load_threaded_get(_target_path) as PackedScene
	if packed == null:
		_abort_transition("Recurso carregado não é PackedScene: %s" % _target_path)
		return
	_committing = true
	set_process(false)
	_commit_scene.call_deferred(packed)

func _commit_scene(packed: PackedScene) -> void:
	var completed_path := _target_path
	var change_error := get_tree().change_scene_to_packed(packed)
	if change_error != OK:
		_abort_transition("Falha ao trocar cena: erro %s em %s" % [change_error, completed_path])
		return
	# A cena e a câmera precisam concluir _ready antes de revelar o primeiro frame.
	await get_tree().process_frame
	await get_tree().process_frame
	var reveal := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	reveal.tween_property(_veil, "modulate:a", 0.0, reveal_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await reveal.finished
	_reset_transition()
	transition_finished.emit(completed_path)

func _abort_transition(message: String) -> void:
	if _aborting:
		return
	_aborting = true
	_committing = true
	set_process(false)
	push_error(message)
	var reveal := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	reveal.tween_property(_veil, "modulate:a", 0.0, 0.10)
	await reveal.finished
	_reset_transition()

func _reset_transition() -> void:
	_target_path = ""
	_transitioning = false
	_committing = false
	_aborting = false
	_covered_elapsed = 0.0
	_veil.visible = false
	set_process(false)
	set_process_input(false)

func _input(_event: InputEvent) -> void:
	if _transitioning:
		get_viewport().set_input_as_handled()
