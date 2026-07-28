class_name RuinTerrain
extends Node2D

## Constrói uma faixa de pedra a partir do atlas lateral aprovado. Não desenha
## colisão: cada sala continua dona da sua física. Assim, arte e navegação não
## se confundem e um tile não vira uma imagem grande com alpha errado.

const TILE_SIZE := 32
const ATLAS := preload("res://assets/tiles/chamber-ruins-atlas.png")

@export_range(1, 80) var width_tiles := 1
@export_range(1, 6) var height_tiles := 2
@export var surface_y := -24.0
@export var tint := Color(0.82, 0.9, 0.98, 1.0)
@export var layer := 0

# O atlas é 4×4. Estes recortes foram escolhidos como vocabulário de superfície
# e massa inferior, e são alternados de modo determinístico para evitar padrão
# de papel de parede sem introduzir ruído procedural por frame.
const TOP_REGIONS := [Rect2(64, 0, 32, 32), Rect2(0, 64, 32, 32), Rect2(32, 64, 32, 32)]
const BODY_REGIONS := [Rect2(64, 32, 32, 32), Rect2(96, 32, 32, 32), Rect2(64, 96, 32, 32)]

func _ready() -> void:
	for child in get_children():
		child.queue_free()
	var start_x := -width_tiles * TILE_SIZE * 0.5 + TILE_SIZE * 0.5
	for row in range(height_tiles):
		for column in range(width_tiles):
			var sprite := Sprite2D.new()
			var atlas_texture := AtlasTexture.new()
			atlas_texture.atlas = ATLAS
			atlas_texture.region = _region_for(column, row)
			sprite.texture = atlas_texture
			sprite.position = Vector2(start_x + column * TILE_SIZE, surface_y + TILE_SIZE * 0.5 + row * TILE_SIZE)
			sprite.modulate = tint
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			sprite.z_index = layer
			add_child(sprite)

func _region_for(column: int, row: int) -> Rect2:
	if row == 0:
		return TOP_REGIONS[posmod(column * 5 + width_tiles, TOP_REGIONS.size())]
	return BODY_REGIONS[posmod(column * 3 + row, BODY_REGIONS.size())]
