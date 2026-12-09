class_name WorldGraph
extends RefCounted

## Grafo canônico da Catedral da Ordem (demo Steam).
## Cinco salas reaproveitadas da vertical slice como base de layout
## (Bíblia §9.4, Opção A; decisões de Murilo, 2026-12-09).
## Posição serve somente ao mapa; conectividade e bloqueio servem ao
## runtime e aos testes de estrutura.
##
## Estrutura interna da região (Vol. XVI, Cap. 5):
## Entrada → Exploração → Desafio → Descoberta → Atalho → Mini-chefe →
## Novo caminho → Boss → Conexão.
##   entrada: despertar; ensina movimento/ataque sem tutorial escrito.
##   nave: exploração + combate; mini-chefe Sentinela de Mármore (elite).
##   scriptorium: descoberta (decisão do códice da Ordem).
##   santuario: arena do Último Arauto (primeiro chefe; Eco da Ordem).
##   limiar: contemplação pós-chefe; saída para regiões futuras.
##
## Portões:
##   "boss_ultimo_arauto": santuario → limiar só abre após derrotar o
##   Último Arauto (GameState.is_boss_defeated("ultimo_arauto")).
##   "shortcut_scriptorium": atalho scriptorium → entrada; abre quando o
##   jogador visita o scriptorium e decide o destino do códice da Ordem —
##   a porta de retorno só existe dentro do scriptorium, então a condição
##   é satisfeita por construção (sem checagem extra em runtime).

const ROOMS := {
	"entrada": {"name": "Entrada da Catedral", "scene": "res://godot/scenes/vertical_slice.tscn", "zone": "Catedral", "map": Vector2(90, 180)},
	"nave": {"name": "Nave das Colunas", "scene": "res://godot/scenes/gardens_dead.tscn", "zone": "Catedral", "map": Vector2(205, 180)},
	"scriptorium": {"name": "Scriptorium da Ordem", "scene": "res://godot/scenes/memory_archive.tscn", "zone": "Catedral", "map": Vector2(205, 75)},
	"santuario": {"name": "Santuário do Último Arauto", "scene": "res://godot/scenes/sanctuary_final.tscn", "zone": "Catedral", "map": Vector2(320, 180)},
	"limiar": {"name": "Limiar", "scene": "res://godot/scenes/freedom_threshold.tscn", "zone": "Catedral", "map": Vector2(435, 180)},
}

const EDGES := [
	["entrada", "nave", ""],
	["nave", "scriptorium", ""],
	["nave", "santuario", ""],
	["santuario", "limiar", "boss_ultimo_arauto"],
	["scriptorium", "entrada", "shortcut_scriptorium"],
]

static func room_id_for_scene(scene_path: String) -> String:
	for room_id in ROOMS:
		if str(ROOMS[room_id].scene) == scene_path:
			return room_id
	return ""

static func scene_for(room_id: String) -> String:
	return str(ROOMS.get(room_id, {}).get("scene", ""))

static func neighbors(room_id: String) -> Array[String]:
	var result: Array[String] = []
	for edge in EDGES:
		if edge[0] == room_id:
			result.append(edge[1])
		elif edge[1] == room_id:
			result.append(edge[0])
	return result

static func edge_between(first_room: String, second_room: String) -> Array:
	for edge in EDGES:
		if (edge[0] == first_room and edge[1] == second_room) or (edge[0] == second_room and edge[1] == first_room):
			return edge
	return []

static func gate_label(gate_id: String) -> String:
	var labels := {
		"Ordem": "ORDEM",
		"Memória": "MEMÓRIA",
		"Liberdade": "LIBERDADE",
		"boss_ultimo_arauto": "ÚLTIMO ARAUTO",
		"shortcut_scriptorium": "ATALHO",
	}
	return str(labels.get(gate_id, gate_id.to_upper()))

static func map_label(room_id: String) -> String:
	var labels := {
		"entrada": "Entrada",
		"nave": "Nave",
		"scriptorium": "Scriptorium",
		"santuario": "Santuário",
		"limiar": "Limiar",
	}
	return str(labels.get(room_id, ROOMS.get(room_id, {}).get("name", room_id)))
