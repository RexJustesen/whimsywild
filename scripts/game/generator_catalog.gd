extends RefCounted
class_name GeneratorCatalog

const DEFAULT_DATA_PATH: String = "res://data/generators.json"
const MAX_LEVEL: int = 1000
const MAX_COOLDOWN_SECONDS: int = 86400
const MAX_ACTIVATION_COST: int = 1000000

var error_message: String = ""
var _definitions_by_id: Dictionary = {}
var _definition_order: Array[String] = []


func load_from_file(item_catalog: ItemCatalog, path: String = DEFAULT_DATA_PATH) -> bool:
	_clear()
	if not FileAccess.file_exists(path):
		return _reject("Generator definition file does not exist: %s" % path)
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return _reject(
			"Could not open generator definition file %s: %s"
			% [path, error_string(FileAccess.get_open_error())]
		)
	var json_text: String = file.get_as_text()
	file.close()
	var parser: JSON = JSON.new()
	if parser.parse(json_text) != OK:
		return _reject(
			"Could not parse generator definition file %s at line %d: %s"
			% [path, parser.get_error_line(), parser.get_error_message()]
		)
	return load_definitions(parser.data, item_catalog)


func load_definitions(raw_definitions: Variant, item_catalog: ItemCatalog) -> bool:
	_clear()
	if item_catalog == null:
		return _reject("A validated item catalog is required for generator definitions.")
	if typeof(raw_definitions) != TYPE_ARRAY:
		return _reject("Generator definitions must be a JSON array.")
	var raw_list: Array = raw_definitions
	if raw_list.is_empty():
		return _reject("At least one generator definition is required.")

	var used_board_items: Dictionary = {}
	for index: int in range(raw_list.size()):
		var raw_definition: Variant = raw_list[index]
		if typeof(raw_definition) != TYPE_DICTIONARY:
			return _reject("Generator definition %d must be an object." % index)
		var definition: Dictionary = raw_definition
		for required_field: String in [
			"id", "display_name", "level", "board_item_id", "output_item_id"
		]:
			if not definition.has(required_field):
				return _reject("Generator definition %d is missing '%s'." % [index, required_field])

		var generator_id: String = _string_field(definition, "id")
		if generator_id.is_empty():
			return _reject("Generator definition %d must have a non-empty string id." % index)
		if _definitions_by_id.has(generator_id):
			return _reject("Duplicate generator ID '%s'." % generator_id)
		var display_name: String = _string_field(definition, "display_name")
		if display_name.is_empty():
			return _reject("Generator '%s' must have a non-empty display_name." % generator_id)

		var level: int = _bounded_integer(definition["level"], 1, MAX_LEVEL)
		if level < 0:
			return _reject("Generator '%s' level must be a positive integer." % generator_id)

		var board_item_id: String = _string_field(definition, "board_item_id")
		if not item_catalog.has_item(board_item_id) or not item_catalog.is_generator(board_item_id):
			return _reject("Generator '%s' must occupy a catalog item of kind generator." % generator_id)
		if used_board_items.has(board_item_id):
			return _reject("Generators '%s' and '%s' share a board item." % [used_board_items[board_item_id], generator_id])
		used_board_items[board_item_id] = generator_id

		var output_item_id: String = _string_field(definition, "output_item_id")
		if not item_catalog.has_item(output_item_id) or item_catalog.is_fixture(output_item_id):
			return _reject("Generator '%s' must output a known non-generator item." % generator_id)

		var activation_cost: int = 0
		if definition.has("activation_cost"):
			activation_cost = _bounded_integer(definition["activation_cost"], 0, MAX_ACTIVATION_COST)
			if activation_cost < 0:
				return _reject("Generator '%s' activation_cost must be a nonnegative integer." % generator_id)
		var cooldown_seconds: int = 0
		if definition.has("cooldown_seconds"):
			cooldown_seconds = _bounded_integer(definition["cooldown_seconds"], 0, MAX_COOLDOWN_SECONDS)
			if cooldown_seconds < 0:
				return _reject("Generator '%s' cooldown_seconds must be a nonnegative integer." % generator_id)

		var dimension_id: String = ""
		if definition.has("dimension_id") and definition["dimension_id"] != null:
			var dimension_value: Variant = definition["dimension_id"]
			if typeof(dimension_value) != TYPE_STRING or not ContentRegistry.is_valid_id(dimension_value):
				return _reject("Generator '%s' dimension_id must be a snake_case id." % generator_id)
			dimension_id = str(dimension_value)

		_definitions_by_id[generator_id] = {
			"id": generator_id,
			"display_name": display_name,
			"level": level,
			"dimension_id": dimension_id,
			"board_item_id": board_item_id,
			"output_item_id": output_item_id,
			"activation_cost": activation_cost,
			"cooldown_seconds": cooldown_seconds
		}
		_definition_order.append(generator_id)
	error_message = ""
	return true


func has_generator(generator_id: String) -> bool:
	return _definitions_by_id.has(generator_id)


func get_definition(generator_id: String) -> Dictionary:
	if not _definitions_by_id.has(generator_id):
		return {}
	return _definitions_by_id[generator_id].duplicate(true)


func generator_ids() -> Array[String]:
	return _definition_order.duplicate()


func default_generator_id() -> String:
	return "" if _definition_order.is_empty() else _definition_order[0]


# Generators that declare the dimension, in definition order.
func generators_for_dimension(dimension_id: String) -> Array[String]:
	var result: Array[String] = []
	for generator_id: String in _definition_order:
		if _definitions_by_id[generator_id]["dimension_id"] == dimension_id:
			result.append(generator_id)
	return result


func generator_for_board_item(board_item_id: String) -> String:
	for generator_id: String in _definition_order:
		if _definitions_by_id[generator_id]["board_item_id"] == board_item_id:
			return generator_id
	return ""


func _string_field(definition: Dictionary, field: String) -> String:
	var value: Variant = definition.get(field)
	if typeof(value) != TYPE_STRING:
		return ""
	return str(value).strip_edges()


# Returns -1 when value is not an integer within [minimum, maximum].
func _bounded_integer(value: Variant, minimum: int, maximum: int) -> int:
	if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
		return -1
	var number: float = float(value)
	if not is_finite(number) or number != floor(number):
		return -1
	if number < float(minimum) or number > float(maximum):
		return -1
	return int(number)


func _clear() -> void:
	_definitions_by_id.clear()
	_definition_order.clear()
	error_message = ""


func _reject(message: String) -> bool:
	_clear()
	error_message = message
	return false
