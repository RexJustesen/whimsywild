extends RefCounted
class_name ProgressionReachability

# Static progression analysis over a plain model (see model_from_registry), so tests can break
# a cost or prerequisite without needing content the registry would refuse to load.
#
# analyze() returns {"errors", "known_unreachable", "supply", "cost", "reachable_dimension_ids",
# "affordable_dimension_ids"}:
#   errors             Array[String] - authoring defects: unknown references, unlock cycles, and
#                      content no authored path could ever unlock (Marks ignored).
#   known_unreachable  Array[String] - content the authored Marks supply cannot reach yet, and
#                      dimensions with no orders or quests. Reported, never failing.
# Marks supply is the sum of every authored order and quest reward. That is an upper bound
# (it ignores whether the earning content is itself reachable), so a shortfall is a true shortfall.

const KIND_LABELS: Dictionary = {
	"dimension": "Dimension", "quest": "Quest", "chapter": "Story chapter", "upgrade": "Nursery upgrade",
	"goal": "Hub goal"
}


# Model keys, each a Dictionary keyed by ID in authored order unless noted:
#   start_dimension_id: String
#   dimensions: {id: Array of prerequisites}
#   upgrades: {id: {"prerequisites": Array, "marks": {currency_id: int}}}
#   quests: {id: {"prerequisites": Array, "dimension_id": String, "currency_id": String, "amount": int}}
#   chapters: {id: Array of prerequisites}
#   scenes: {scene_id: chapter_id}
#   orders: Array of {"id", "dimension_id", "currency_id", "amount"}
static func model_from_registry(registry: ContentRegistry) -> Dictionary:
	var model: Dictionary = {
		"start_dimension_id": registry.dimensions.starting_dimension_id(),
		"dimensions": {}, "upgrades": {}, "quests": {}, "chapters": {}, "scenes": {}, "orders": [],
		"goals": {}
	}
	for goal: Dictionary in registry.goals.get_all_definitions():
		model["goals"][goal["id"]] = {"prerequisites": [goal["completed_when"]] + goal["reveal_when"]}
	for dimension: Dictionary in registry.dimensions.get_all_definitions():
		model["dimensions"][dimension["id"]] = dimension["unlock"]["prerequisites"]
	for upgrade: Dictionary in registry.nursery.get_all_definitions():
		model["upgrades"][upgrade["id"]] = {
			"prerequisites": upgrade["prerequisites"], "marks": upgrade["mark_requirements"]
		}
	for quest: Dictionary in registry.quests.get_all_definitions():
		var reward: Dictionary = quest["reward_data"]
		model["quests"][quest["id"]] = {
			"prerequisites": quest["prerequisites"], "dimension_id": quest["dimension_id"],
			"currency_id": reward["currency_id"], "amount": reward["amount"]
		}
	for chapter: Dictionary in registry.dialogue.get_all_chapters():
		model["chapters"][chapter["id"]] = chapter["prerequisites"]
	for scene: Dictionary in registry.dialogue.get_all_scenes():
		model["scenes"][scene["id"]] = scene["chapter_id"]
	for order_id: String in registry.orders.order_ids():
		var order: Dictionary = registry.orders.get_definition(order_id)
		(model["orders"] as Array).append({
			"id": order_id, "dimension_id": order["dimension_id"],
			"currency_id": order["reward_currency_id"], "amount": order["reward_amount"]
		})
	return model


static func analyze(model: Dictionary) -> Dictionary:
	var errors: Array[String] = _reference_errors(model)
	var cycle: Array[String] = Prerequisite.find_cycle(_graph(model))
	if not cycle.is_empty():
		errors.append("Unlock requirements contain a cycle: %s." % " -> ".join(cycle))
	var supply: Dictionary = _supply(model)
	var cost: Dictionary = _cost(model)

	var structural: Dictionary = _reach(model, supply, false)
	for kind: String in ["dimension", "upgrade", "quest", "goal"]:
		for id: String in _owners(model, kind):
			if not _is_reached(structural, kind, id):
				errors.append("%s '%s' can never be reached: no authored path meets %s." % [
					KIND_LABELS[kind], id, _unmet_text(model, structural, supply, kind, id, false)
				])

	var economic: Dictionary = _reach(model, supply, true)
	var known_unreachable: Array[String] = _economy_notes(model, structural, economic, supply, cost)
	return {
		"errors": errors,
		"known_unreachable": known_unreachable,
		"supply": supply,
		"cost": cost,
		"reachable_dimension_ids": _reached_ids(structural, "dimensions"),
		"affordable_dimension_ids": _reached_ids(economic, "dimensions")
	}


