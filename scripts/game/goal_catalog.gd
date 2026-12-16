extends RefCounted
class_name GoalCatalog

const DEFAULT_DATA_PATH: String = "res://data/goals.json"
var error_message: String = ""
var _definitions: Dictionary = {}
var _order_by_hub: Dictionary = {}

func load_from_file(path: String = DEFAULT_DATA_PATH) -> bool:
	var result: Dictionary = ContentRegistry.read_json_file(path, "Goal catalog")
	if not bool(result["ok"]): return _reject(str(result["error"]))
	return load_definitions(result["data"])

func load_definitions(raw: Variant) -> bool:
	_clear()
	if typeof(raw) != TYPE_ARRAY: return _reject("Goal definitions must be an array.")
	for index: int in range((raw as Array).size()):
		var entry: Variant = (raw as Array)[index]
		if typeof(entry) != TYPE_DICTIONARY: return _reject("Goal %d must be an object." % index)
		var goal: Dictionary = entry
		var required_fields: Array[String] = [
			"id", "hub_id", "order", "title", "description", "completed_when", "reward_text"
		]
		if not _has_allowed_fields(
			goal, required_fields,
			["id", "hub_id", "order", "title", "description", "reveal_when", "completed_when",
				"highlight_area_id", "offer_scene_id", "reward_text"]
		):
			return _reject("Goal %d has missing or unsupported fields." % index)
		for field: String in required_fields:
			if not goal.has(field): return _reject("Goal %d is missing '%s'." % [index, field])
		var id: String = str(goal["id"]); var hub: String = str(goal["hub_id"])
		if not ContentRegistry.is_valid_id(id) or not ContentRegistry.is_valid_id(hub): return _reject("Goal id and hub_id must be snake_case.")
		if _definitions.has(id): return _reject("Duplicate goal ID '%s'." % id)
		var order: int = ContentRegistry.bounded_integer(goal["order"], 1, 200)
		if order < 0: return _reject("Goal '%s' order must be an integer from 1 to 200." % id)
		for existing: Dictionary in _order_by_hub.get(hub, []):
			if int(existing["order"]) == order:
				return _reject("Goal order %d is duplicated in hub '%s'." % [order, hub])
		if not _valid_text(goal["title"], 1, 60):
			return _reject("Goal '%s' title must be 1-60 characters." % id)
		if not _valid_text(goal["description"], 1, 140):
			return _reject("Goal '%s' description must be 1-140 characters." % id)
		if not _valid_text(goal["reward_text"], 1, 100):
			return _reject("Goal '%s' reward_text must be 1-100 characters." % id)
		var reveal: Variant = goal.get("reveal_when", [])
		if typeof(reveal) != TYPE_ARRAY: return _reject("Goal '%s' reveal_when must be an array." % id)
		if not Prerequisite.validate_list(reveal).is_empty(): return _reject("Goal '%s': %s" % [id, Prerequisite.validate_list(reveal)])
		if not Prerequisite.validate(goal["completed_when"]).is_empty(): return _reject("Goal '%s': invalid completed_when." % id)
		var highlight_area: Variant = goal.get("highlight_area_id")
		if highlight_area != null and not ContentRegistry.is_valid_id(highlight_area):
			return _reject("Goal '%s' highlight_area_id must be a stable ID or null." % id)
		var scene_id: Variant = goal.get("offer_scene_id")
		if scene_id != null and not ContentRegistry.is_valid_id(scene_id):
			return _reject("Goal '%s' offer_scene_id must be a stable ID or null." % id)
		var stored: Dictionary = goal.duplicate(true)
		stored["order"] = order
		stored["reveal_when"] = reveal
		stored["highlight_area_id"] = highlight_area
		stored["offer_scene_id"] = scene_id
		_definitions[id] = stored
		var list: Array = _order_by_hub.get(hub, [])
		list.append(stored)
		list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["order"]) < int(b["order"]))
		_order_by_hub[hub] = list
	error_message = ""
	return true

func get_definition(id: String) -> Dictionary: return _definitions[id].duplicate(true) if _definitions.has(id) else {}
func get_all_definitions() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for id: Variant in _definitions:
		result.append((_definitions[id] as Dictionary).duplicate(true))
	return result
func goals_for_hub(hub: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for goal: Dictionary in _order_by_hub.get(hub, []): result.append(goal.duplicate(true))
	return result
func goal_ids() -> Array[String]: return _definitions.keys()

func current_goal(hub: String, snapshot: Dictionary) -> Dictionary:
	var prerequisite_state: Dictionary = _prerequisite_state(snapshot)
	for goal: Dictionary in goals_for_hub(hub):
		if not Prerequisite.evaluate_all(goal["reveal_when"], prerequisite_state): continue
		if not Prerequisite.evaluate(goal["completed_when"], prerequisite_state): return goal
	return {}

func progress_text(goal: Dictionary, state: Dictionary) -> String:
	var prerequisite_state: Dictionary = _prerequisite_state(state)
	var condition: Dictionary = goal.get("completed_when", {})
	if Prerequisite.evaluate(condition, prerequisite_state):
		return "Complete"
	match str(condition.get("type", "")):
		Prerequisite.TYPE_BALANCE_AT_LEAST:
			var currency: String = str(condition.get("currency_id", ""))
			var balances: Dictionary = prerequisite_state.get("balances", {})
			var current: int = int(balances.get(currency, 0))
			var target: int = int(condition.get("amount", 0))
			return "%d / %d %s" % [mini(current, target), target, EconomyState.display_name(currency)]
		Prerequisite.TYPE_COMPLETED_ORDER:
			return "Complete the requested order"
	return "In progress"

func _prerequisite_state(state: Dictionary) -> Dictionary:
	if state.has("story") or state.has("orders_by_hub") or state.has("quests"):
		return WorldProgress.prerequisite_state(state)
	return state

func _has_allowed_fields(value: Dictionary, required: Array[String], allowed: Array[String]) -> bool:
	for key: Variant in value:
		if not allowed.has(str(key)):
			return false
	for field: String in required:
		if not value.has(field):
			return false
	return true

func _valid_text(value: Variant, minimum: int, maximum: int) -> bool:
	return typeof(value) == TYPE_STRING and str(value).strip_edges().length() >= minimum \
		and str(value).length() <= maximum

func _clear() -> void: _definitions.clear(); _order_by_hub.clear(); error_message = ""
func _reject(message: String) -> bool: _clear(); error_message = message; return false
