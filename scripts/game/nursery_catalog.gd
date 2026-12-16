extends RefCounted
class_name NurseryCatalog

const DEFAULT_DATA_PATH: String = "res://data/nursery_upgrades.json"
const REQUIRED_FIELDS: Array[String] = ["id", "display_name", "mark_requirements", "visual_asset_state_id"]
const ALLOWED_FIELDS: Array[String] = [
	"id", "display_name", "category", "mark_requirements", "visual_asset_state_id",
	"narrative_scene_id", "prerequisites", "unlock_effects", "hub_id", "area_id",
	"feature_id", "feature_level", "piece_state_id", "effects", "effect_text"
]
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
	var feature_problem: String = _validate_features()
	if not feature_problem.is_empty():
		return _reject(feature_problem)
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
	for field: Variant in definition:
		if not ALLOWED_FIELDS.has(str(field)):
			return "Nursery upgrade definition %d has unsupported field '%s'." % [index, str(field)]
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
	if not stored.has("effects"):
		stored["effects"] = stored["unlock_effects"].duplicate(true)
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
	var has_feature_field: bool = false
	for field: String in ["hub_id", "area_id", "feature_id", "feature_level", "piece_state_id", "effect_text"]:
		has_feature_field = has_feature_field or definition.has(field)
	if has_feature_field:
		for field: String in ["hub_id", "area_id", "feature_id", "feature_level", "piece_state_id", "effect_text"]:
			if not definition.has(field):
				return "Nursery upgrade '%s' hub fields require '%s'." % [upgrade_id, field]
		if not ContentRegistry.is_valid_id(definition["hub_id"]) or not ContentRegistry.is_valid_id(definition["area_id"]) or not ContentRegistry.is_valid_id(definition["feature_id"]):
			return "Nursery upgrade '%s' hub, area and feature ids must be stable ids." % upgrade_id
		if ContentRegistry.bounded_integer(definition["feature_level"], 1, 3) < 0:
			return "Nursery upgrade '%s' feature_level must be 1-3." % upgrade_id
		if str(definition["piece_state_id"]) not in ["restored", "upgraded"]:
			return "Nursery upgrade '%s' piece_state_id must be restored or upgraded." % upgrade_id
		var effect_text: String = ContentRegistry.text_field(definition, "effect_text")
		if effect_text.is_empty() or effect_text.length() > 120:
			return "Nursery upgrade '%s' effect_text must be 1-120 characters." % upgrade_id
	for effect_field: String in ["effects", "unlock_effects"]:
		if not definition.has(effect_field):
			continue
		if not ContentRegistry.is_object_array(definition[effect_field]) \
				or (definition[effect_field] as Array).size() > 4:
			return "Nursery upgrade '%s' %s must be an array of at most 4 objects." % [upgrade_id, effect_field]
		for effect: Dictionary in definition[effect_field]:
			var problem: String = _validate_effect(upgrade_id, effect)
			if not problem.is_empty(): return problem
	return _validate_marks(upgrade_id, definition["mark_requirements"])

func _validate_effect(upgrade_id: String, effect: Dictionary) -> String:
	var type: String = str(effect.get("type", ""))
	var required: Array[String] = []
	match type:
		"advance_stage":
			required = ["type", "stage"]
			if ContentRegistry.bounded_integer(effect.get("stage", -1), 0, 6) < 0:
				return "Nursery upgrade '%s' advance_stage stage must be 0-6." % upgrade_id
		"unlock_gateway", "reveal_character":
			required = ["type", "target_id"]
			if not ContentRegistry.is_valid_id(effect.get("target_id")):
				return "Nursery upgrade '%s' effect needs a stable target_id." % upgrade_id
		"generator_extra_output":
			required = ["type", "generator_id", "extra"]
			if not ContentRegistry.is_valid_id(effect.get("generator_id")) or ContentRegistry.bounded_integer(effect.get("extra", -1), 1, 2) < 0:
				return "Nursery upgrade '%s' generator_extra_output is invalid." % upgrade_id
		"tray_capacity":
			required = ["type", "slots"]
			if ContentRegistry.bounded_integer(effect.get("slots", -1), 1, 4) < 0:
				return "Nursery upgrade '%s' tray_capacity slots must be 1-4." % upgrade_id
		"unlock_orders":
			required = ["type", "chain_id"]
			if not ContentRegistry.is_valid_id(effect.get("chain_id")):
				return "Nursery upgrade '%s' unlock_orders needs a chain_id." % upgrade_id
		_:
			return "Nursery upgrade '%s' has unsupported effect type '%s'." % [upgrade_id, type]
	if effect.size() != required.size():
		return "Nursery upgrade '%s' effect '%s' has missing or unsupported fields." % [upgrade_id, type]
	return ""

func _validate_features() -> String:
	var features: Dictionary = {}
	for upgrade_id: String in _definition_order:
		var definition: Dictionary = _definitions_by_id[upgrade_id]
		if not definition.has("hub_id"):
			continue
		var key: String = "%s:%s" % [definition["hub_id"], definition["feature_id"]]
		var levels: Dictionary = features.get(key, {})
		var level: int = int(definition["feature_level"])
		if levels.has(level):
			return "Feature '%s' has duplicate level %d." % [key, level]
		levels[level] = definition
		features[key] = levels
	for feature_key: String in features:
		var levels: Dictionary = features[feature_key]
		for level: int in range(1, levels.size() + 1):
			if not levels.has(level):
				return "Feature '%s' levels must be contiguous from 1." % feature_key
			if level == 1:
				continue
			var previous_upgrade: String = str(levels[level - 1]["id"])
			var has_previous: bool = false
			for prerequisite: Dictionary in levels[level]["prerequisites"]:
				if prerequisite.get("type") == Prerequisite.TYPE_INSTALLED_UPGRADE \
						and prerequisite.get("target_id") == previous_upgrade:
					has_previous = true
			if not has_previous:
				return "Feature '%s' level %d must require installed upgrade '%s'." % [
					feature_key, level, previous_upgrade
				]
	return ""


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
