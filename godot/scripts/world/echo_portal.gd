class_name EchoPortal
extends Area2D

const WorldGraphScript := preload("res://godot/scripts/world/world_graph.gd")
const ECHO_SIGILS := {
	"Ordem": preload("res://assets/ui/echo-order-sigil-v1.png"),
	"Memória": preload("res://assets/ui/echo-memory-sigil-v1.png"),
	"Liberdade": preload("res://assets/ui/echo-freedom-sigil-v1.png"),
}

@export var target_room_id := ""
@export var required_echo := ""
@export var discovery_text := "Uma passagem ressoa além do mármore."
@export_range(-24.0, 16.0, 1.0) var surface_offset_y := 2.0

var transition_locked := true

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	get_tree().create_timer(0.45).timeout.connect(func(): transition_locked = false)
	var color := _echo_color(required_echo)
	var architecture := get_node_or_null("PortalArchitecture") as Sprite2D
	if architecture != null:
		# A textura possui 38 px de base opaca na escala atual. O deslocamento é
		# derivado da superfície física da instância, não de uma origem genérica.
		architecture.position.y = surface_offset_y - 38.0
		architecture.modulate = Color.WHITE if required_echo.is_empty() else color.lerp(Color.WHITE, 0.48)
	var sigil := get_node_or_null("Sigil") as Sprite2D
	if sigil != null:
		sigil.position.y = surface_offset_y - 47.0
		sigil.texture = ECHO_SIGILS.get(required_echo) as Texture2D
		sigil.visible = sigil.texture != null
		sigil.modulate = color
	var veil := get_node_or_null("VeilMotion") as RitualPropMotion
	if veil != null:
		veil.position.y = surface_offset_y - 28.0
		veil.accent_color = Color(color.r, color.g, color.b, 0.76)
		var secondary := color.lightened(0.38)
		secondary.a = 0.46
		veil.secondary_color = secondary
	var grounding := get_node_or_null("Grounding") as Node2D
	if grounding != null:
		grounding.position.y = surface_offset_y

func _on_body_entered(body: Node2D) -> void:
	if transition_locked or not body.is_in_group("player"):
		return
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not required_echo.is_empty() and str(body.get("active_echo")) != required_echo:
		if hud != null and hud.has_method("set_prompt"):
			hud.call("set_prompt", "A passagem exige o Eco da %s." % required_echo)
		return
	var target_scene := WorldGraphScript.scene_for(target_room_id)
	if target_scene.is_empty() or not ResourceLoader.exists(target_scene):
		push_error("Portal aponta para sala ausente: %s" % target_room_id)
		return
	transition_locked = true
	var current_scene := get_tree().current_scene
	var from_room_id := WorldGraphScript.room_id_for_scene(current_scene.scene_file_path) if current_scene != null else ""
	get_node("/root/GameState").transition_to(target_room_id, from_room_id, target_scene)

func _echo_color(echo_name: String) -> Color:
	match echo_name:
		"Ordem": return Color(0.95, 0.65, 0.2)
		"Memória": return Color(0.62, 0.43, 0.94)
		"Liberdade": return Color(0.25, 0.88, 0.98)
		_: return Color(0.62, 0.7, 0.72)
