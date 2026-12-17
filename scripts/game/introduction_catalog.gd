extends RefCounted
class_name IntroductionCatalog

const DEFAULT_DATA_PATH: String = "res://data/introductions.json"
const TRIGGERS: Array[String] = ["first_launch_hub", "first_marks_earned", "first_order_ready", "first_generator_tap", "first_crate_use", "first_tray_item", "first_upgrade_installed"]
var error_message: String = ""
var _definitions: Dictionary = {}
var _order: Array[String] = []

func load_from_file(path: String = DEFAULT_DATA_PATH) -> bool:
	var result: Dictionary = ContentRegistry.read_json_file(path, "Introduction catalog")
	if not bool(result["ok"]): return _reject(str(result["error"]))
	return load_definitions(result["data"])

func load_definitions(raw: Variant) -> bool:
	_clear()
	if typeof(raw) != TYPE_ARRAY: return _reject("Introduction definitions must be an array.")
	if (raw as Array).size() > HubState.MAX_INTRODUCTIONS:
		return _reject("At most %d introductions may be defined." % HubState.MAX_INTRODUCTIONS)
	for index: int in range((raw as Array).size()):
		var entry: Variant = (raw as Array)[index]
		if typeof(entry) != TYPE_DICTIONARY: return _reject("Introduction %d must be an object." % index)
		var intro: Dictionary = entry
		var fields: Array[String] = ["id", "trigger", "title", "text"]
		if intro.size() != fields.size():
			return _reject("Introduction %d has missing or unsupported fields." % index)
		for field: String in fields:
			if not intro.has(field): return _reject("Introduction %d is missing '%s'." % [index, field])
		var id: String = str(intro["id"])
		if not ContentRegistry.is_valid_id(id): return _reject("Introduction id must be snake_case.")
		if _definitions.has(id): return _reject("Duplicate introduction ID '%s'." % id)
		if not TRIGGERS.has(str(intro["trigger"])): return _reject("Introduction '%s' has unsupported trigger." % id)
		if typeof(intro["title"]) != TYPE_STRING or str(intro["title"]).length() < 1 or str(intro["title"]).length() > 40:
			return _reject("Introduction '%s' title must be 1-40 characters." % id)
		if typeof(intro["text"]) != TYPE_STRING or str(intro["text"]).length() < 1 or str(intro["text"]).length() > 160:
			return _reject("Introduction '%s' text must be 1-160 characters." % id)
		_definitions[id] = intro.duplicate(true); _order.append(id)
	error_message = ""
	return true

func has_introduction(id: String) -> bool: return _definitions.has(id)
func get_definition(id: String) -> Dictionary: return _definitions[id].duplicate(true) if _definitions.has(id) else {}
func introduction_ids() -> Array[String]: return _order.duplicate()
func get_all_definitions() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for id: String in _order:
		result.append(_definitions[id].duplicate(true))
	return result
func by_trigger(trigger: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for id: String in _order:
		if str(_definitions[id]["trigger"]) == trigger: result.append(_definitions[id].duplicate(true))
	return result
func _clear() -> void: _definitions.clear(); _order.clear(); error_message = ""
func _reject(message: String) -> bool: _clear(); error_message = message; return false
