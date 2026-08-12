extends SceneTree

const ORDER := preload("res://assets/ui/echo-order-sigil-v1.png")
const MEMORY := preload("res://assets/ui/echo-memory-sigil-v1.png")
const FREEDOM := preload("res://assets/ui/echo-freedom-sigil-v1.png")

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _validate_actor_clips(actor_animator: ActorFrameAnimator, actor_label: String, clip_contracts: Dictionary) -> void:
	for state_name: StringName in clip_contracts:
		var state_contract: Array = clip_contracts[state_name]
		var expected_frames: int = state_contract[0]
		var expected_duration: float = state_contract[1]
		_expect(actor_animator.has_clip(state_name), "%s não descobriu o clip aprovado %s" % [actor_label, state_name])
		_expect(is_equal_approx(actor_animator.clip_duration(state_name), expected_duration), "%s de %s não respeita a timeline física" % [state_name, actor_label])
		var state_frames: Array = (actor_animator._clips.get(state_name, {}) as Dictionary).get("frames", [])
		_expect(state_frames.size() == expected_frames, "%s de %s possui contagem não curada" % [state_name, actor_label])
		for frame_index in range(state_frames.size()):
			var frame_texture := state_frames[frame_index] as Texture2D
			var frame_image := frame_texture.get_image()
			_expect(frame_texture.get_size() == Vector2(128, 128), "%s de %s rompe canvas no quadro %d" % [state_name, actor_label, frame_index])
			_expect(frame_image.detect_alpha() != Image.ALPHA_NONE and frame_image.get_pixel(0, 0).a < 0.01, "%s de %s perde alpha no quadro %d" % [state_name, actor_label, frame_index])

