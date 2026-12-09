extends Node

## Eventos de progressão são fatos de domínio, não chamadas à telemetria. O
## autoload de playtest pode observá-los sem tornar save, economia ou navegação
## dependentes de um coletor específico.
signal progression_event(event_name: StringName, data: Dictionary)

## Catálogo de eventos de progressão (reescrita Bíblia/Steam).
## Cada evento é um fato de domínio; o autoload de playtest pode observá-los
## sem tornar save, economia ou navegação dependentes de um coletor.
## Emitidos aqui ou pelos sistemas donos de cada momento:
## - echo_selected {echo} — o Eco ativo do perfil mudou (set_echo).
## - echo_absorbed {echo} — o protagonista absorveu um Eco (EchoManager.absorb_echo).
##   É o momento narrativo da absorção (Bíblia §3.4: o Eco reage, resiste e só
##   então escolhe o portador); não confundir com echo_selected, que é só a
##   troca do Eco ativo no perfil.
## - altar_rested {scene, altar} — descanso concluído num Altar (Altar.rest()).
## - boss_started {boss} — a luta de um chefe começou (o BossController do
##   chefe emite via GameState.progression_event; o chefe em si é de outro agente).
## - boss_defeated {boss} — chefe derrotado (mark_boss_defeated).
## - checkpoint_saved {scene, position} — checkpoint gravado (set_checkpoint).
## - collectible_found {item} / archive_decision {decision, fragment_reward} /
##   upgrade_purchased {upgrade, rank, cost} / relic_purchased {relic, cost} /
##   room_transition {from, to} — como antes.
const EVENT_ECHO_ABSORBED := &"echo_absorbed"
const EVENT_ALTAR_RESTED := &"altar_rested"
const EVENT_BOSS_STARTED := &"boss_started"

const SAVE_PATH := "user://echoes_of_divinity_save.json"
const SAVE_TEMP_PATH := "user://echoes_of_divinity_save.pending.json"
const SAVE_BACKUP_PATH := "user://echoes_of_divinity_save.backup.json"
const SAVE_VERSION := 7
const DEFAULT_CHECKPOINT_SCENE := "res://godot/scenes/vertical_slice.tscn"
const DEFAULT_CHECKPOINT_POSITION := Vector2(130.0, 298.0)
const VALID_ECHOES := ["Nenhum", "Ordem", "Memória", "Liberdade"]
const VALID_ARCHIVE_DECISIONS := ["", "absorver", "destruir", "ignorar"]
const VALID_UPGRADES := ["essence", "vigor", "echo"]
const VALID_RELICS := ["prometheus_heart", "charon_obol", "ariadne_thread"]

var profile: Dictionary = {
	"version": SAVE_VERSION,
	"echo": "Nenhum",
	"checkpoint_scene": DEFAULT_CHECKPOINT_SCENE,
	"checkpoint_position": [DEFAULT_CHECKPOINT_POSITION.x, DEFAULT_CHECKPOINT_POSITION.y],
	"defeated_bosses": [],
	"collectibles": [],
	"fragments": 0,
	"archive_decision": "",
	"visited_rooms": [],
	"upgrades": {"essence": 0, "vigor": 0, "echo": 0},
	"owned_relics": [],
	"equipped_relics": {"active": "", "passives": []},
}
var last_room_id := ""
var persistence_enabled := true

func _ready() -> void:
	load_profile()

func load_profile() -> void:
	var parsed: Variant = _read_profile_dictionary(SAVE_PATH)
	var recovered_from_backup := false
	if parsed == null:
		parsed = _read_profile_dictionary(SAVE_BACKUP_PATH)
		recovered_from_backup = parsed != null
	if parsed == null:
		if FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists(SAVE_BACKUP_PATH):
			push_warning("Save principal e backup são inválidos; o perfil padrão será usado.")
		return
	var needs_migration := int((parsed as Dictionary).get("version", 0)) != SAVE_VERSION
	profile = _migrate_profile(parsed)
	if recovered_from_backup:
		push_warning("Save principal inválido; o backup anterior foi recuperado.")
		# Não permita que a próxima transação transforme o arquivo corrompido em
		# novo backup. A cópia válida permanece intacta até a promoção terminar.
		var remove_error := DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
		if remove_error == OK or not FileAccess.file_exists(SAVE_PATH):
			call_deferred("save_profile")
		else:
			push_warning("Backup recuperado em memória, mas o save corrompido não pôde ser substituído: erro %s." % remove_error)
	elif needs_migration:
		call_deferred("save_profile")

func _read_profile_dictionary(path: String) -> Variant:
	return AtomicJsonStore.read_dictionary(path)

