extends RefCounted
class_name LocationCatalog

const DEFAULT_DATA_PATH: String = "res://data/locations.json"
const REQUIRED_FIELDS: Array[String] = ["id", "owner_id", "display_name", "background_asset_id"]

var error_message: String = ""
var _definitions_by_id: Dictionary = {}
var _definition_order: Array[String] = []


func load_from_file(dimension_catalog: DimensionCatalog, path: String = DEFAULT_DATA_PATH) -> bool:
	_clear()
	var result: Dictionary = ContentRegistry.read_json_file(path, "Location definition")
	if not bool(result["ok"]):
		return _reject(str(result["error"]))
	return load_definitions(result["data"], dimension_catalog)


func load_definitions(raw_definitions: Variant, dimension_catalog: DimensionCatalog) -> bool:
	_clear()
	if dimension_catalog == null:
		return _reject("A validated dimension catalog is required for location definitions.")
	if typeof(raw_definitions) != TYPE_ARRAY:
		return _reject("Location definitions must be a JSON array.")
	var raw_list: Array = raw_definitions
	for index: int in range(raw_list.size()):
		var problem: String = _add_definition(index, raw_list[index], dimension_catalog)
		if not problem.is_empty():
			return _reject(problem)
	error_message = ""
	return true


func has_location(location_id: String) -> bool:
	return _definitions_by_id.has(location_id)


func get_definition(location_id: String) -> Dictionary:
	if not _definitions_by_id.has(location_id):
		return {}
	return _definitions_by_id[location_id].duplicate(true)


func get_all_definitions() -> Array[Dictionary]:
	var definitions: Array[Dictionary] = []
	for location_id: String in _definition_order:
		definitions.append(_definitions_by_id[location_id].duplicate(true))
	return definitions


func location_ids() -> Array[String]:
	return _definition_order.duplicate()


func _add_definition(index: int, raw_definition: Variant, dimension_catalog: DimensionCatalog) -> String:
	if typeof(raw_definition) != TYPE_DICTIONARY:
		return "Location definition %d must be an object." % index
	var definition: Dictionary = raw_definition
	for required_field: String in REQUIRED_FIELDS:
		if not definition.has(required_field):
			return "Location definition %d is missing '%s'." % [index, required_field]
	if not ContentRegistry.is_valid_id(definition["id"]):
		return "Location definition %d must have a lowercase snake_case id." % index
	var location_id: String = str(definition["id"])
	if _definitions_by_id.has(location_id):
		return "Duplicate location ID '%s'." % location_id
	for key: Variant in definition:
		if not REQUIRED_FIELDS.has(str(key)):
			return "Location '%s' has unsupported field '%s'." % [location_id, str(key)]
	if ContentRegistry.text_field(definition, "display_name").is_empty():
		return "Location '%s' must have a non-empty display_name." % location_id
	if not ContentRegistry.is_valid_id(definition["owner_id"]):
		return "Location '%s' owner_id must be 'nursery' or a dimension ID." % location_id
	var owner_id: String = str(definition["owner_id"])
	if owner_id != ContentRegistry.NURSERY_OWNER_ID and not dimension_catalog.has_dimension(owner_id):
		return "Location '%s' is owned by unknown dimension '%s'." % [location_id, owner_id]
	if not ContentRegistry.is_valid_id(definition["background_asset_id"]):
		return "Location '%s' background_asset_id must be a stable asset ID." % location_id
	_definitions_by_id[location_id] = definition.duplicate(true)
	_definition_order.append(location_id)
	return ""


func _clear() -> void:
	_definitions_by_id.clear()
	_definition_order.clear()
	error_message = ""


func _reject(message: String) -> bool:
	_clear()
	error_message = message
	return false
