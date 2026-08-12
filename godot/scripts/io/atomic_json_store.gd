class_name AtomicJsonStore
extends RefCounted

## Persistência JSON transacional reutilizável.
## O chamador escolhe os três caminhos; nenhum sistema precisa sobrescrever seu
## único arquivo válido nem duplicar a sequência pending -> backup -> main.

static func read_dictionary(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK:
		return null
	return parser.data if parser.data is Dictionary else null

static func write_dictionary(data: Dictionary, main_path: String, temp_path: String, backup_path: String, indent := "") -> Error:
	return write_serialized_dictionary(JSON.stringify(data, indent), main_path, temp_path, backup_path)

static func write_serialized_dictionary(serialized: String, main_path: String, temp_path: String, backup_path: String) -> Error:
	var absolute_main := ProjectSettings.globalize_path(main_path)
	var absolute_temp := ProjectSettings.globalize_path(temp_path)
	var absolute_backup := ProjectSettings.globalize_path(backup_path)
	if FileAccess.file_exists(temp_path):
		var stale_error := DirAccess.remove_absolute(absolute_temp)
		if stale_error != OK:
			return stale_error
	var pending := FileAccess.open(temp_path, FileAccess.WRITE)
	if pending == null:
		return FileAccess.get_open_error()
	pending.store_string(serialized)
	pending.flush()
	pending.close()
	if read_dictionary(temp_path) == null:
		DirAccess.remove_absolute(absolute_temp)
		return ERR_FILE_CORRUPT
	var previous_moved := false
	if FileAccess.file_exists(main_path):
		if FileAccess.file_exists(backup_path):
			var remove_error := DirAccess.remove_absolute(absolute_backup)
			if remove_error != OK:
				DirAccess.remove_absolute(absolute_temp)
				return remove_error
		var backup_error := DirAccess.rename_absolute(absolute_main, absolute_backup)
		if backup_error != OK:
			DirAccess.remove_absolute(absolute_temp)
			return backup_error
		previous_moved = true
	var promote_error := DirAccess.rename_absolute(absolute_temp, absolute_main)
	if promote_error == OK:
		return OK
	if previous_moved and FileAccess.file_exists(backup_path):
		DirAccess.rename_absolute(absolute_backup, absolute_main)
	return promote_error
