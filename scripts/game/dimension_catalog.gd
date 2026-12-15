extends RefCounted
class_name DimensionCatalog

const DEFAULT_DATA_PATH: String = "res://data/dimensions.json"
const STATUSES: Array[String] = ["canonical", "planned"]
const MIN_BOARD_WIDTH: int = 3
const MAX_BOARD_WIDTH: int = 6
const MIN_BOARD_HEIGHT: int = 3
const MAX_BOARD_HEIGHT: int = 7
const REQUIRED_FIELDS: Array[String] = [
	"id", "display_name", "status", "plant_family_ids", "character_ids",
	"story_chapter_ids", "unlock", "board_width", "board_height", "environment_asset_id"
]
const TEXT_FIELDS: Array[String] = [
	"subtitle", "world_history", "setting", "climate", "architecture_style", "inhabitant_summary"
]
const ID_LIST_FIELDS: Array[String] = [
	"plant_family_ids", "character_ids", "story_chapter_ids", "generator_ids", "resource_ids",
	"item_chain_ids", "order_ids", "quest_ids", "collectible_ids"
]

var error_message: String = ""
var _definitions_by_id: Dictionary = {}
var _definition_order: Array[String] = []


func load_from_file(path: String = DEFAULT_DATA_PATH) -> bool:
	_clear()
	var result: Dictionary = ContentRegistry.read_json_file(path, "Dimension definition")
	if not bool(result["ok"]):
		return _reject(str(result["error"]))
	return load_definitions(result["data"])


func load_definitions(raw_definitions: Variant) -> bool:
	_clear()
	if typeof(raw_definitions) != TYPE_ARRAY:
		return _reject("Dimension definitions must be a JSON array.")
	var raw_list: Array = raw_definitions
	for index: int in range(raw_list.size()):
		var problem: String = _add_definition(index, raw_list[index])
		if not problem.is_empty():
			return _reject(problem)

	var graph_problem: String = _validate_unlock_graph()
	if not graph_problem.is_empty():
		return _reject(graph_problem)
	error_message = ""
	return true


func has_dimension(dimension_id: String) -> bool:
	return _definitions_by_id.has(dimension_id)


func get_definition(dimension_id: String) -> Dictionary:
	if not _definitions_by_id.has(dimension_id):
		return {}
	return _definitions_by_id[dimension_id].duplicate(true)


func get_all_definitions() -> Array[Dictionary]:
	var definitions: Array[Dictionary] = []
	for dimension_id: String in _definition_order:
		definitions.append(_definitions_by_id[dimension_id].duplicate(true))
	return definitions


func dimension_ids() -> Array[String]:
	return _definition_order.duplicate()


# The first dimension with no unlock prerequisites; empty when the catalog is empty.
func starting_dimension_id() -> String:
	for dimension_id: String in _definition_order:
		if _unlock_prerequisites(dimension_id).is_empty():
			return dimension_id
	return ""


func _add_definition(index: int, raw_definition: Variant) -> String:
	if typeof(raw_definition) != TYPE_DICTIONARY:
		return "Dimension definition %d must be an object." % index
	var definition: Dictionary = raw_definition
	for required_field: String in REQUIRED_FIELDS:
		if not definition.has(required_field):
			return "Dimension definition %d is missing '%s'." % [index, required_field]
	if not ContentRegistry.is_valid_id(definition["id"]):
		return "Dimension definition %d must have a lowercase snake_case id." % index
	var dimension_id: String = str(definition["id"])
	if _definitions_by_id.has(dimension_id):
		return "Duplicate dimension ID '%s'." % dimension_id
	var problem: String = _validate_fields(dimension_id, definition)
	if not problem.is_empty():
		return problem

	var stored: Dictionary = definition.duplicate(true)
	stored["board_width"] = int(definition["board_width"])
	stored["board_height"] = int(definition["board_height"])
	var unlock: Dictionary = definition["unlock"]
	var normalized_prerequisites: Array = []
	for record: Dictionary in unlock["prerequisites"]:
		normalized_prerequisites.append(Prerequisite.normalized(record))
	stored["unlock"] = {"prerequisites": normalized_prerequisites}
	for list_field: String in ID_LIST_FIELDS:
		if not stored.has(list_field):
			stored[list_field] = []
	_definitions_by_id[dimension_id] = stored
	_definition_order.append(dimension_id)
	return ""


