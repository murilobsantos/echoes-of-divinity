extends SceneTree

## Servo Acorrentado + Arqueiro de Bronze (GameLab, 2026-12-11).
## Contrato mínimo dos dois inimigos novos: clips carregados, HP e dano
## declarados, ataque corpo a corpo do Servo e flecha do Arqueiro, morte
## por quadros com o entulho parado no último quadro.

const ServantScene := preload("res://godot/scenes/actors/servant.tscn")
const ArcherScene := preload("res://godot/scenes/actors/archer.tscn")

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _run() -> void:
	var stage := Node2D.new()
	get_root().add_child(stage)
	var servant = ServantScene.instantiate()
	var archer = ArcherScene.instantiate()
	stage.add_child(servant)
	stage.add_child(archer)
	await process_frame

	# Clips: os dois têm walk/attack/death nas pastas do GameLab.
	for actor_case in [
		[servant, "Servo"], [archer, "Arqueiro"],
	]:
		var actor: Node = actor_case[0]
		var label: String = actor_case[1]
		var animator: ActorFrameAnimator = actor.get_node("FrameAnimator")
		_expect(animator.has_clip(&"walk"), "%s sem clip walk" % label)
		_expect(animator.has_clip(&"attack"), "%s sem clip attack" % label)
		_expect(animator.has_clip(&"death"), "%s sem clip death" % label)
		_expect(animator.has_clip(&"walk") and animator.current_state == &"walk", "%s não começa em walk" % label)

	_expect(servant.maximum_health == 6 and servant.health == 6, "Servo não tem HP 6")
	_expect(archer.maximum_health == 4 and archer.health == 4, "Arqueiro não tem HP 4")

	# Servo: jogador no alcance vira ataque; o golpe cai em 0,60/1,00.
	var servant_target := CharacterBody2D.new()
	stage.add_child(servant_target)
	servant.player = servant_target
	servant_target.global_position = servant.global_position + Vector2(60.0, 0.0)
	servant.state = "walk"
	servant._physics_process(0.01)
	_expect(servant.state == "attack", "Servo não entra em ataque com o jogador a 60 px")
	var servant_executions: Array[String] = []
	servant.attack_executed.connect(func(): servant_executions.append("chain"))
	servant.state_elapsed = 0.59
	servant.attack_struck = false
	servant._physics_process(0.02)
	_expect(servant.attack_struck and servant_executions == ["chain"], "Servo não executa o golpe em 0,60 s")
	servant.attack_hitbox.cancel_strike()
	servant.state = "walk"

	# Servo: dano reduz HP e a morte é por quadros (entulho fica).
	servant.invulnerability_remaining = 0.0
	servant.take_hit(1.0, 2)
	_expect(servant.health == 4, "Servo não perde 2 de HP no golpe")
	servant.invulnerability_remaining = 0.0
	servant.take_hit(1.0, 4)
	_expect(servant.is_defeated and servant.state == "defeated", "Servo não morre ao zerar o HP")
	_expect(servant.get_node("FrameAnimator").current_state == &"death", "Servo não entra no clip death")

	# Arqueiro: jogador a 200 px vira mira; a flecha sai em 0,55/1,00.
	var archer_target := CharacterBody2D.new()
	stage.add_child(archer_target)
	archer.player = archer_target
	archer_target.global_position = archer.global_position + Vector2(200.0, 0.0)
	archer.state = "walk"
	archer._physics_process(0.01)
	_expect(archer.state == "aim", "Arqueiro não mira com o jogador a 200 px")
	var archer_shots: Array[String] = []
	archer.shot_fired.connect(func(): archer_shots.append("arrow"))
	archer.state_elapsed = 0.54
	archer.shot_released = false
	archer._physics_process(0.02)
	_expect(archer.shot_released and archer_shots == ["arrow"], "Arqueiro não dispara em 0,55 s")
	var arrow := stage.get_node_or_null("Arrow")
	_expect(arrow != null, "Arqueiro não criou a flecha na cena")
	if arrow != null:
		_expect(arrow.direction.x > 0.0, "Flecha do Arqueiro não voa em direção ao jogador")
		arrow.queue_free()

	# Arqueiro: perto demais, recua em vez de atirar.
	archer.state = "walk"
	archer.state_elapsed = 0.0
	archer_target.global_position = archer.global_position + Vector2(40.0, 0.0)
	archer._physics_process(0.01)
	_expect(archer.state == "walk" and archer.velocity.x < 0.0, "Arqueiro não recua com o jogador a 40 px")

	# Arqueiro: morte por quadros.
	archer.invulnerability_remaining = 0.0
	archer.take_hit(1.0, 4)
	_expect(archer.is_defeated and archer.get_node("FrameAnimator").current_state == &"death", "Arqueiro não morre por quadros")

	if failures.is_empty():
		print("PASS servant_archer_test: Servo e Arqueiro com clips, ataque, flecha e morte")
		quit(0)
		return
	for failure in failures:
		printerr("FAIL servant_archer_test: %s" % failure)
	quit(1)
