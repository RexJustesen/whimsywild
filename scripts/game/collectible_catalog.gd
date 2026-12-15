extends RefCounted
class_name CollectibleCatalog

const DEFAULT_DATA_PATH: String = "res://data/collectibles.json"
const DISCOVER_ITEM: String = "discover_item"
const REQUIRED_FIELDS: Array[String] = ["id", "dimension_id", "display_name", "rarity", "unlock_condition"]
const TEXT_FIELDS: Array[String] = ["category", "description", "collection_page"]

var error_message: String = ""
var _definitions_by_id: Dictionary = {}
var _definition_order: Array[String] = []


func load_from_file(dimension_catalog: DimensionCatalog, path: String = DEFAULT_DATA_PATH) -> bool:
	_clear()
	var result: Dictionary = ContentRegistry.read_json_file(path, "Collectible definition")
	if not bool(result["ok"]):
		return _reject(str(result["error"]))
	return load_definitions(result["data"], dimension_catalog)


func load_definitions(raw_definitions: Variant, dimension_catalog: DimensionCatalog) -> bool:
	_clear()
	if dimension_catalog == null:
		return _reject("A validated dimension catalog is required for collectible definitions.")
	if typeof(raw_definitions) != TYPE_ARRAY:
		return _reject("Collectible definitions must be a JSON array.")
	var raw_list: Array = raw_definitions
	for index: int in range(raw_list.size()):
		var problem: String = _add_definition(index, raw_list[index], dimension_catalog)
		if not problem.is_empty():
			return _reject(problem)
	error_message = ""
	return true


func has_collectible(collectible_id: String) -> bool:
	return _definitions_by_id.has(collectible_id)


func get_definition(collectible_id: String) -> Dictionary:
	if not _definitions_by_id.has(collectible_id):
		return {}
	return _definitions_by_id[collectible_id].duplicate(true)


func get_all_definitions() -> Array[Dictionary]:
	var definitions: Array[Dictionary] = []
	for collectible_id: String in _definition_order:
		definitions.append(_definitions_by_id[collectible_id].duplicate(true))
	return definitions


func collectible_ids() -> Array[String]:
	return _definition_order.duplicate()


func _add_definition(index: int, raw_definition: Variant, dimension_catalog: DimensionCatalog) -> String:
	if typeof(raw_definition) != TYPE_DICTIONARY:
		return "Collectible definition %d must be an object." % index
	var definition: Dictionary = raw_definition
	for required_field: String in REQUIRED_FIELDS:
		if not definition.has(required_field):
			return "Collectible definition %d is missing '%s'." % [index, required_field]
	if not ContentRegistry.is_valid_id(definition["id"]):
		return "Collectible definition %d must have a lowercase snake_case id." % index
	var collectible_id: String = str(definition["id"])
	if _definitions_by_id.has(collectible_id):
		return "Duplicate collectible ID '%s'." % collectible_id
	var problem: String = _validate_fields(collectible_id, definition, dimension_catalog)
	if not problem.is_empty():
		return problem

	var stored: Dictionary = definition.duplicate(true)
	var unlock_condition: Dictionary = definition["unlock_condition"]
	if unlock_condition["type"] != DISCOVER_ITEM:
		stored["unlock_condition"] = Prerequisite.normalized(unlock_condition)
	_definitions_by_id[collectible_id] = stored
	_definition_order.append(collectible_id)
	return ""


func _validate_fields(collectible_id: String, definition: Dictionary, dimension_catalog: DimensionCatalog) -> String:
	if not ContentRegistry.is_valid_id(definition["dimension_id"]) or not dimension_catalog.has_dimension(str(definition["dimension_id"])):
		return "Collectible '%s' references unknown dimension '%s'." % [collectible_id, str(definition["dimension_id"])]
	if ContentRegistry.text_field(definition, "display_name").is_empty():
		return "Collectible '%s' must have a non-empty display_name." % collectible_id
	if BotanicalCatalog.rarity_from_name(definition["rarity"]) < 0:
		return "Collectible '%s' has unknown rarity '%s'." % [collectible_id, str(definition["rarity"])]
	if not ContentRegistry.invalid_text_field(definition, TEXT_FIELDS).is_empty():
		return "Collectible '%s' category, description, and collection_page must be text." % collectible_id
	if not ContentRegistry.invalid_id_field(definition, ["art_asset_id"], false).is_empty():
		return "Collectible '%s' art_asset_id must be a stable asset ID or null." % collectible_id
	return _validate_unlock_condition(collectible_id, definition["unlock_condition"])


# CollectibleDefinition.unlock_condition is a Prerequisite or {"type": "discover_item", "target_id": item ID}.
func _validate_unlock_condition(collectible_id: String, condition: Variant) -> String:
	if typeof(condition) == TYPE_DICTIONARY and (condition as Dictionary).get("type") == DISCOVER_ITEM:
		var record: Dictionary = condition
		if record.size() != 2 or not ContentRegistry.is_valid_id(record.get("target_id")):
			return "Collectible '%s' discover_item condition must contain only type and a stable item target_id." % collectible_id
		return ""
	var problem: String = Prerequisite.validate(condition)
	if not problem.is_empty():
		return "Collectible '%s' unlock_condition: %s" % [collectible_id, problem]
	return ""


func _clear() -> void:
	_definitions_by_id.clear()
	_definition_order.clear()
	error_message = ""


func _reject(message: String) -> bool:
	_clear()
	error_message = message
	return false
