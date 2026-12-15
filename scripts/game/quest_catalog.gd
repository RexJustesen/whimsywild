extends RefCounted
class_name QuestCatalog

const DEFAULT_DATA_PATH: String = "res://data/quests.json"
const OBJECTIVE_TYPES: Array[String] = ["fulfill_order", "produce_item", "merge_to_item", "complete_scene"]
const OBJECTIVE_FIELDS: Array[String] = ["type", "target_id", "count"]
const REWARD_FIELDS: Array[String] = ["currency_id", "amount"]
const REQUIRED_FIELDS: Array[String] = ["id", "dimension_id", "character_id", "title", "objectives", "reward_data"]
const MAX_COUNT: int = 100000
const MAX_REWARD: int = 1000000

var error_message: String = ""
var _definitions_by_id: Dictionary = {}
var _definition_order: Array[String] = []


func load_from_file(
	dimension_catalog: DimensionCatalog, character_catalog: CharacterCatalog, path: String = DEFAULT_DATA_PATH
) -> bool:
	_clear()
	var result: Dictionary = ContentRegistry.read_json_file(path, "Quest definition")
	if not bool(result["ok"]):
		return _reject(str(result["error"]))
	return load_definitions(result["data"], dimension_catalog, character_catalog)


func load_definitions(
	raw_definitions: Variant, dimension_catalog: DimensionCatalog, character_catalog: CharacterCatalog
) -> bool:
	_clear()
	if dimension_catalog == null or character_catalog == null:
		return _reject("Validated dimension and character catalogs are required for quest definitions.")
	if typeof(raw_definitions) != TYPE_ARRAY:
		return _reject("Quest definitions must be a JSON array.")
	var raw_list: Array = raw_definitions
	for index: int in range(raw_list.size()):
		var problem: String = _add_definition(index, raw_list[index], dimension_catalog, character_catalog)
		if not problem.is_empty():
			return _reject(problem)
	error_message = ""
	return true


func has_quest(quest_id: String) -> bool:
	return _definitions_by_id.has(quest_id)


func get_definition(quest_id: String) -> Dictionary:
	if not _definitions_by_id.has(quest_id):
		return {}
	return _definitions_by_id[quest_id].duplicate(true)


func get_all_definitions() -> Array[Dictionary]:
	var definitions: Array[Dictionary] = []
	for quest_id: String in _definition_order:
		definitions.append(_definitions_by_id[quest_id].duplicate(true))
	return definitions


func quest_ids() -> Array[String]:
	return _definition_order.duplicate()


func _add_definition(
	index: int, raw_definition: Variant, dimension_catalog: DimensionCatalog, character_catalog: CharacterCatalog
) -> String:
	if typeof(raw_definition) != TYPE_DICTIONARY:
		return "Quest definition %d must be an object." % index
	var definition: Dictionary = raw_definition
	for required_field: String in REQUIRED_FIELDS:
		if not definition.has(required_field):
			return "Quest definition %d is missing '%s'." % [index, required_field]
	if not ContentRegistry.is_valid_id(definition["id"]):
		return "Quest definition %d must have a lowercase snake_case id." % index
	var quest_id: String = str(definition["id"])
	if _definitions_by_id.has(quest_id):
		return "Duplicate quest ID '%s'." % quest_id
	var problem: String = _validate_fields(quest_id, definition, dimension_catalog, character_catalog)
	if not problem.is_empty():
		return problem

	var stored: Dictionary = definition.duplicate(true)
	var objectives: Array = []
	for objective: Dictionary in definition["objectives"]:
		var normalized_objective: Dictionary = objective.duplicate()
		normalized_objective["count"] = int(objective["count"])
		objectives.append(normalized_objective)
	stored["objectives"] = objectives
	var reward: Dictionary = definition["reward_data"]
	stored["reward_data"] = {"currency_id": str(reward["currency_id"]), "amount": int(reward["amount"])}
	var prerequisites: Array = []
	for record: Dictionary in definition.get("prerequisites", []):
		prerequisites.append(Prerequisite.normalized(record))
	stored["prerequisites"] = prerequisites
	for list_field: String in ["related_order_ids", "related_story_scene_ids"]:
		if not stored.has(list_field):
			stored[list_field] = []
	_definitions_by_id[quest_id] = stored
	_definition_order.append(quest_id)
	return ""


