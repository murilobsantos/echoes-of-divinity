class_name EchoOrder
extends RefCounted

## Eco da Ordem — definição canônica (Reescrita Bíblia/Steam, Fase 1).
##
## Bíblia: Vol. II, Cap. 17 (golpes pesados, escudos, contra-ataques; linhas
## douradas, runas, partículas); Vol. III, Cap. 1 (Ordem = a capacidade do
## universo de permanecer unido); Vol. XII, Cap. 7 (recompensa do Último
## Arauto, representa Persistência). Decisão de Murilo (2026-12-09): o Eco da
## Ordem é a recompensa do Último Arauto, primeiro chefe da Catedral da Ordem,
## e o único Eco funcional da demo. Cores: Ordem = dourado (Memória = azul,
## Liberdade = roxo).
##
## A execução da habilidade vive em player.gd (_start_echo_cast /
## _release_echo_cast: "Ruptura da Ordem", golpe frontal em área) e a
## transformação visual em player.gd (_build_order_marks: brasão + marcas
## douradas). Este módulo é a fonte única dos números e da identidade do Eco,
## para que nenhum outro script espalhe constantes da Ordem pelo projeto.

const ID := "Ordem"
const DISPLAY_NAME := "Eco da Ordem"
const VERB := "romper"
const COLOR := Color(0.9, 0.66, 0.27)
const COLOR_LIGHT := Color(1.0, 0.8, 0.45)
const COST := 5.0
const RUPTURE_DAMAGE_BASE := 2
const RUPTURE_ACTIVE_TIME := 0.16
const RUPTURE_PRESSURE := 4.0
## Golpe pesado carregado (segurar ataque): o verbo da Ordem no combate
## corpo a corpo. Mesmos números do Vaso hoje — a fonte única passa a ser
## aqui; player.gd ainda carrega os literais (ver relatório da reescrita).
const HEAVY_DAMAGE := 5
const HEAVY_KNOCKBACK := 168.0
const HEAVY_CHARGE_TIME := 0.28
const HEAVY_ACTIVE_TIME := 0.16
const DESCRIPTION := "A vontade do universo de permanecer unido. Golpes pesados, contra-ataques e a persistência de quem nunca abandona o posto."


static func can_cast(active_echo: String) -> bool:
	return active_echo == ID


static func rupture_damage(upgrade_rank: int) -> int:
	return RUPTURE_DAMAGE_BASE + maxi(0, upgrade_rank)


static func can_use_heavy(active_echo: String) -> bool:
	return active_echo == ID


static func heavy_damage() -> int:
	return HEAVY_DAMAGE


static func heavy_knockback() -> float:
	return HEAVY_KNOCKBACK


static func heavy_charge_time() -> float:
	return HEAVY_CHARGE_TIME


## Aplica o Eco da Ordem ao jogador: marcas douradas + brasão (o visual vive
## em player._build_order_marks, chamado por set_echo). Não persiste nada e
## não emite eventos de progressão. Retorna false se o jogador já carrega a
## Ordem ou não tem set_echo.
static func grant_to(player: Node) -> bool:
	if player == null or not player.has_method("set_echo"):
		return false
	if str(player.get("active_echo")) == ID:
		return false
	player.call("set_echo", ID)
	spawn_absorption_burst(player, Vector2(0.0, -40.0))
	return true


## Explosão dourada do golpe pesado: decreto em cinco traços + selo.
## `at` é a posição LOCAL dentro de `parent`; `facing` orienta o decreto.
## Retorna o nó criado, ou null sem pai válido.
static func spawn_heavy_burst(parent: Node, at: Vector2, facing: float) -> Node2D:
	if parent == null or not parent is Node:
		return null
	var decree := Node2D.new()
	decree.name = "OrderHeavyBurst"
	decree.position = at
	decree.z_index = 8
	parent.add_child(decree)
	for index in range(5):
		var stroke := Line2D.new()
		stroke.width = 2.0 if index == 2 else 1.0
		stroke.default_color = Color(COLOR, 0.92)
		var x := float(index - 2) * 7.0 * facing
		stroke.points = PackedVector2Array([
			Vector2(x, -18.0 + absf(index - 2) * 3.0),
			Vector2(x + 11.0 * facing, 1.0),
			Vector2(x, 18.0 - absf(index - 2) * 3.0),
		])
		decree.add_child(stroke)
	var seal := Polygon2D.new()
	seal.polygon = PackedVector2Array([
		Vector2(0.0, -8.0), Vector2(8.0, 0.0),
		Vector2(0.0, 8.0), Vector2(-8.0, 0.0),
	])
	seal.color = COLOR_LIGHT
	decree.add_child(seal)
	decree.scale = Vector2(0.42, 0.9)
	var tween := decree.create_tween().set_parallel(true)
	tween.tween_property(decree, "scale", Vector2(1.35, 1.05), 0.16)
	tween.tween_property(decree, "position:x", decree.position.x + 34.0 * facing, 0.18)
	tween.tween_property(decree, "modulate:a", 0.0, 0.25).set_delay(0.08)
	tween.chain().tween_callback(decree.queue_free)
	return decree


## Explosão da absorção: anéis dourados que se expandem + estilhaços que
## sobem e somem. `at` é a posição LOCAL dentro de `parent`.
## Retorna o nó criado, ou null sem pai válido.
static func spawn_absorption_burst(parent: Node, at: Vector2) -> Node2D:
	if parent == null or not parent is Node:
		return null
	var burst := Node2D.new()
	burst.name = "OrderAbsorptionBurst"
	burst.position = at
	burst.z_index = 9
	parent.add_child(burst)
	for index in range(3):
		var ring := Line2D.new()
		ring.width = 1.5
		ring.default_color = Color(COLOR_LIGHT, 0.82 - index * 0.16)
		var points := PackedVector2Array()
		for point_index in range(17):
			var angle := TAU * float(point_index) / 16.0
			points.append(Vector2(cos(angle) * (12.0 + index * 9.0), sin(angle) * (7.0 + index * 5.0)))
		ring.points = points
		burst.add_child(ring)
		ring.scale = Vector2(0.25, 0.25)
		var ring_tween := ring.create_tween().set_parallel(true)
		ring_tween.tween_property(ring, "scale", Vector2(1.6, 1.6), 0.28 + index * 0.05)
		ring_tween.tween_property(ring, "modulate:a", 0.0, 0.32 + index * 0.05)
	for index in range(8):
		var shard := Polygon2D.new()
		var angle := TAU * float(index) / 8.0 + 0.2
		shard.polygon = PackedVector2Array([
			Vector2(-1.5, -5.0), Vector2(1.5, -3.0), Vector2(0.8, 5.0),
		])
		shard.color = Color(COLOR, 0.9)
		burst.add_child(shard)
		var flight := shard.create_tween().set_parallel(true)
		flight.tween_property(shard, "position", Vector2.from_angle(angle) * 52.0 + Vector2(0.0, -18.0), 0.42)
		flight.tween_property(shard, "modulate:a", 0.0, 0.46)
	var cleanup := burst.create_tween()
	cleanup.tween_interval(0.55)
	cleanup.tween_callback(burst.queue_free)
	return burst