func _migrate_profile(saved: Dictionary) -> Dictionary:
	# O formato inicial não possuía versão. Migração é intencionalmente defensiva:
	# somente dados que a runtime atual entende sobrevivem ao carregamento.
	var migrated := profile.duplicate(true)
	# Saves da vertical slice antiga (versão < SAVE_VERSION) pertencem a outra
	# progressão: salas do grafo antigo (chamber/gardens/root_crypt/ossuary),
	# Ecos escolhidos no altar da Câmara e checkpoints que não existem na
	# demo. Carregar um Eco antigo (ex.: Memória) na Entrada quebraria o
	# desenho da demo — o primeiro Eco é a Ordem, concedida pelo Arauto
	# (Bíblia §9.2; decisões de Murilo, 2026-12-09). Um save pré-reescrita
	# migra para um perfil novo, não para um perfil remendado: a demo começa
	# do zero, na Entrada, sem Eco.
	if int(saved.get("version", 0)) < SAVE_VERSION:
		migrated.version = SAVE_VERSION
		return migrated
	var candidate_echo := str(saved.get("echo", migrated.echo))
	migrated.echo = candidate_echo if candidate_echo in VALID_ECHOES else "Nenhum"
	var scene_path := str(saved.get("checkpoint_scene", migrated.checkpoint_scene))
	migrated.checkpoint_scene = scene_path if ResourceLoader.exists(scene_path) else DEFAULT_CHECKPOINT_SCENE
	var position = saved.get("checkpoint_position", migrated.checkpoint_position)
	if position is Array and position.size() == 2 and is_finite(float(position[0])) and is_finite(float(position[1])):
		var normalized_position := _normalize_legacy_checkpoint(migrated.checkpoint_scene, Vector2(float(position[0]), float(position[1])))
		migrated.checkpoint_position = [normalized_position.x, normalized_position.y]
	else:
		migrated.checkpoint_position = [DEFAULT_CHECKPOINT_POSITION.x, DEFAULT_CHECKPOINT_POSITION.y]
	var bosses = saved.get("defeated_bosses", [])
	migrated.defeated_bosses = _sanitized_ids(bosses)
	var collectibles = saved.get("collectibles", [])
	migrated.collectibles = _sanitized_ids(collectibles)
	migrated.fragments = maxi(0, int(saved.get("fragments", 0)))
	var archive_decision := str(saved.get("archive_decision", ""))
	migrated.archive_decision = archive_decision if archive_decision in VALID_ARCHIVE_DECISIONS else ""
	migrated.visited_rooms = _sanitized_ids(saved.get("visited_rooms", []))
	var saved_upgrades = saved.get("upgrades", {})
	migrated.upgrades = {"essence": 0, "vigor": 0, "echo": 0}
	if saved_upgrades is Dictionary:
		for upgrade_id in VALID_UPGRADES:
			migrated.upgrades[upgrade_id] = clampi(int(saved_upgrades.get(upgrade_id, 0)), 0, 3)
	migrated.owned_relics = _sanitized_ids(saved.get("owned_relics", [])).filter(func(id): return id in VALID_RELICS)
	var saved_equipped = saved.get("equipped_relics", {})
	migrated.equipped_relics = {"active": "", "passives": []}
	if saved_equipped is Dictionary:
		var active := str(saved_equipped.get("active", ""))
		if active == "prometheus_heart" and migrated.owned_relics.has(active):
			migrated.equipped_relics.active = active
		var passives := _sanitized_ids(saved_equipped.get("passives", []))
		migrated.equipped_relics.passives = passives.filter(func(id): return id in ["charon_obol", "ariadne_thread"] and migrated.owned_relics.has(id)).slice(0, 2)
	migrated.version = SAVE_VERSION
	return migrated

func _normalize_legacy_checkpoint(scene_path: String, saved_position: Vector2) -> Vector2:
	# Builds anteriores serializavam o centro visual de altares ou um ponto de
	# queda, não a origem nos pés do CharacterBody2D. Migramos somente pares
	# conhecidos para não mover checkpoints legítimos criados pelo jogador.
	match scene_path:
		"res://godot/scenes/vertical_slice.tscn":
			if absf(saved_position.y - 240.0) <= 1.0:
				return Vector2(saved_position.x, 298.0)
		"res://godot/scenes/gardens_dead.tscn":
			if absf(saved_position.y - 240.0) <= 1.0:
				return Vector2(saved_position.x, 298.0)
		"res://godot/scenes/freedom_threshold.tscn":
			if absf(saved_position.y - 200.0) <= 1.0 or absf(saved_position.y - 240.0) <= 1.0:
				return Vector2(saved_position.x, 298.0)
		"res://godot/scenes/sanctuary_final.tscn":
			if absf(saved_position.y - 240.0) <= 1.0:
				return Vector2(saved_position.x, 298.0)
		"res://godot/scenes/memory_archive.tscn":
			if saved_position.distance_to(Vector2(620.0, 120.0)) <= 2.0:
				return Vector2(555.0, 58.0)
			if saved_position.x <= 120.0 and (absf(saved_position.y - 120.0) <= 1.0 or absf(saved_position.y - 240.0) <= 1.0):
				return Vector2(saved_position.x, 298.0)
		"res://godot/scenes/world/broken_agora.tscn", "res://godot/scenes/world/herald_approach.tscn":
			if absf(saved_position.y - 296.0) <= 1.0:
				return Vector2(saved_position.x, 304.0)
	return saved_position

