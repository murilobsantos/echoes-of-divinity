extends SceneTree

## Pacing e alcançabilidade da demo (skill level-design, Padrões 2 e 3).
## A lista de batidas é o caminho crítico Entrada → Nave → Santuário →
## Arauto → Limiar; o Scriptorium é um desvio opcional de descanso. O grafo
## de chaves modela os portões reais (Sentinela, Arauto, atalho do códex)
## e verifica que o objetivo é alcançável e que nenhuma sala prende o
## jogador longe de um altar.

var failures: Array[String] = []

const BEATS := [
	{ "room": "entrada", "type": "teach", "intensity": 0.1 },
	{ "room": "nave", "type": "combat", "intensity": 0.5 },
	{ "room": "santuario-chegada", "type": "combat", "intensity": 0.6 },
	{ "room": "santuario-altar", "type": "rest", "intensity": 0.2 },
	{ "room": "arauto", "type": "climax", "intensity": 1.0 },
	{ "room": "limiar", "type": "rest", "intensity": 0.1 },
]

# Grafo dirigido com chaves: cada saída lista o que exige; cada sala, o
# que concede. O Santuário não tem retorno à Nave (só via Limiar ou
# morte/checkpoint), mas tem altar próprio — por isso o destino de
# segurança é "altar", não "entrada".
const ROOMS := {
	"entrada": { "exits": [{ "to": "nave" }], "save": true },
	"nave": {
		"exits": [{ "to": "entrada" }, { "to": "scriptorium" }, { "to": "santuario", "needs": "sentinel_cleared" }],
		"grants": "sentinel_cleared",
	},
	"scriptorium": {
		"exits": [{ "to": "nave" }, { "to": "entrada", "needs": "shortcut_scriptorium" }],
		"grants": "shortcut_scriptorium",
	},
	"santuario": {
		"exits": [{ "to": "limiar", "needs": "boss_ultimo_arauto" }],
		"grants": "boss_ultimo_arauto",
		"save": true,
	},
	"limiar": { "exits": [{ "to": "santuario" }] },
}

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _run() -> void:
	for problem in pacing_problems(BEATS):
		_expect(false, problem)
	_expect(goal_reachable(ROOMS, "entrada", "limiar"), "Limiar inalcançável da Entrada com as chaves da demo")
	for room_id in ROOMS.keys():
		_expect(_can_reach_save(room_id), "%s não alcança nenhum altar" % room_id)
	if failures.is_empty():
		print("PASS pacing_reachability_test: pacing sem problemas, Limiar alcançável, todo quarto volta a um altar")
		quit(0)
		return
	for failure in failures:
		push_error("FAIL pacing_reachability_test: %s" % failure)
	quit(1)

func pacing_problems(beats: Array, high := 0.7, max_high_run := 2) -> PackedStringArray:
	var problems := PackedStringArray()
	var run := 0
	for i in beats.size():
		var beat: Dictionary = beats[i]
		run = run + 1 if float(beat["intensity"]) >= high else 0
		if run > max_high_run:
			problems.append("%s: %d batidas de alta intensidade em sequência" % [beat["room"], run])
		if beat["type"] == "climax" and (i == 0 or beats[i - 1]["type"] != "rest"):
			problems.append("%s: sem descanso logo antes do clímax" % beat["room"])
	if not beats.is_empty() and beats[0]["type"] != "teach":
		problems.append("%s: o nível não abre com uma batida de ensino" % beats[0]["room"])
	return problems

func goal_reachable(rooms: Dictionary, start: String, goal: String) -> bool:
	var pending: Array[Dictionary] = [{"room": start, "keys": {}}]
	var visited := {}
	while not pending.is_empty():
		var state: Dictionary = pending.pop_back()
		var room: String = state["room"]
		var have: Dictionary = state["keys"].duplicate()
		var info: Dictionary = rooms.get(room, {})
		var grant = info.get("grants")
		if grant != null:
			have[grant] = true
		var names := PackedStringArray(have.keys())
		names.sort()
		var id := room + "|" + ",".join(names)
		if visited.has(id):
			continue
		visited[id] = true
		if room == goal:
			return true
		for exit in info.get("exits", []):
			var open: bool = not exit.has("needs") or have.has(exit["needs"])
			if open:
				pending.append({"room": exit["to"], "keys": have})
	return false

# Alcança um altar (entrada ou santuário) a partir desta sala?
func _can_reach_save(start: String) -> bool:
	var pending: Array[String] = [start]
	var visited := {}
	while not pending.is_empty():
		var room: String = pending.pop_back()
		if visited.has(room):
			continue
		visited[room] = true
		var info: Dictionary = ROOMS.get(room, {})
		if info.get("save", false):
			return true
		# Sem chaves aqui: o pior caso (sem Sentinela/Arauto/atalho) ainda
		# precisa voltar a um altar; saídas com portão contam como fechadas.
		for exit in info.get("exits", []):
			if not exit.has("needs"):
				pending.append(exit["to"])
	return false
