extends SceneTree

const PROMETHEAN_SCENE := preload("res://godot/scenes/world/promethean_pendulum.tscn")
const ORDER_BRIDGE_SCENE := preload("res://godot/scenes/world/order_seal_bridge.tscn")
const ALTAR_SCENE := preload("res://godot/scenes/world/progression_altar.tscn")
const GARDENS_SCENE := preload("res://godot/scenes/gardens_dead.tscn")

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _check_animator(root: Node, animator_path: NodePath, target_path: NodePath, label: String) -> void:
	var animator := root.get_node(animator_path) as PropFrameAnimator
	var target := root.get_node(target_path) as Sprite2D
	_expect(animator != null, "%s não possui PropFrameAnimator" % label)
	_expect(target != null, "%s não possui Sprite2D alvo" % label)
	if animator == null or target == null:
		return
	_expect(animator.frames.size() == 5, "%s não carregou os cinco quadros aprovados" % label)
	if animator.frames.is_empty():
		return
	var transform_before := target.transform
	var first_texture := target.texture
	var foot_pixel := animator.frames[0].get_image().get_used_rect().end.y
	for frame in animator.frames:
		_expect(
			frame.get_image().get_used_rect().end.y == foot_pixel,
			"%s altera a linha de contato entre quadros" % label
		)
	var branch: Node = target
	while branch != null and branch != root.get_parent():
		if branch is CanvasItem:
			(branch as CanvasItem).show()
		branch = branch.get_parent()
	animator._process(animator.frame_duration + 0.01)
	_expect(target.texture != first_texture, "%s não avança sua textura" % label)
	_expect(target.transform == transform_before, "%s moveu posição, escala ou rotação ao animar" % label)

func _run() -> void:
	var stage := Node2D.new()
	get_root().add_child(stage)

	var promethean := PROMETHEAN_SCENE.instantiate()
	stage.add_child(promethean)
	var order_bridge := ORDER_BRIDGE_SCENE.instantiate()
	stage.add_child(order_bridge)
	var altar := ALTAR_SCENE.instantiate()
	stage.add_child(altar)
	# Extrai o relicário antes de adicionar a sala à árvore. Assim o contrato não
	# depende de um save onde esse colecionável talvez já tenha sido recolhido.
	var gardens := GARDENS_SCENE.instantiate()
	var memory_shard := gardens.get_node("World/MemoryShard")
	memory_shard.get_parent().remove_child(memory_shard)
	memory_shard.owner = null
	stage.add_child(memory_shard)
	gardens.free()
	await process_frame

	_check_animator(promethean, "Weight/FrameAnimator", "Weight/Censer", "incensário de Prometeu")
	_check_animator(order_bridge, "BrokenState/DormantFrameAnimator", "BrokenState/DormantKeystone", "pedra-chave dormente")
	_check_animator(order_bridge, "MaterializedBody/OrderLines/AwakenedFrameAnimator", "MaterializedBody/OrderLines/AwakenedKeystone", "pedra-chave desperta")
	_check_animator(altar, "FrameAnimator", "AltarVisual", "altar de progressão")
	_check_animator(memory_shard, "FrameAnimator", "Relic", "relicário de Memória")
	stage.free()

	if failures.is_empty():
		print("PASS prop_frame_animation_test: loops autorais preservam transform e contato")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL prop_frame_animation_test: %s" % failure)
	quit(1)