func _sanitized_ids(candidate: Variant) -> Array:
	var sanitized: Array = []
	if not candidate is Array:
		return sanitized
	for value in candidate:
		if value is String and not value.is_empty() and not sanitized.has(value):
			sanitized.append(value)
	return sanitized

func save_profile() -> Error:
	if not persistence_enabled:
		return OK
	var error := _write_profile_transaction(JSON.stringify(profile), SAVE_PATH, SAVE_TEMP_PATH, SAVE_BACKUP_PATH)
	if error != OK:
		push_error("Não foi possível salvar o perfil de forma atômica: erro %s." % error)
	return error

func _write_profile_transaction(serialized_profile: String, main_path: String, temp_path: String, backup_path: String) -> Error:
	return AtomicJsonStore.write_serialized_dictionary(serialized_profile, main_path, temp_path, backup_path)

func set_echo(echo_name: String) -> void:
	if echo_name not in VALID_ECHOES:
		push_warning("Eco desconhecido ignorado: %s." % echo_name)
		return
	var previous_echo := str(profile.get("echo", "Nenhum"))
	profile.echo = echo_name
	save_profile()
	if previous_echo != echo_name:
		progression_event.emit(&"echo_selected", {"echo": echo_name})

func set_checkpoint(scene_path: String, position: Vector2) -> void:
	if not ResourceLoader.exists(scene_path) or not is_finite(position.x) or not is_finite(position.y):
		push_warning("Checkpoint inválido ignorado: %s em %s." % [scene_path, position])
		return
	profile.checkpoint_scene = scene_path
	profile.checkpoint_position = [position.x, position.y]
	save_profile()
	progression_event.emit(&"checkpoint_saved", {
		"scene": scene_path.get_file().trim_suffix(".tscn"),
		"position": [snappedf(position.x, 0.5), snappedf(position.y, 0.5)],
	})

func get_checkpoint(scene_path: String, fallback: Vector2) -> Vector2:
	if profile.checkpoint_scene != scene_path or not (profile.checkpoint_position is Array) or profile.checkpoint_position.size() != 2:
		return fallback
	var saved_position := Vector2(float(profile.checkpoint_position[0]), float(profile.checkpoint_position[1]))
	return saved_position if is_finite(saved_position.x) and is_finite(saved_position.y) else fallback

func get_checkpoint_scene() -> String:
	var scene_path := str(profile.get("checkpoint_scene", DEFAULT_CHECKPOINT_SCENE))
	return scene_path if ResourceLoader.exists(scene_path) else DEFAULT_CHECKPOINT_SCENE

func return_to_checkpoint() -> void:
	# Morte encerra a tentativa, não apenas o estado do Player. Trocar a cena
	# restaura inimigos, hazards, timers e geometria transitória de modo atômico;
	# dados realmente persistentes são reaplicados pelo perfil ao carregar.
	var error := request_scene(get_checkpoint_scene())
	if error != OK:
		push_error("Não foi possível retornar ao checkpoint: erro %s." % error)

func request_scene(scene_path: String) -> Error:
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path, "PackedScene"):
		return ERR_FILE_NOT_FOUND
	var transition := get_node_or_null("/root/SceneTransition")
	if transition != null and transition.has_method("change_scene"):
		return transition.call("change_scene", scene_path)
	# Proteção para cenas de ferramenta que instanciem GameState sem autoload.
	return get_tree().change_scene_to_file(scene_path)

func commit_archive_decision(decision: String, fragment_reward: int) -> bool:
	if decision not in VALID_ARCHIVE_DECISIONS or decision.is_empty():
		return false
	if not str(profile.get("archive_decision", "")).is_empty():
		return false
	profile.archive_decision = decision
	profile.fragments = maxi(0, int(profile.get("fragments", 0)) + maxi(0, fragment_reward))
	save_profile()
	progression_event.emit(&"archive_decision", {"decision": decision, "fragment_reward": maxi(0, fragment_reward)})
	return true

