extends SceneTree

# Source art is deliberately preserved. Runtime derivatives are resized to the
# largest logical footprint actually needed by the 640x360 presentation, using
# nearest-neighbour sampling so imported concept density becomes stable pixels.
const JOBS := [
	{
		"source": "res://assets/backgrounds/chamber-awakening-faceless-v1.png",
		"output": "res://assets/backgrounds/chamber-awakening-faceless-pixel-v1.png",
		"size": Vector2i(1280, 494),
	},
	{
		"source": "res://assets/backgrounds/gardens-fallen-colossus-v1.png",
		"output": "res://assets/backgrounds/gardens-fallen-colossus-pixel-v1.png",
		"size": Vector2i(1280, 584),
	},
	{
		"source": "res://assets/backgrounds/archive-memory-background-v1.png",
		"output": "res://assets/backgrounds/archive-memory-background-pixel-v1.png",
		"size": Vector2i(602, 546),
	},
	{
		"source": "res://assets/backgrounds/freedom-threshold-background-v1.png",
		"output": "res://assets/backgrounds/freedom-threshold-background-pixel-v1.png",
		"size": Vector2i(1268, 621),
	},
	{
		"source": "res://assets/backgrounds/sanctuary-last-herald-arena-v2.png",
		"output": "res://assets/backgrounds/sanctuary-last-herald-arena-pixel-v1.png",
		"size": Vector2i(1279, 720),
	},
]

func _initialize() -> void:
	var failed := false
	for job in JOBS:
		var source_path: String = job["source"]
		var output_path: String = job["output"]
		var target_size: Vector2i = job["size"]
		var image := Image.load_from_file(source_path)
		if image == null or image.is_empty():
			push_error("Não foi possível ler %s" % source_path)
			failed = true
			continue
		var source_size := image.get_size()
		image.resize(target_size.x, target_size.y, Image.INTERPOLATE_NEAREST)
		var result := image.save_png(ProjectSettings.globalize_path(output_path))
		if result != OK:
			push_error("Falha %s ao salvar %s" % [result, output_path])
			failed = true
			continue
		print("PIXEL_BG %s %s -> %s" % [output_path.get_file(), source_size, target_size])
	quit(1 if failed else 0)
