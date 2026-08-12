class_name OrderSealBridge
extends Node2D

## Geometria divina opcional. O estado quebrado comunica o caminho antes do
## desbloqueio; a colisão só existe junto da cornija materializada.

@export var required_echo := "Ordem"
@export var auto_bind_profile := true

@onready var collision: CollisionShape2D = $MaterializedBody/CollisionShape2D
@onready var architecture: CanvasItem = $MaterializedBody/Architecture
@onready var order_lines: CanvasItem = $MaterializedBody/OrderLines
@onready var broken_state: CanvasItem = $BrokenState

var is_materialized := false

func _ready() -> void:
	var should_materialize := false
	if auto_bind_profile and has_node("/root/GameState"):
		var game_state: Node = get_node("/root/GameState")
		should_materialize = str(game_state.profile.get("echo", "Nenhum")) == required_echo
	set_materialized(should_materialize)

func set_materialized(enabled: bool) -> void:
	is_materialized = enabled
	if not is_node_ready():
		return
	collision.set_deferred("disabled", not enabled)
	architecture.visible = enabled
	order_lines.visible = enabled
	broken_state.visible = not enabled