static func _economy_notes(
	model: Dictionary, structural: Dictionary, economic: Dictionary, supply: Dictionary, cost: Dictionary
) -> Array[String]:
	var notes: Array[String] = []
	for currency_id: String in EconomyState.KNOWN_CURRENCIES:
		var short: int = int(cost[currency_id]) - int(supply[currency_id])
		if short > 0:
			notes.append("Marks supply for %s is %d but nursery upgrades cost %d in total (short by %d)." % [
				currency_id, int(supply[currency_id]), int(cost[currency_id]), short
			])
	for kind: String in ["dimension", "chapter", "quest", "upgrade"]:
		for id: String in _owners(model, kind):
			for record: Variant in _prerequisites_of(model, kind, id):
				var shortfall: String = _threshold_shortfall(record, supply)
				if not shortfall.is_empty():
					notes.append("%s '%s' %s" % [KIND_LABELS[kind], id, shortfall])
	for kind: String in ["upgrade", "quest", "dimension"]:
		for id: String in _owners(model, kind):
			if _is_reached(structural, kind, id) and not _is_reached(economic, kind, id):
				notes.append("%s '%s' cannot be reached with the authored Marks supply (%s)." % [
					KIND_LABELS[kind], id, _economic_reason(model, economic, supply, kind, id)
				])
	var has_content: Dictionary = {}
	for order: Dictionary in model["orders"]:
		has_content[str(order["dimension_id"])] = true
	for quest_id: String in _owners(model, "quest"):
		has_content[str(model["quests"][quest_id]["dimension_id"])] = true
	for dimension_id: String in _owners(model, "dimension"):
		if not has_content.has(dimension_id):
			notes.append("Dimension '%s' has no authored orders or quests, so it earns no Marks." % dimension_id)
	return notes


static func _threshold_shortfall(record: Variant, supply: Dictionary) -> String:
	if not Prerequisite.validate(record).is_empty() or str((record as Dictionary)["type"]) != Prerequisite.TYPE_BALANCE_AT_LEAST:
		return ""
	var currency_id: String = str((record as Dictionary)["currency_id"])
	var amount: int = int((record as Dictionary)["amount"])
	if amount <= int(supply[currency_id]):
		return ""
	return "needs a balance of %d %s but only %d are authored." % [amount, currency_id, int(supply[currency_id])]


static func _supply(model: Dictionary) -> Dictionary:
	var supply: Dictionary = _zero_marks()
	for order: Dictionary in model["orders"]:
		_add_mark(supply, str(order["currency_id"]), int(order["amount"]))
	for quest_id: String in _owners(model, "quest"):
		var quest: Dictionary = model["quests"][quest_id]
		_add_mark(supply, str(quest["currency_id"]), int(quest["amount"]))
	return supply


static func _cost(model: Dictionary) -> Dictionary:
	var cost: Dictionary = _zero_marks()
	for upgrade_id: String in _owners(model, "upgrade"):
		var marks: Dictionary = model["upgrades"][upgrade_id]["marks"]
		for currency_id: Variant in marks:
			_add_mark(cost, str(currency_id), int(marks[currency_id]))
	return cost


static func _zero_marks() -> Dictionary:
	var marks: Dictionary = {}
	for currency_id: String in EconomyState.KNOWN_CURRENCIES:
		marks[currency_id] = 0
	return marks


static func _add_mark(marks: Dictionary, currency_id: String, amount: int) -> void:
	if marks.has(currency_id):
		marks[currency_id] = int(marks[currency_id]) + amount


# Fixed-point walk of the unlock graph from the starting dimension. With spend_marks, an upgrade
# is installed (in authored order) only while the authored supply still covers its cost.
static func _reach(model: Dictionary, supply: Dictionary, spend_marks: bool) -> Dictionary:
	var reach: Dictionary = {"dimensions": {}, "quests": {}, "chapters": {}, "upgrades": {}, "goals": {}, "spent": _zero_marks()}
	var start_id: String = str(model["start_dimension_id"])
	if (model["dimensions"] as Dictionary).has(start_id):
		reach["dimensions"][start_id] = true
	var changed: bool = true
	while changed:
		changed = false
		for kind: String in ["chapter", "quest", "dimension", "upgrade", "goal"]:
			for id: String in _owners(model, kind):
				if _is_reached(reach, kind, id) or not _all_satisfied(model, reach, supply, kind, id, spend_marks):
					continue
				if kind == "upgrade" and spend_marks and not _spend(model, reach, supply, id):
					continue
				reach[_model_key(kind)][id] = true
				changed = true
	return reach