func mark_boss_defeated(boss_id: String) -> void:
	if not profile.defeated_bosses.has(boss_id):
		profile.defeated_bosses.append(boss_id)
		save_profile()
		progression_event.emit(&"boss_defeated", {"boss": boss_id})

func is_boss_defeated(boss_id: String) -> bool:
	return profile.defeated_bosses.has(boss_id)

func collect(item_id: String) -> bool:
	if item_id.is_empty() or profile.collectibles.has(item_id):
		return false
	profile.collectibles.append(item_id)
	save_profile()
	progression_event.emit(&"collectible_found", {"item": item_id})
	return true

func has_collectible(item_id: String) -> bool:
	return profile.collectibles.has(item_id)

func visit_room(room_id: String) -> void:
	var telemetry := get_node_or_null("/root/PlaytestTelemetry")
	if telemetry != null:
		telemetry.record_room(room_id)
	if room_id.is_empty() or profile.visited_rooms.has(room_id):
		return
	profile.visited_rooms.append(room_id)
	save_profile()

func transition_to(target_room_id: String, from_room_id: String, target_scene: String) -> void:
	if target_room_id.is_empty() or target_scene.is_empty() or not ResourceLoader.exists(target_scene):
		push_error("Transição de sala inválida: %s -> %s" % [from_room_id, target_room_id])
		return
	last_room_id = from_room_id
	var error := request_scene(target_scene)
	if error != OK:
		push_error("Não foi possível viajar para %s: erro %s" % [target_room_id, error])
		return
	progression_event.emit(&"room_transition", {"from": from_room_id, "to": target_room_id})

func upgrade_cost(upgrade_id: String) -> int:
	if upgrade_id not in VALID_UPGRADES:
		return -1
	var rank := int(profile.upgrades.get(upgrade_id, 0))
	return -1 if rank >= 3 else 8 + rank * 7

func purchase_upgrade(upgrade_id: String) -> bool:
	var cost := upgrade_cost(upgrade_id)
	if cost < 0 or int(profile.fragments) < cost:
		return false
	profile.fragments = int(profile.fragments) - cost
	profile.upgrades[upgrade_id] = int(profile.upgrades.get(upgrade_id, 0)) + 1
	save_profile()
	progression_event.emit(&"upgrade_purchased", {
		"upgrade": upgrade_id,
		"rank": int(profile.upgrades[upgrade_id]),
		"cost": cost,
	})
	return true

func relic_cost(relic_id: String) -> int:
	match relic_id:
		"prometheus_heart": return 18
		"charon_obol": return 12
		"ariadne_thread": return 12
		_: return -1

func purchase_relic(relic_id: String) -> bool:
	var cost := relic_cost(relic_id)
	if cost < 0 or profile.owned_relics.has(relic_id) or int(profile.fragments) < cost:
		return false
	profile.fragments = int(profile.fragments) - cost
	profile.owned_relics.append(relic_id)
	if relic_id == "prometheus_heart":
		profile.equipped_relics.active = relic_id
	else:
		var passives: Array = profile.equipped_relics.passives
		if passives.size() < 2:
			passives.append(relic_id)
	save_profile()
	progression_event.emit(&"relic_purchased", {"relic": relic_id, "cost": cost})
	return true

func has_relic_equipped(relic_id: String) -> bool:
	return str(profile.equipped_relics.get("active", "")) == relic_id or profile.equipped_relics.get("passives", []).has(relic_id)

func has_save_profile() -> bool:
	return _read_profile_dictionary(SAVE_PATH) != null or _read_profile_dictionary(SAVE_BACKUP_PATH) != null

func get_continue_scene() -> String:
	return get_checkpoint_scene()

func reset_profile() -> void:
	# Disponível para o futuro menu de QA/configurações. Não é chamado em runtime
	# sem intenção explícita do jogador.
	var telemetry := get_node_or_null("/root/PlaytestTelemetry")
	if telemetry != null and telemetry.has_method("begin_new_session"):
		telemetry.call("begin_new_session")
	profile = {
		"version": SAVE_VERSION,
		"echo": "Nenhum",
		"checkpoint_scene": DEFAULT_CHECKPOINT_SCENE,
		"checkpoint_position": [DEFAULT_CHECKPOINT_POSITION.x, DEFAULT_CHECKPOINT_POSITION.y],
		"defeated_bosses": [],
		"collectibles": [],
		"fragments": 0,
		"archive_decision": "",
		"visited_rooms": [],
		"upgrades": {"essence": 0, "vigor": 0, "echo": 0},
		"owned_relics": [],
		"equipped_relics": {"active": "", "passives": []},
	}
	save_profile()
