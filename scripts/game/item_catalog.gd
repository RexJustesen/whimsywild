extends RefCounted
class_name ItemCatalog

const DEFAULT_DATA_PATH: String = "res://data/moonflower_items.json"
const KIND_ITEM: String = "item"
const KIND_GENERATOR: String = "generator"
const KIND_CRATE: String = "crate"
const KINDS: Array[String] = [KIND_ITEM, KIND_GENERATOR, KIND_CRATE]
const MAX_TIER: int = 1000

var error_message: String = ""
var _definitions_by_id: Dictionary = {}
var _definition_order: Array[String] = []


func load_from_file(path: String = DEFAULT_DATA_PATH) -> bool:
	_clear()
	if not FileAccess.file_exists(path):
		return _reject("Item definition file does not exist: %s" % path)

	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return _reject(
			"Could not open item definition file %s: %s"
			% [path, error_string(FileAccess.get_open_error())]
		)
	var json_text: String = file.get_as_text()
	file.close()

	var parser: JSON = JSON.new()
	var parse_error: Error = parser.parse(json_text)
	if parse_error != OK:
		return _reject(
			"Could not parse item definition file %s at line %d: %s"
			% [path, parser.get_error_line(), parser.get_error_message()]
		)
	return load_definitions(parser.data)


func load_definitions(raw_definitions: Variant) -> bool:
	_clear()
	if typeof(raw_definitions) != TYPE_ARRAY:
		return _reject("Item definitions must be a JSON array.")
	var raw_list: Array = raw_definitions
	if raw_list.is_empty():
		return _reject("At least one item definition is required.")

	for index: int in range(raw_list.size()):
		var raw_definition: Variant = raw_list[index]
		if typeof(raw_definition) != TYPE_DICTIONARY:
			return _reject("Item definition %d must be an object." % index)
		var definition: Dictionary = raw_definition
		for required_field: String in ["id", "display_name", "tier", "next_id"]:
			if not definition.has(required_field):
				return _reject("Item definition %d is missing required field '%s'." % [index, required_field])

		var id_value: Variant = definition["id"]
		if typeof(id_value) != TYPE_STRING or str(id_value).strip_edges().is_empty():
			return _reject("Item definition %d must have a non-empty string ID." % index)
		var item_id: String = str(id_value)
		if _definitions_by_id.has(item_id):
			return _reject("Duplicate item ID '%s'." % item_id)

		var display_name_value: Variant = definition["display_name"]
		if typeof(display_name_value) != TYPE_STRING or str(display_name_value).strip_edges().is_empty():
			return _reject("Item '%s' must have a non-empty display_name." % item_id)

		var tier_value: Variant = definition["tier"]
		if typeof(tier_value) != TYPE_INT and typeof(tier_value) != TYPE_FLOAT:
			return _reject("Item '%s' must have a positive integer tier." % item_id)
		var tier_number: float = float(tier_value)
		if not is_finite(tier_number) or tier_number != floor(tier_number) or tier_number < 1.0:
			return _reject("Item '%s' must have a positive integer tier." % item_id)
		if tier_number > float(MAX_TIER):
			return _reject("Item '%s' has an unexpected tier %s." % [item_id, str(tier_value)])

		var next_id_value: Variant = definition["next_id"]
		if next_id_value != null and (
			typeof(next_id_value) != TYPE_STRING or str(next_id_value).strip_edges().is_empty()
		):
			return _reject("Item '%s' next_id must be a stable ID or null." % item_id)
		if next_id_value != null and str(next_id_value) == item_id:
			return _reject("Item '%s' cannot be its own next item." % item_id)

		var kind: String = KIND_ITEM
		if definition.has("kind"):
			var kind_value: Variant = definition["kind"]
			if typeof(kind_value) != TYPE_STRING or not KINDS.has(str(kind_value)):
				return _reject("Item '%s' has an unsupported kind." % item_id)
			kind = str(kind_value)
		if kind != KIND_ITEM and next_id_value != null:
			return _reject("%s item '%s' cannot have a next_id." % [kind.capitalize(), item_id])

		_definitions_by_id[item_id] = {
			"id": item_id,
			"display_name": str(display_name_value),
			"tier": int(tier_number),
			"next_id": next_id_value,
			"kind": kind
		}
		_definition_order.append(item_id)

	var chain_error: String = _validate_chains()
	if not chain_error.is_empty():
		return _reject(chain_error)
	error_message = ""
	return true


