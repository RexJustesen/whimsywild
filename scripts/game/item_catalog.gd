extends RefCounted
class_name ItemCatalog

const DEFAULT_DATA_PATH: String = "res://data/moonflower_items.json"
const EXPECTED_IDS: Array[String] = [
	"moonflower_seed",
	"moonflower_sprout",
	"moonflower_bloom"
]

var error_message: String = ""
var _definitions_by_id: Dictionary = {}


func load_from_file(path: String = DEFAULT_DATA_PATH) -> bool:
	_definitions_by_id.clear()
	error_message = ""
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
	_definitions_by_id.clear()
	error_message = ""
	if typeof(raw_definitions) != TYPE_ARRAY:
		return _reject("Item definitions must be a JSON array.")
	if raw_definitions.size() != EXPECTED_IDS.size():
		return _reject(
			"Expected exactly %d Moonflower item definitions; received %d."
			% [EXPECTED_IDS.size(), raw_definitions.size()]
		)

	var definitions_by_tier: Dictionary = {}
	for index: int in range(raw_definitions.size()):
		var raw_definition: Variant = raw_definitions[index]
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
		if not EXPECTED_IDS.has(item_id):
			return _reject("Item definition uses unknown stable ID '%s'." % item_id)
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
		if tier_number > float(EXPECTED_IDS.size()):
			return _reject("Item '%s' has an unexpected tier %s." % [item_id, str(tier_value)])
		var tier: int = int(tier_value)
		if definitions_by_tier.has(tier):
			return _reject("Duplicate item tier %d." % tier)

		var next_id_value: Variant = definition["next_id"]
		if next_id_value != null and (
			typeof(next_id_value) != TYPE_STRING or str(next_id_value).strip_edges().is_empty()
		):
			return _reject("Item '%s' next_id must be a stable ID or null." % item_id)

		var clean_definition: Dictionary = {
			"id": item_id,
			"display_name": str(display_name_value),
			"tier": tier,
			"next_id": next_id_value
		}
		_definitions_by_id[item_id] = clean_definition
		definitions_by_tier[tier] = item_id

	for expected_id: String in EXPECTED_IDS:
		if not _definitions_by_id.has(expected_id):
			return _reject("Missing required Moonflower tier '%s'." % expected_id)

	for item_id: String in EXPECTED_IDS:
		var definition: Dictionary = _definitions_by_id[item_id]
		var next_id_value: Variant = definition["next_id"]
		if next_id_value != null and not _definitions_by_id.has(str(next_id_value)):
			return _reject("Item '%s' references unknown next_id '%s'." % [item_id, str(next_id_value)])

	var visited_ids: Dictionary = {}
	var current_id: String = EXPECTED_IDS[0]
	while not current_id.is_empty():
		if visited_ids.has(current_id):
			return _reject("Moonflower chain contains a cycle at '%s'." % current_id)
		visited_ids[current_id] = true
		var current_definition: Dictionary = _definitions_by_id[current_id]
		var following_id: Variant = current_definition["next_id"]
		if following_id == null:
			break
		current_id = str(following_id)

	if visited_ids.size() != EXPECTED_IDS.size() or current_id != EXPECTED_IDS[EXPECTED_IDS.size() - 1]:
		return _reject("Moonflower definitions must form one complete seed-to-bloom chain.")

	for tier_index: int in range(EXPECTED_IDS.size()):
		var expected_id: String = EXPECTED_IDS[tier_index]
		var definition: Dictionary = _definitions_by_id[expected_id]
		var expected_next_id: Variant = null
		if tier_index < EXPECTED_IDS.size() - 1:
			expected_next_id = EXPECTED_IDS[tier_index + 1]
		if int(definition["tier"]) != tier_index + 1:
			return _reject("Item '%s' must have tier %d." % [expected_id, tier_index + 1])
		if definition["next_id"] != expected_next_id:
			return _reject("Item '%s' has an invalid next_id for the Moonflower chain." % expected_id)
		if definitions_by_tier.get(tier_index + 1, "") != expected_id:
			return _reject("Moonflower tier %d must be '%s'." % [tier_index + 1, expected_id])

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
	for item_id: String in EXPECTED_IDS:
		if _definitions_by_id.has(item_id):
			definitions.append(_definitions_by_id[item_id].duplicate(true))
	return definitions


func _reject(message: String) -> bool:
	_definitions_by_id.clear()
	error_message = message
	return false
