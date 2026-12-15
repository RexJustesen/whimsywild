extends RefCounted
class_name CharacterCatalog

const DEFAULT_DATA_PATH: String = "res://data/characters.json"
const REQUIRED_FIELDS: Array[String] = ["id", "full_name", "home_dimension_id"]
const TEXT_FIELDS: Array[String] = ["nickname", "character_type", "role", "dialogue_voice"]
const TEXT_OR_LIST_FIELDS: Array[String] = [
	"personality", "strengths", "weaknesses", "motivations", "history", "visual_description",
	"clothing", "silhouette", "palette", "distinguishing_features", "development"
]
const ID_LIST_FIELDS: Array[String] = [
	"relationship_ids", "expression_ids", "animation_ids", "example_dialogue_ids", "quest_ids", "order_ids"
]
const OPTIONAL_ID_FIELDS: Array[String] = ["introduction_scene_id", "portrait_asset_id", "sprite_asset_id"]

var error_message: String = ""
var _definitions_by_id: Dictionary = {}
var _definition_order: Array[String] = []


func load_from_file(dimension_catalog: DimensionCatalog, path: String = DEFAULT_DATA_PATH) -> bool:
	_clear()
	var result: Dictionary = ContentRegistry.read_json_file(path, "Character definition")
	if not bool(result["ok"]):
		return _reject(str(result["error"]))
	return load_definitions(result["data"], dimension_catalog)


func load_definitions(raw_definitions: Variant, dimension_catalog: DimensionCatalog) -> bool:
	_clear()
	if dimension_catalog == null:
		return _reject("A validated dimension catalog is required for character definitions.")
	if typeof(raw_definitions) != TYPE_ARRAY:
		return _reject("Character definitions must be a JSON array.")
	var raw_list: Array = raw_definitions
	for index: int in range(raw_list.size()):
		var problem: String = _add_definition(index, raw_list[index], dimension_catalog)
		if not problem.is_empty():
			return _reject(problem)
	for character_id: String in _definition_order:
		for related_id: String in _definitions_by_id[character_id]["relationship_ids"]:
			if related_id == character_id:
				return _reject("Character '%s' cannot be its own relationship." % character_id)
			if not _definitions_by_id.has(related_id):
				return _reject("Character '%s' references unknown relationship '%s'." % [character_id, related_id])
	error_message = ""
	return true


func has_character(character_id: String) -> bool:
	return _definitions_by_id.has(character_id)


func get_definition(character_id: String) -> Dictionary:
	if not _definitions_by_id.has(character_id):
		return {}
	return _definitions_by_id[character_id].duplicate(true)


func get_all_definitions() -> Array[Dictionary]:
	var definitions: Array[Dictionary] = []
	for character_id: String in _definition_order:
		definitions.append(_definitions_by_id[character_id].duplicate(true))
	return definitions


func character_ids() -> Array[String]:
	return _definition_order.duplicate()


func has_expression(character_id: String, expression_id: String) -> bool:
	if not _definitions_by_id.has(character_id):
		return false
	var expressions: Array = _definitions_by_id[character_id]["expression_ids"]
	return expressions.has(expression_id)


func _add_definition(index: int, raw_definition: Variant, dimension_catalog: DimensionCatalog) -> String:
	if typeof(raw_definition) != TYPE_DICTIONARY:
		return "Character definition %d must be an object." % index
	var definition: Dictionary = raw_definition
	for required_field: String in REQUIRED_FIELDS:
		if not definition.has(required_field):
			return "Character definition %d is missing '%s'." % [index, required_field]
	if not ContentRegistry.is_valid_id(definition["id"]):
		return "Character definition %d must have a lowercase snake_case id." % index
	var character_id: String = str(definition["id"])
	if _definitions_by_id.has(character_id):
		return "Duplicate character ID '%s'." % character_id
	var problem: String = _validate_fields(character_id, definition, dimension_catalog)
	if not problem.is_empty():
		return problem

	var stored: Dictionary = definition.duplicate(true)
	for list_field: String in ID_LIST_FIELDS:
		if not stored.has(list_field):
			stored[list_field] = []
	_definitions_by_id[character_id] = stored
	_definition_order.append(character_id)
	return ""


func _validate_fields(character_id: String, definition: Dictionary, dimension_catalog: DimensionCatalog) -> String:
	if ContentRegistry.text_field(definition, "full_name").is_empty():
		return "Character '%s' must have a non-empty full_name." % character_id
	if not ContentRegistry.is_valid_id(definition["home_dimension_id"]):
		return "Character '%s' home_dimension_id must be 'nursery' or a dimension ID." % character_id
	var home_id: String = str(definition["home_dimension_id"])
	if home_id != ContentRegistry.NURSERY_OWNER_ID and not dimension_catalog.has_dimension(home_id):
		return "Character '%s' has unknown home dimension '%s'." % [character_id, home_id]
	var bad_field: String = ContentRegistry.invalid_text_field(definition, TEXT_FIELDS)
	if bad_field.is_empty():
		bad_field = ContentRegistry.invalid_text_or_list_field(definition, TEXT_OR_LIST_FIELDS)
	if not bad_field.is_empty():
		return "Character '%s' %s must be text." % [character_id, bad_field]
	bad_field = ContentRegistry.invalid_id_list_field(definition, ID_LIST_FIELDS)
	if not bad_field.is_empty():
		return "Character '%s' %s must be an array of unique stable IDs." % [character_id, bad_field]
	bad_field = ContentRegistry.invalid_id_field(definition, OPTIONAL_ID_FIELDS, false)
	if not bad_field.is_empty():
		return "Character '%s' %s must be a stable ID or null." % [character_id, bad_field]
	return ""


func _clear() -> void:
	_definitions_by_id.clear()
	_definition_order.clear()
	error_message = ""


func _reject(message: String) -> bool:
	_clear()
	error_message = message
	return false