func _run() -> void:
	FrameAnimationLibrary.clear_cache()
	var sequence_path := "res://assets/props/animated/rootbound-reliquary-altar/idle"
	var first_load := FrameAnimationLibrary.load_sequence(sequence_path)
	var second_load := FrameAnimationLibrary.load_sequence(sequence_path)
	var approved_count := second_load.size()
	first_load.pop_back()
	_expect(second_load.size() == approved_count and approved_count == 5, "cache compartilha array mutável entre consumidores")
	_expect(first_load[0] == second_load[0], "cache duplicou Resources em vez de compartilhar texturas")
	var cached_before_missing := FrameAnimationLibrary.cached_sequence_count()
	_expect(FrameAnimationLibrary.try_load_sequence("res://assets/sprites/enemy_archetypes/folha_ainda_pendente").is_empty(), "slot ausente inventou frames")
	_expect(FrameAnimationLibrary.cached_sequence_count() == cached_before_missing, "diretório ausente foi cacheado e bloqueia hot-import futuro")

	var stage := Node2D.new()
	get_root().add_child(stage)
	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = ORDER
	stage.add_child(sprite)
	var animator := ActorFrameAnimator.new()
	animator.name = "Animator"
	animator.target_path = NodePath("../Sprite")
	animator.default_state = &"idle"
	stage.add_child(animator)
	await process_frame

	var entered_frames: Array[int] = []
	var finished_states: Array[StringName] = []
	animator.frame_entered.connect(func(_state: StringName, frame: int): entered_frames.append(frame))
	animator.animation_finished.connect(func(state: StringName): finished_states.append(state))

	var attack_frames: Array[Texture2D] = [ORDER, MEMORY]
	_expect(animator.register_clip(&"attack", attack_frames, 0.05, false), "clip válido foi rejeitado")
	animator.set_state(&"attack")
	_expect(sprite.texture == ORDER and animator.current_frame == 0, "estado não aplica primeiro quadro imediatamente")
	animator._process(0.06)
	_expect(sprite.texture == MEMORY and animator.current_frame == 1, "relógio não avança quadro")
	animator._process(0.06)
	_expect(finished_states == [&"attack"] and sprite.texture == MEMORY, "one-shot não encerra sustentando follow-through")

	var idle_frames: Array[Texture2D] = [ORDER, MEMORY]
	var hurt_frames: Array[Texture2D] = [FREEDOM, MEMORY]
	animator.register_clip(&"idle", idle_frames, 0.05, true)
	animator.register_clip(&"hurt", hurt_frames, 0.05, false)
	animator.set_state(&"idle")
	_expect(animator.play_one_shot(&"hurt"), "one-shot registrado não inicia")
	animator._process(0.11)
	_expect(animator.current_state == &"idle" and sprite.texture == ORDER, "one-shot não retorna ao estado anterior")

	animator.set_state(&"arte_ainda_ausente")
	_expect(sprite.texture == ORDER and not animator.has_clip(&"arte_ainda_ausente"), "slot sem arte substitui a pose aprovada")
	_expect(entered_frames.has(1), "evento de quadro não foi publicado")

	for scene_path in [
		"res://godot/scenes/actors/blind_oracle.tscn",
		"res://godot/scenes/actors/marble_harpy.tscn",
		"res://godot/scenes/actors/stele_bearer.tscn",
	]:
		var actor := (load(scene_path) as PackedScene).instantiate()
		stage.add_child(actor)
		await process_frame
		var actor_animator := actor.get_node_or_null("FrameAnimator") as ActorFrameAnimator
		_expect(actor_animator != null, "%s sem controlador de frames" % scene_path)
		_expect(actor_animator != null and not actor_animator.animation_root.is_empty(), "%s sem socket de diretório autoral" % scene_path)
		_expect(actor.get_node("Sprite2D").texture != null, "%s perdeu pose aprovada enquanto clips estão pendentes" % scene_path)
		if scene_path.ends_with("blind_oracle.tscn"):
			_validate_actor_clips(actor_animator, "Oráculo", {
				&"watch": [3, 0.9],
				&"foretell": [5, 0.72],
				&"recover": [5, 0.8],
				&"stagger": [5, 0.68],
				&"hurt": [4, 0.28],
				&"defeated": [5, 0.72],
			})
			actor_animator.set_state(&"watch", true)
			var first_watch_texture: Texture2D = actor.get_node("Sprite2D").texture
			actor_animator._process(0.31)
			_expect(actor.get_node("Sprite2D").texture != first_watch_texture, "watch aprovado do Oráculo permanece congelado no runtime")
		if scene_path.ends_with("marble_harpy.tscn"):
			_validate_actor_clips(actor_animator, "Harpia", {
				&"hover": [5, 0.9],
				&"tell": [3, 0.48],
				&"dive": [5, 0.44],
				&"recover": [5, 0.72],
				&"stagger": [5, 0.68],
				&"stagger_recover": [5, 0.52],
				&"hurt": [5, 0.24],
			})
			actor_animator.set_state(&"hover", true)
			var first_hover_texture: Texture2D = actor.get_node("Sprite2D").texture
			actor_animator._process(0.19)
			_expect(actor.get_node("Sprite2D").texture != first_hover_texture, "hover aprovado permanece congelado no runtime")
		if scene_path.ends_with("stele_bearer.tscn"):
			_validate_actor_clips(actor_animator, "Portador", {
				&"guard": [5, 1.0],
				&"walk": [5, 0.9],
				&"slam": [7, 1.72],
				&"broken": [4, 0.68],
				&"hurt": [4, 0.25],
				&"defeated": [5, 0.7],
			})
			actor_animator.set_state(&"walk", true)
			var first_walk_texture: Texture2D = actor.get_node("Sprite2D").texture
			actor_animator._process(0.19)
			_expect(actor.get_node("Sprite2D").texture != first_walk_texture, "walk aprovado do Portador permanece congelado no runtime")
		actor.queue_free()
		await process_frame

	stage.queue_free()
	await process_frame
	if failures.is_empty():
		print("PASS actor_frame_animator_test: clips opcionais, eventos e one-shots")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL actor_frame_animator_test: %s" % failure)
	quit(1)