func _validate_fields(
	quest_id: String, definition: Dictionary, dimension_catalog: DimensionCatalog, character_catalog: CharacterCatalog
) -> String:
	if not ContentRegistry.is_valid_id(definition["dimension_id"]) or not dimension_catalog.has_dimension(str(definition["dimension_id"])):
		return "Quest '%s' references unknown dimension '%s'." % [quest_id, str(definition["dimension_id"])]
	if not ContentRegistry.is_valid_id(definition["character_id"]) or not character_catalog.has_character(str(definition["character_id"])):
		return "Quest '%s' references unknown character '%s'." % [quest_id, str(definition["character_id"])]
	if ContentRegistry.text_field(definition, "title").is_empty():
		return "Quest '%s' must have a non-empty title." % quest_id
	if not ContentRegistry.invalid_text_field(definition, ["description"]).is_empty():
		return "Quest '%s' description must be text." % quest_id
	if not ContentRegistry.invalid_id_list_field(definition, ["related_order_ids", "related_story_scene_ids"]).is_empty():
		return "Quest '%s' related IDs must be arrays of unique stable IDs." % quest_id
	if definition.has("prerequisites"):
		var prerequisite_problem: String = Prerequisite.validate_list(definition["prerequisites"])
		if not prerequisite_problem.is_empty():
			return "Quest '%s': %s" % [quest_id, prerequisite_problem]
	var problem: String = _validate_objectives(quest_id, definition["objectives"])
	if problem.is_empty():
		problem = _validate_reward(quest_id, definition["reward_data"])
	return problem


func _validate_objectives(quest_id: String, raw_objectives: Variant) -> String:
	if typeof(raw_objectives) != TYPE_ARRAY or (raw_objectives as Array).is_empty():
		return "Quest '%s' objectives must be a non-empty array." % quest_id
	var objectives: Array = raw_objectives
	for index: int in range(objectives.size()):
		if typeof(objectives[index]) != TYPE_DICTIONARY:
			return "Quest '%s' objective %d must be an object." % [quest_id, index]
		var objective: Dictionary = objectives[index]
		if objective.size() != OBJECTIVE_FIELDS.size():
			return "Quest '%s' objective %d must contain exactly type, target_id, and count." % [quest_id, index]
		for field: String in OBJECTIVE_FIELDS:
			if not objective.has(field):
				return "Quest '%s' objective %d is missing '%s'." % [quest_id, index, field]
		if typeof(objective["type"]) != TYPE_STRING or not OBJECTIVE_TYPES.has(str(objective["type"])):
			return "Quest '%s' objective %d has unsupported type '%s'." % [quest_id, index, str(objective["type"])]
		if not ContentRegistry.is_valid_id(objective["target_id"]):
			return "Quest '%s' objective %d target_id must be a stable ID." % [quest_id, index]
		if ContentRegistry.bounded_integer(objective["count"], 1, MAX_COUNT) < 0:
			return "Quest '%s' objective %d count must be a positive integer." % [quest_id, index]
	return ""


# QuestDefinition.reward_data is Marks only, so any other field (such as a board item) is rejected.
func _validate_reward(quest_id: String, raw_reward: Variant) -> String:
	if typeof(raw_reward) != TYPE_DICTIONARY:
		return "Quest '%s' reward_data must be an object." % quest_id
	var reward: Dictionary = raw_reward
	if reward.size() != REWARD_FIELDS.size() or not reward.has("currency_id") or not reward.has("amount"):
		return "Quest '%s' reward_data must contain exactly currency_id and amount." % quest_id
	if typeof(reward["currency_id"]) != TYPE_STRING or not EconomyState.KNOWN_CURRENCIES.has(str(reward["currency_id"])):
		return "Quest '%s' rewards unknown currency '%s'." % [quest_id, str(reward["currency_id"])]
	if ContentRegistry.bounded_integer(reward["amount"], 1, MAX_REWARD) < 0:
		return "Quest '%s' reward amount must be a positive integer." % quest_id
	return ""


func _clear() -> void:
	_definitions_by_id.clear()
	_definition_order.clear()
	error_message = ""


func _reject(message: String) -> bool:
	_clear()
	error_message = message
	return false
