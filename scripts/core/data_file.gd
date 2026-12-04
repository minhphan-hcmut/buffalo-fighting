class_name DataFile
extends RefCounted
## Reads the JSON config files under res://data/.


## Parsed Dictionary at `path`. Reports missing files, malformed JSON, and non-object roots.
static func load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("JSON config file is missing: %s" % path)
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Could not read JSON config file '%s' (error %d)" % [path, FileAccess.get_open_error()])
		return {}
	var source := file.get_as_text()
	file.close()
	var parser := JSON.new()
	var parse_error := parser.parse(source)
	if parse_error != OK:
		push_error("Invalid JSON in '%s' at line %d: %s" % [path, parser.get_error_line(), parser.get_error_message()])
		return {}
	if not parser.data is Dictionary:
		push_error("JSON config root must be an object: %s" % path)
		return {}
	return parser.data


## Checks required keys and their expected Variant types, reporting every issue.
static func validate_object(data: Dictionary, path: String, required: Dictionary) -> bool:
	var valid := true
	for key: String in required:
		if not data.has(key):
			push_error("Missing required key '%s' in %s" % [key, path])
			valid = false
		elif typeof(data[key]) != int(required[key]):
			push_error("Invalid type for '%s' in %s: expected %s" % [key, path, type_string(int(required[key]))])
			valid = false
	return valid
