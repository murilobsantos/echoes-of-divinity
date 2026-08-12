class_name FrameAnimationLibrary
extends RefCounted

## Carrega sequências de frames numerados sem acoplar atores a dezenas de
## preloads. O diretório é o contrato de conteúdo: `0.png`, `1.png`...
## permanecem fáceis de substituir ou ampliar sem reescrever a IA.

static var _sequence_cache: Dictionary = {}

static func load_sequence(directory_path: String) -> Array[Texture2D]:
	var frames := try_load_sequence(directory_path)
	assert(not frames.is_empty(), "Animation sequence is empty: %s" % directory_path)
	return frames

## Variante tolerante para slots de arte ainda não entregues. Sistemas de
## apresentação podem preparar estados futuros sem produzir erros ou trocar a
## pose aprovada por um placeholder.
static func try_load_sequence(directory_path: String) -> Array[Texture2D]:
	if _sequence_cache.has(directory_path):
		# O array pertence ao consumidor; texturas são Resources imutáveis e podem
		# ser compartilhadas. Assim um ator não remove/reordena frames de outro.
		return (_sequence_cache[directory_path] as Array).duplicate()
	var frames: Array[Texture2D] = []
	var directory := DirAccess.open(directory_path)
	if directory == null:
		return frames
	var files := directory.get_files()
	var png_files: Array[String] = []
	for file_name in files:
		if file_name.get_extension().to_lower() == "png":
			png_files.append(file_name)
	png_files.sort_custom(func(a: String, b: String): return a.get_basename().to_int() < b.get_basename().to_int())
	for file_name in png_files:
		var texture := ResourceLoader.load(directory_path.path_join(file_name)) as Texture2D
		if texture != null:
			frames.append(texture)
	# Não cachear ausência: quando uma folha pendente for importada pelo editor,
	# o socket a encontra na próxima instância sem exigir reinício do projeto.
	if not frames.is_empty():
		_sequence_cache[directory_path] = frames.duplicate()
	return frames

static func clear_cache() -> void:
	_sequence_cache.clear()

static func cached_sequence_count() -> int:
	return _sequence_cache.size()
