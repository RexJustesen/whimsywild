extends RefCounted
class_name NurseryCatalog

const DEFAULT_DATA_PATH: String = "res://data/nursery_upgrades.json"
const REQUIRED_FIELDS: Array[String] = ["id", "display_name", "mark_requirements", "visual_asset_state_id"]
const MAX_MARKS: int = 1000000

var error_message: String = ""
var _definitions_by_id: Dictionary = {}
var _definition_order: Array[String] = []


func load_from_file(path: String = DEFAULT_DATA_PATH) -> bool:
	_clear()
	var result: Dictionary = ContentRegistry.read_json_file(path, "Nursery upgrade definition")
	if not bool(result["ok"]):
		return _reject(str(result["error"]))
	return load_definitions(result["data"])


func load_definitions(raw_definitions: Variant) -> bool:
	_clear()
	if typeof(raw_definitions) != TYPE_ARRAY:
		return _reject("Nursery upgrade definitions must be a JSON array.")
	var raw_list: Array = raw_definitions
	for index: int in range(raw_list.size()):
		var problem: String = _add_definition(index, raw_list[index])
		if not problem.is_empty():
			return _reject(problem)
	error_message = ""
	return true


func has_upgrade(upgrade_id: String) -> bool:
	return _definitions_by_id.has(upgrade_id)


func get_definition(upgrade_id: String) -> Dictionary:
	if not _definitions_by_id.has(upgrade_id):
		return {}
	return _definitions_by_id[upgrade_id].duplicate(true)


func get_all_definitions() -> Array[Dictionary]:
	var definitions: Array[Dictionary] = []
	for upgrade_id: String in _definition_order:
		definitions.append(_definitions_by_id[upgrade_id].duplicate(true))
	return definitions


func upgrade_ids() -> Array[String]:
	return _definition_order.duplicate()


func _add_definition(index: int, raw_definition: Variant) -> String:
	if typeof(raw_definition) != TYPE_DICTIONARY:
		return "Nursery upgrade definition %d must be an object." % index
	var definition: Dictionary = raw_definition
	for required_field: String in REQUIRED_FIELDS:
		if not definition.has(required_field):
			return "Nursery upgrade definition %d is missing '%s'." % [index, required_field]
	if not ContentRegistry.is_valid_id(definition["id"]):
		return "Nursery upgrade definition %d must have a lowercase snake_case id." % index
	var upgrade_id: String = str(definition["id"])
	if _definitions_by_id.has(upgrade_id):
		return "Duplicate nursery upgrade ID '%s'." % upgrade_id
	var problem: String = _validate_fields(upgrade_id, definition)
	if not problem.is_empty():
		return problem

	var stored: Dictionary = definition.duplicate(true)
	var marks: Dictionary = {}
	for currency_id: String in EconomyState.KNOWN_CURRENCIES:
		marks[currency_id] = int((definition["mark_requirements"] as Dictionary).get(currency_id, 0))
	stored["mark_requirements"] = marks
	var prerequisites: Array = []
	for record: Dictionary in definition.get("prerequisites", []):
		prerequisites.append(Prerequisite.normalized(record))
	stored["prerequisites"] = prerequisites
	if not stored.has("unlock_effects"):
		stored["unlock_effects"] = []
	_definitions_by_id[upgrade_id] = stored
	_definition_order.append(upgrade_id)
	return ""


func _validate_fields(upgrade_id: String, definition: Dictionary) -> String:
	if ContentRegistry.text_field(definition, "display_name").is_empty():
		return "Nursery upgrade '%s' must have a non-empty display_name." % upgrade_id
	if not ContentRegistry.invalid_text_field(definition, ["category"]).is_empty():
		return "Nursery upgrade '%s' category must be text." % upgrade_id
	if not ContentRegistry.is_valid_id(definition["visual_asset_state_id"]):
		return "Nursery upgrade '%s' visual_asset_state_id must be a stable asset ID." % upgrade_id
	if not ContentRegistry.invalid_id_field(definition, ["narrative_scene_id"], false).is_empty():
		return "Nursery upgrade '%s' narrative_scene_id must be a stable scene ID or null." % upgrade_id
	if definition.has("prerequisites"):
		var prerequisite_problem: String = Prerequisite.validate_list(definition["prerequisites"])
		if not prerequisite_problem.is_empty():
			return "Nursery upgrade '%s': %s" % [upgrade_id, prerequisite_problem]
	if definition.has("unlock_effects") and not ContentRegistry.is_object_array(definition["unlock_effects"]):
		return "Nursery upgrade '%s' unlock_effects must be an array of objects." % upgrade_id
	return _validate_marks(upgrade_id, definition["mark_requirements"])


# NurseryUpgradeDefinition.mark_requirements are spent on install, so amounts are nonnegative
# integers keyed by the known Mark currencies.
func _validate_marks(upgrade_id: String, raw_marks: Variant) -> String:
	if typeof(raw_marks) != TYPE_DICTIONARY:
		return "Nursery upgrade '%s' mark_requirements must be an object." % upgrade_id
	var marks: Dictionary = raw_marks
	for key: Variant in marks:
		if not EconomyState.KNOWN_CURRENCIES.has(str(key)):
			return "Nursery upgrade '%s' requires unknown currency '%s'." % [upgrade_id, str(key)]
		if ContentRegistry.bounded_integer(marks[key], 0, MAX_MARKS) < 0:
			return "Nursery upgrade '%s' amount for '%s' must be a nonnegative integer." % [upgrade_id, str(key)]
	return ""


func _clear() -> void:
	_definitions_by_id.clear()
	_definition_order.clear()
	error_message = ""


func _reject(message: String) -> bool:
	_clear()
	error_message = message
	return false
