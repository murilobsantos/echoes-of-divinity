extends SceneTree

## Invólucro de linha de comando para drivers visuais que herdam Node.
## Uso:
## godot --path . --script res://godot/tests/capture_runner.gd -- \
##   --driver=res://godot/tests/visual_capture_driver.gd \
##   --set=target_scene=res://godot/scenes/gardens_dead.tscn \
##   --set=output_file=res://tmp/audit-captures/jardins.png

func _initialize() -> void:
	var driver_path := ""
	var overrides: Dictionary = {}
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--driver="):
			driver_path = argument.trim_prefix("--driver=").strip_edges()
		elif argument.begins_with("--set="):
			var assignment := argument.trim_prefix("--set=")
			var separator := assignment.find("=")
			if separator > 0:
				overrides[assignment.left(separator)] = assignment.substr(separator + 1)
	if driver_path.is_empty():
		push_error("CaptureRunner exige --driver=res://caminho/do/driver.gd")
		quit(2)
		return
	if not driver_path.begins_with("res://godot/tests/") or not ResourceLoader.exists(driver_path):
		push_error("Driver de captura inválido ou fora da suíte de QA: %s" % driver_path)
		quit(2)
		return
	var driver_script := load(driver_path) as Script
	if driver_script == null:
		push_error("Não foi possível carregar o driver de captura: %s" % driver_path)
		quit(2)
		return
	var driver_instance = driver_script.new()
	if not driver_instance is Node:
		push_error("O driver de captura precisa herdar Node: %s" % driver_path)
		quit(2)
		return
	var allowed_properties: Dictionary = {}
	for property_info in driver_instance.get_property_list():
		allowed_properties[str(property_info.name)] = true
	for property_name in overrides:
		if not allowed_properties.has(property_name):
			push_error("Propriedade de captura desconhecida: %s" % property_name)
			quit(2)
			return
		driver_instance.set(property_name, overrides[property_name])
	root.add_child(driver_instance)