func has_item(item_id: String) -> bool:
	return _definitions_by_id.has(item_id)


func get_definition(item_id: String) -> Dictionary:
	if not _definitions_by_id.has(item_id):
		return {}
	return _definitions_by_id[item_id].duplicate(true)


func get_all_definitions() -> Array[Dictionary]:
	var definitions: Array[Dictionary] = []
	for item_id: String in _definition_order:
		definitions.append(_definitions_by_id[item_id].duplicate(true))
	return definitions


func is_generator(item_id: String) -> bool:
	return _definitions_by_id.has(item_id) and _definitions_by_id[item_id]["kind"] == KIND_GENERATOR


func is_crate(item_id: String) -> bool:
	return _definitions_by_id.has(item_id) and _definitions_by_id[item_id]["kind"] == KIND_CRATE


# Generators and crates are fixed board pieces: they never merge, are discarded, or satisfy orders.
func is_fixture(item_id: String) -> bool:
	return is_generator(item_id) or is_crate(item_id)


func kind_of(item_id: String) -> String:
	return str(_definitions_by_id[item_id]["kind"]) if _definitions_by_id.has(item_id) else ""


# The last tier of a merge chain: an ordinary item with nothing to merge into.
func is_finished(item_id: String) -> bool:
	return _definitions_by_id.has(item_id) and not is_fixture(item_id) and next_item_id(item_id).is_empty()


# The first crate item in definition order, or empty when the catalog has none.
func crate_item_id() -> String:
	for item_id: String in _definition_order:
		if is_crate(item_id):
			return item_id
	return ""


func next_item_id(item_id: String) -> String:
	if not _definitions_by_id.has(item_id):
		return ""
	var next_value: Variant = _definitions_by_id[item_id]["next_id"]
	return "" if next_value == null else str(next_value)


func can_merge(item_id: String) -> bool:
	return not is_fixture(item_id) and not next_item_id(item_id).is_empty()


func _validate_chains() -> String:
	var predecessors: Dictionary = {}
	for item_id: String in _definition_order:
		var next_value: Variant = _definitions_by_id[item_id]["next_id"]
		if next_value == null:
			continue
		var next_id: String = str(next_value)
		if not _definitions_by_id.has(next_id):
			return "Item '%s' references unknown next_id '%s'." % [item_id, next_id]
		if is_fixture(next_id):
			return "Item '%s' cannot advance into %s '%s'." % [item_id, kind_of(next_id), next_id]
		if predecessors.has(next_id):
			return "Items '%s' and '%s' both advance into '%s'." % [predecessors[next_id], item_id, next_id]
		predecessors[next_id] = item_id

	var visited: Dictionary = {}
	for item_id: String in _definition_order:
		if is_fixture(item_id) or predecessors.has(item_id):
			continue
		var expected_tier: int = 1
		var current_id: String = item_id
		while not current_id.is_empty():
			if visited.has(current_id):
				return "Item chain contains a cycle at '%s'." % current_id
			visited[current_id] = true
			var current: Dictionary = _definitions_by_id[current_id]
			if int(current["tier"]) != expected_tier:
				return "Item '%s' must have tier %d in its chain." % [current_id, expected_tier]
			expected_tier += 1
			var following: Variant = current["next_id"]
			current_id = "" if following == null else str(following)

	for item_id: String in _definition_order:
		if not is_fixture(item_id) and not visited.has(item_id):
			return "Item '%s' is part of a cycle or unreachable chain." % item_id
	return ""


func _clear() -> void:
	_definitions_by_id.clear()
	_definition_order.clear()
	error_message = ""


func _reject(message: String) -> bool:
	_clear()
	error_message = message
	return false
