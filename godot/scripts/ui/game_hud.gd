class_name GameHud
extends Control

## HUD de runtime. Não decide regras: observa o protagonista e apresenta estado,
## local e prompt contextual. Salas só definem contexto, nunca desenham HUD.

@onready var area_reveal: Control = $AreaReveal
@onready var area_label: Label = $AreaReveal/Title
@onready var echo_label: Label = $Top/Echo
@onready var echo_icon: TextureRect = $Top/EchoIcon
@onready var health_fill: ProgressBar = $Top/Health
@onready var health_trail: ProgressBar = $Top/HealthTrail
@onready var health_presenter: Node = $HealthPresenter
@onready var energy_fill: ProgressBar = $Top/Energy
@onready var health_value: Label = $Top/HealthValue
@onready var energy_value: Label = $Top/EnergyValue
@onready var fragments_value: Label = $Top/FragmentsValue
@onready var prompt: Label = $Prompt/Label

var player: Node
var _area_tween: Tween
var _prompt_tween: Tween
var _prompt_template := ""

func _ready() -> void:
	_apply_accessibility()
	var accessibility := get_node_or_null("/root/Accessibility")
	if accessibility != null:
		accessibility.settings_changed.connect(_apply_accessibility)
		accessibility.input_device_changed.connect(_on_input_device_changed)
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null and game_state.has_signal("progression_event"):
		game_state.progression_event.connect(_on_progression_event)
	_refresh_fragments()

func _apply_accessibility() -> void:
	var accessibility := get_node_or_null("/root/Accessibility")
	if accessibility == null:
		return
	var requested_scale := float(accessibility.hud_scale)
	$Top.scale = Vector2.ONE * requested_scale
	$Prompt.scale = Vector2.ONE * requested_scale
	var contrast_color := Color(1.0, 1.0, 1.0) if accessibility.high_contrast else Color(0.76, 0.8, 0.9, 0.96)
	prompt.add_theme_color_override("font_color", contrast_color)
	_refresh_prompt_binding()

const ECHO_ICONS := {
	"Ordem": preload("res://assets/ui/echo-order-sigil-v1.png"),
	"Memória": preload("res://assets/ui/echo-memory-sigil-v1.png"),
	"Liberdade": preload("res://assets/ui/echo-freedom-sigil-v1.png"),
}

## Cor do rótulo do Eco por Eco dominante (Bíblia §3.5, decisão do Murilo):
## Ordem = dourado, Memória = azul/turquesa, Liberdade = roxo/violeta.
const ECHO_COLORS := {
	"Ordem": Color(0.93, 0.72, 0.3),
	"Memória": Color(0.42, 0.85, 0.95),
	"Liberdade": Color(0.72, 0.55, 0.95),
}
const ECHO_COLOR_DEFAULT := Color(0.76, 0.8, 0.9, 0.96)

func bind_player(actor: Node) -> void:
	if player != null and player.has_signal("vitals_changed") and player.vitals_changed.is_connected(_on_vitals_changed):
		player.vitals_changed.disconnect(_on_vitals_changed)
	player = actor
	if player == null:
		return
	if not player.has_signal("vitals_changed"):
		push_error("GameHUD exige um ator com o sinal vitals_changed.")
		return
	player.vitals_changed.connect(_on_vitals_changed)
	_on_vitals_changed(
		int(player.get("health")),
		int(player.get("max_health")),
		int(round(float(player.get("energy")))),
		int(player.get("max_energy")),
		str(player.get("active_echo"))
	)

func set_area(title: String) -> void:
	area_label.text = title.to_upper()
	area_reveal.visible = true
	if DisplayServer.get_name() != "headless":
		$AreaSting.play()
	area_reveal.modulate.a = 0.0
	if _area_tween != null and _area_tween.is_valid():
		_area_tween.kill()
	_area_tween = create_tween()
	_area_tween.tween_property(area_reveal, "modulate:a", 1.0, 0.28)
	_area_tween.tween_interval(1.65)
	_area_tween.tween_property(area_reveal, "modulate:a", 0.0, 0.55)
	_area_tween.tween_callback(func(): area_reveal.visible = false)

func set_prompt(text: String) -> void:
	_prompt_template = text
	if _prompt_tween != null and _prompt_tween.is_valid():
		_prompt_tween.kill()
	# Um prompt novo pode interromper o fade do anterior. Sempre restaura o
	# container antes de reapresentá-lo para não herdar transparência parcial.
	$Prompt.modulate.a = 1.0
	_refresh_prompt_binding()
	$Prompt.visible = not text.is_empty()
	var accessibility := get_node_or_null("/root/Accessibility")
	if text.is_empty() or (accessibility != null and accessibility.contains_binding_token(text)):
		return
	_prompt_tween = create_tween()
	_prompt_tween.tween_interval(3.6)
	_prompt_tween.tween_property($Prompt, "modulate:a", 0.0, 0.38)
	_prompt_tween.tween_callback(func(): $Prompt.visible = false; $Prompt.modulate.a = 1.0)

func _on_input_device_changed(_is_gamepad: bool) -> void:
	_refresh_prompt_binding()

func _refresh_prompt_binding() -> void:
	if not is_instance_valid(prompt):
		return
	var accessibility := get_node_or_null("/root/Accessibility")
	prompt.text = accessibility.format_binding_tokens(_prompt_template) if accessibility != null else _prompt_template

func _on_vitals_changed(health: int, max_health: int, energy: int, max_energy: int, echo_name: String) -> void:
	health_presenter.set_vital(health, max_health)
	energy_fill.max_value = max_energy
	energy_fill.value = energy
	health_value.text = "%d / %d" % [health, max_health]
	energy_value.text = "%d / %d" % [energy, max_energy]
	echo_label.text = "ECO · %s" % echo_name
	echo_label.add_theme_color_override("font_color", ECHO_COLORS.get(echo_name, ECHO_COLOR_DEFAULT))
	echo_icon.texture = ECHO_ICONS.get(echo_name)
	echo_icon.visible = echo_icon.texture != null
	_refresh_fragments()

## Apenas apresenta o contador de Fragmentos do perfil (Bíblia §6.7/§9.2).
## Nenhuma regra de ganho ou gasto vive aqui; isso pertence ao GameState.
func _refresh_fragments() -> void:
	if not is_instance_valid(fragments_value):
		return
	var game_state := get_node_or_null("/root/GameState")
	if game_state == null:
		return
	fragments_value.text = str(int(game_state.profile.get("fragments", 0)))

func _on_progression_event(event_name: StringName, _data: Dictionary) -> void:
	# Fragmentos mudam por decisão no Arquivo, compra de melhoria ou relíquia.
	if event_name in [&"archive_decision", &"upgrade_purchased", &"relic_purchased"]:
		_refresh_fragments()