func _validate_fields(dimension_id: String, definition: Dictionary) -> String:
	if ContentRegistry.text_field(definition, "display_name").is_empty():
		return "Dimension '%s' must have a non-empty display_name." % dimension_id
	if typeof(definition["status"]) != TYPE_STRING or not STATUSES.has(str(definition["status"])):
		return "Dimension '%s' status must be canonical or planned." % dimension_id
	if ContentRegistry.bounded_integer(definition["board_width"], MIN_BOARD_WIDTH, MAX_BOARD_WIDTH) < 0:
		return "Dimension '%s' board_width must be an integer from %d to %d." % [dimension_id, MIN_BOARD_WIDTH, MAX_BOARD_WIDTH]
	if ContentRegistry.bounded_integer(definition["board_height"], MIN_BOARD_HEIGHT, MAX_BOARD_HEIGHT) < 0:
		return "Dimension '%s' board_height must be an integer from %d to %d." % [dimension_id, MIN_BOARD_HEIGHT, MAX_BOARD_HEIGHT]
	var bad_list: String = ContentRegistry.invalid_id_list_field(definition, ID_LIST_FIELDS)
	if not bad_list.is_empty():
		return "Dimension '%s' %s must be an array of unique stable IDs." % [dimension_id, bad_list]
	var bad_single: String = ContentRegistry.invalid_id_field(definition, ["environment_asset_id"], true)
	if bad_single.is_empty():
		bad_single = ContentRegistry.invalid_id_field(definition, ["icon_asset_id"], false)
	if not bad_single.is_empty():
		return "Dimension '%s' %s must be a stable asset ID." % [dimension_id, bad_single]
	var bad_text: String = ContentRegistry.invalid_text_field(definition, TEXT_FIELDS)
	if not bad_text.is_empty():
		return "Dimension '%s' %s must be text." % [dimension_id, bad_text]
	if definition.has("palette") and not ContentRegistry.is_string_array(definition["palette"]):
		return "Dimension '%s' palette must be an array of strings." % dimension_id
	return _validate_unlock(dimension_id, definition["unlock"])


func _validate_unlock(dimension_id: String, unlock: Variant) -> String:
	if typeof(unlock) != TYPE_DICTIONARY:
		return "Dimension '%s' unlock must be an object." % dimension_id
	var unlock_data: Dictionary = unlock
	if unlock_data.size() != 1 or not unlock_data.has("prerequisites"):
		return "Dimension '%s' unlock must contain only 'prerequisites'." % dimension_id
	var problem: String = Prerequisite.validate_list(unlock_data["prerequisites"])
	if not problem.is_empty():
		return "Dimension '%s' unlock: %s" % [dimension_id, problem]
	return ""


# Dimension-to-dimension edges only; ContentRegistry checks the graph across all content types.
func _validate_unlock_graph() -> String:
	if _definition_order.is_empty():
		return ""
	var graph: Dictionary = {}
	for dimension_id: String in _definition_order:
		var dependencies: Array = []
		for record: Dictionary in _unlock_prerequisites(dimension_id):
			if record["type"] != Prerequisite.TYPE_UNLOCKED_DIMENSION:
				continue
			var target: String = str(record["target_id"])
			if not _definitions_by_id.has(target):
				return "Dimension '%s' unlock references unknown dimension '%s'." % [dimension_id, target]
			dependencies.append(target)
		graph[dimension_id] = dependencies
	var cycle: Array[String] = Prerequisite.find_cycle(graph)
	if not cycle.is_empty():
		return "Dimension unlock requirements contain a cycle: %s." % " -> ".join(cycle)
	if starting_dimension_id().is_empty():
		return "At least one dimension must have no unlock prerequisites."
	return ""


func _unlock_prerequisites(dimension_id: String) -> Array:
	return _definitions_by_id[dimension_id]["unlock"]["prerequisites"]


func _clear() -> void:
	_definitions_by_id.clear()
	_definition_order.clear()
	error_message = ""


func _reject(message: String) -> bool:
	_clear()
	error_message = message
	return false
