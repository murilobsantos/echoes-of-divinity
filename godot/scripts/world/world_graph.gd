class_name WorldGraph
extends RefCounted

## Grafo canônico da vertical slice expandida. Posição serve somente ao mapa;
## conectividade e bloqueio servem ao runtime e aos testes de estrutura.

const ROOMS := {
	"chamber": {"name": "Câmara do Despertar", "scene": "res://godot/scenes/vertical_slice.tscn", "zone": "Túmulo", "map": Vector2(90, 180)},
	"gardens": {"name": "Jardins Mortos", "scene": "res://godot/scenes/gardens_dead.tscn", "zone": "Jardins", "map": Vector2(205, 180)},
	"root_crypt": {"name": "Cripta das Raízes", "scene": "res://godot/scenes/world/root_crypt.tscn", "zone": "Jardins", "map": Vector2(205, 285)},
	"ossuary": {"name": "Ossuário Votivo", "scene": "res://godot/scenes/world/votive_ossuary.tscn", "zone": "Túmulo", "map": Vector2(90, 285)},
	"broken_agora": {"name": "Ágora Fraturada", "scene": "res://godot/scenes/world/broken_agora.tscn", "zone": "Jardins", "map": Vector2(320, 180)},
	"archive": {"name": "Arquivo da Memória", "scene": "res://godot/scenes/memory_archive.tscn", "zone": "Arquivo", "map": Vector2(435, 180)},
	"memory_annex": {"name": "Anexo dos Nomes", "scene": "res://godot/scenes/world/memory_annex.tscn", "zone": "Arquivo", "map": Vector2(435, 75)},
	"freedom": {"name": "Limiar da Liberdade", "scene": "res://godot/scenes/freedom_threshold.tscn", "zone": "Limiar", "map": Vector2(550, 180)},
	"wind_crypt": {"name": "Cripta dos Ventos", "scene": "res://godot/scenes/world/wind_crypt.tscn", "zone": "Limiar", "map": Vector2(665, 180)},
	"processional_bridge": {"name": "Ponte Processional", "scene": "res://godot/scenes/world/processional_bridge.tscn", "zone": "Limiar", "map": Vector2(780, 180)},
	"herald_approach": {"name": "Adro do Último Voto", "scene": "res://godot/scenes/world/herald_approach.tscn", "zone": "Santuário", "map": Vector2(780, 285)},
	"sanctuary": {"name": "Santuário do Último Arauto", "scene": "res://godot/scenes/sanctuary_final.tscn", "zone": "Santuário", "map": Vector2(895, 180)},
}

const EDGES := [
	["chamber", "gardens", ""],
	["gardens", "root_crypt", ""],
	["root_crypt", "ossuary", "Ordem"],
	["ossuary", "chamber", "shortcut_ossuary"],
	["gardens", "broken_agora", ""],
	["broken_agora", "archive", ""],
	["archive", "memory_annex", "Memória"],
	["memory_annex", "chamber", "shortcut_memory"],
	["archive", "freedom", ""],
	["freedom", "wind_crypt", "Liberdade"],
	["wind_crypt", "processional_bridge", ""],
	["processional_bridge", "sanctuary", ""],
	["freedom", "herald_approach", ""],
	["herald_approach", "sanctuary", "shortcut_herald"],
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
		"shortcut_ossuary": "ATALHO",
		"shortcut_memory": "ATALHO",
		"shortcut_herald": "ATALHO",
	}
	return str(labels.get(gate_id, gate_id.to_upper()))

static func map_label(room_id: String) -> String:
	var labels := {
		"chamber": "Câmara",
		"gardens": "Jardins",
		"root_crypt": "Cripta da Raiz",
		"ossuary": "Ossuário",
		"broken_agora": "Ágora",
		"archive": "Arquivo",
		"memory_annex": "Anexo",
		"freedom": "Limiar",
		"wind_crypt": "Cripta do Vento",
		"processional_bridge": "Ponte",
		"herald_approach": "Adro",
		"sanctuary": "Santuário",
	}
	return str(labels.get(room_id, ROOMS.get(room_id, {}).get("name", room_id)))