static func _spend(model: Dictionary, reach: Dictionary, supply: Dictionary, upgrade_id: String) -> bool:
	var marks: Dictionary = model["upgrades"][upgrade_id]["marks"]
	var spent: Dictionary = reach["spent"]
	for currency_id: String in EconomyState.KNOWN_CURRENCIES:
		if int(spent[currency_id]) + int(marks.get(currency_id, 0)) > int(supply[currency_id]):
			return false
	for currency_id: String in EconomyState.KNOWN_CURRENCIES:
		spent[currency_id] = int(spent[currency_id]) + int(marks.get(currency_id, 0))
	return true


static func _all_satisfied(
	model: Dictionary, reach: Dictionary, supply: Dictionary, kind: String, id: String, check_amounts: bool
) -> bool:
	if kind == "dimension" and id == str(model["start_dimension_id"]):
		return true
	for record: Variant in _prerequisites_of(model, kind, id):
		if not _satisfied(model, reach, supply, record, check_amounts):
			return false
	return true


static func _satisfied(model: Dictionary, reach: Dictionary, supply: Dictionary, record: Variant, check_amounts: bool) -> bool:
	if not Prerequisite.validate(record).is_empty():
		return false
	var prerequisite: Dictionary = record
	var target_id: String = str(prerequisite.get("target_id", ""))
	match str(prerequisite["type"]):
		Prerequisite.TYPE_COMPLETED_QUEST:
			return (reach["quests"] as Dictionary).has(target_id)
		Prerequisite.TYPE_COMPLETED_SCENE:
			var chapter_id: Variant = (model["scenes"] as Dictionary).get(target_id)
			return chapter_id != null and (reach["chapters"] as Dictionary).has(str(chapter_id))
		Prerequisite.TYPE_INSTALLED_UPGRADE:
			return (reach["upgrades"] as Dictionary).has(target_id)
		Prerequisite.TYPE_UNLOCKED_DIMENSION:
			return (reach["dimensions"] as Dictionary).has(target_id)
		Prerequisite.TYPE_COMPLETED_ORDER:
			for order: Dictionary in model["orders"]:
				if str(order["id"]) == target_id:
					return true
		Prerequisite.TYPE_BALANCE_AT_LEAST:
			return not check_amounts or int(supply.get(str(prerequisite["currency_id"]), 0)) >= int(prerequisite["amount"])
	return true


static func _unmet_text(
	model: Dictionary, reach: Dictionary, supply: Dictionary, kind: String, id: String, check_amounts: bool
) -> String:
	var parts: Array[String] = []
	for record: Variant in _prerequisites_of(model, kind, id):
		if not _satisfied(model, reach, supply, record, check_amounts):
			parts.append(_describe(record))
	return ", ".join(parts) if not parts.is_empty() else "its prerequisites"


static func _economic_reason(model: Dictionary, economic: Dictionary, supply: Dictionary, kind: String, id: String) -> String:
	if not _all_satisfied(model, economic, supply, kind, id, true):
		return "blocked by %s" % _unmet_text(model, economic, supply, kind, id, true)
	var marks: Dictionary = model["upgrades"][id]["marks"]
	var parts: Array[String] = []
	for currency_id: String in EconomyState.KNOWN_CURRENCIES:
		var left: int = int(supply[currency_id]) - int(economic["spent"][currency_id])
		if int(marks.get(currency_id, 0)) > left:
			parts.append("needs %d %s, %d left" % [int(marks[currency_id]), currency_id, left])
	return ", ".join(parts)


static func _describe(record: Variant) -> String:
	if typeof(record) != TYPE_DICTIONARY or not Prerequisite.validate(record).is_empty():
		return "an invalid prerequisite"
	var prerequisite: Dictionary = record
	if prerequisite.has("target_id"):
		return "%s '%s'" % [str(prerequisite["type"]), str(prerequisite["target_id"])]
	return str(prerequisite["type"])


static func _reference_errors(model: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	if not (model["dimensions"] as Dictionary).has(str(model["start_dimension_id"])):
		errors.append("Starting dimension '%s' is not defined." % str(model["start_dimension_id"]))
	for kind: String in ["dimension", "quest", "chapter", "upgrade", "goal"]:
		for id: String in _owners(model, kind):
			for record: Variant in _prerequisites_of(model, kind, id):
				var problem: String = Prerequisite.validate(record)
				if not problem.is_empty():
					errors.append("%s '%s' has an invalid prerequisite: %s" % [KIND_LABELS[kind], id, problem])
					continue
				var target: Dictionary = Prerequisite.target_of(record)
				if not target.is_empty() and not _target_exists(model, str(target["type"]), str(target["id"])):
					errors.append("%s '%s' prerequisite references unknown %s '%s'." % [
						KIND_LABELS[kind], id, _target_kind(str(target["type"])), str(target["id"])
					])
	return errors


static func _target_kind(prerequisite_type: String) -> String:
	match prerequisite_type:
		Prerequisite.TYPE_COMPLETED_QUEST:
			return "quest"
		Prerequisite.TYPE_COMPLETED_SCENE:
			return "scene"
		Prerequisite.TYPE_INSTALLED_UPGRADE:
			return "upgrade"
		Prerequisite.TYPE_COMPLETED_ORDER:
			return "order"
	return "dimension"


static func _target_exists(model: Dictionary, prerequisite_type: String, target_id: String) -> bool:
	match prerequisite_type:
		Prerequisite.TYPE_COMPLETED_QUEST:
			return (model["quests"] as Dictionary).has(target_id)
		Prerequisite.TYPE_COMPLETED_SCENE:
			return (model["scenes"] as Dictionary).has(target_id)
		Prerequisite.TYPE_INSTALLED_UPGRADE:
			return (model["upgrades"] as Dictionary).has(target_id)
		Prerequisite.TYPE_COMPLETED_ORDER:
			for order: Dictionary in model["orders"]:
				if str(order["id"]) == target_id:
					return true
			return false
	return (model["dimensions"] as Dictionary).has(target_id)


# Node IDs match ContentRegistry's unlock graph: a scene depends on its chapter.
static func _graph(model: Dictionary) -> Dictionary:
	var graph: Dictionary = {}
	for kind: String in ["dimension", "quest", "chapter", "upgrade", "goal"]:
		for id: String in _owners(model, kind):
			var edges: Array = []
			for record: Variant in _prerequisites_of(model, kind, id):
				if typeof(record) != TYPE_DICTIONARY or not Prerequisite.validate(record).is_empty():
					continue
				var target: Dictionary = Prerequisite.target_of(record)
				if target.is_empty():
					continue
				var target_id: String = str(target["id"])
				match str(target["type"]):
					Prerequisite.TYPE_COMPLETED_SCENE:
						edges.append("chapter:%s" % str((model["scenes"] as Dictionary).get(target_id, target_id)))
					Prerequisite.TYPE_COMPLETED_QUEST:
						edges.append("quest:%s" % target_id)
					Prerequisite.TYPE_INSTALLED_UPGRADE:
						edges.append("upgrade:%s" % target_id)
					Prerequisite.TYPE_COMPLETED_ORDER:
						edges.append("order:%s" % target_id)
					_:
						edges.append("dimension:%s" % target_id)
			graph["%s:%s" % [kind, id]] = edges
	return graph


static func _owners(model: Dictionary, kind: String) -> Array[String]:
	var ids: Array[String] = []
	var key: String = _model_key(kind)
	if not model.has(key) or typeof(model[key]) != TYPE_DICTIONARY:
		return ids
	for id: Variant in (model[key] as Dictionary).keys():
		ids.append(str(id))
	return ids


static func _prerequisites_of(model: Dictionary, kind: String, id: String) -> Array:
	var entry: Variant = (model[_model_key(kind)] as Dictionary)[id]
	var records: Variant = entry["prerequisites"] if typeof(entry) == TYPE_DICTIONARY else entry
	return records if typeof(records) == TYPE_ARRAY else []


static func _model_key(kind: String) -> String:
	return "%ss" % kind


static func _is_reached(reach: Dictionary, kind: String, id: String) -> bool:
	return (reach[_model_key(kind)] as Dictionary).has(id)


static func _reached_ids(reach: Dictionary, key: String) -> Array[String]:
	var ids: Array[String] = []
	for id: Variant in (reach[key] as Dictionary).keys():
		ids.append(str(id))
	return ids
