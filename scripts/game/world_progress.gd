extends RefCounted
class_name WorldProgress

# Pure world-progression rules: dimension unlocks, quest activation, objective progress and
# once-only rewards, collectible discovery, and story chapter triggers. Nothing here touches
# live game state, files, or the clock; callers pass plain data and receive plain data.
#
# The state Dictionary uses these keys (each value is the matching state class's to_data()):
#   unlocked_dimension_ids: Array of dimension IDs
#   story, quests, nursery, collections: Dictionary
#   orders_by_hub: Dictionary of hub ID -> OrderState data
#   balances: Dictionary of currency ID -> int
#   milestone_completion: Array of bool
#
# An event is {"type": produce_item | merge_to_item | fulfill_order | complete_scene, "target_id": ID}.

const EVENT_PRODUCE: String = "produce_item"
const EVENT_MERGE: String = "merge_to_item"
const EVENT_FULFILL: String = "fulfill_order"
const EVENT_SCENE: String = "complete_scene"
const MAX_PASSES: int = 16


static func make_state(
	unlocked_dimension_ids: Array,
	story: Dictionary,
	quests: Dictionary,
	nursery: Dictionary,
	collections: Dictionary,
	balances: Dictionary,
	milestone_completion: Array
) -> Dictionary:
	return {
		"unlocked_dimension_ids": unlocked_dimension_ids.duplicate(),
		"story": story.duplicate(true),
		"quests": quests.duplicate(true),
		"nursery": nursery.duplicate(true),
		"collections": collections.duplicate(true),
		"balances": balances.duplicate(),
		"milestone_completion": milestone_completion.duplicate()
	}


# The snapshot Prerequisite.evaluate reads.
static func prerequisite_state(state: Dictionary) -> Dictionary:
	return {
		"completed_quest_ids": _list(state.get("quests", {}), "completed_quest_ids"),
		"completed_scene_ids": _list(state.get("story", {}), "completed_scene_ids"),
		"completed_order_ids": _completed_order_ids(state),
		"installed_upgrade_ids": _list(state.get("nursery", {}), "installed_upgrade_ids"),
		"unlocked_dimension_ids": _list(state, "unlocked_dimension_ids"),
		"balances": (state.get("balances", {}) as Dictionary).duplicate(),
		"milestone_completion": _list(state, "milestone_completion")
	}


static func _completed_order_ids(state: Dictionary) -> Array:
	var completed: Array = []
	var orders_by_hub: Variant = state.get("orders_by_hub", {})
	if typeof(orders_by_hub) == TYPE_DICTIONARY:
		for slice: Variant in (orders_by_hub as Dictionary).values():
			if typeof(slice) != TYPE_DICTIONARY:
				continue
			for order_id: Variant in _list(slice as Dictionary, "completed_order_ids"):
				if not completed.has(order_id):
					completed.append(order_id)
	if not state.has("orders_by_hub"):
		completed = _list(state.get("orders", {}), "completed_order_ids").duplicate()
	return completed


# The action result as objective events; only accepted gameplay results count.
static func events_from_action(action: Dictionary) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	match str(action.get("status", "")):
		"generated":
			events.append({"type": EVENT_PRODUCE, "target_id": str(action.get("item_id", ""))})
		"merged":
			events.append({"type": EVENT_MERGE, "target_id": str(action.get("item_id", ""))})
		"fulfilled":
			events.append({"type": EVENT_FULFILL, "target_id": str(action.get("order_id", ""))})
	return events


static func scene_completed_event(scene_id: String) -> Dictionary:
	return {"type": EVENT_SCENE, "target_id": scene_id}


# Dimensions, in catalog order, that are locked but whose unlock prerequisites now all hold.
static func dimension_prerequisites(content: ContentRegistry, dimension_id: String, state: Dictionary) -> Array:
	var prerequisites: Array = content.dimensions.get_definition(dimension_id)["unlock"]["prerequisites"]
	if not prerequisites.is_empty() or not _list(state, "unlocked_dimension_ids").has("nursery"):
		return prerequisites
	for upgrade: Dictionary in content.nursery.get_all_definitions():
		for effect: Dictionary in upgrade.get("effects", []):
			if effect.get("type") == "unlock_gateway" and effect.get("target_id") == dimension_id:
				return [{"type": "installed_upgrade", "target_id": upgrade["id"]}]
	return prerequisites


static func newly_unlocked_dimensions(content: ContentRegistry, state: Dictionary) -> Array[String]:
	var result: Array[String] = []
	var snapshot: Dictionary = prerequisite_state(state)
	var unlocked: Array = _list(state, "unlocked_dimension_ids")
	for dimension_id: String in content.dimensions.dimension_ids():
		if unlocked.has(dimension_id):
			continue
		var prerequisites: Array = dimension_prerequisites(content, dimension_id, state)
		if Prerequisite.evaluate_all(prerequisites, snapshot):
			result.append(dimension_id)
	return result


# Quests, in catalog order, that are neither active nor completed and whose prerequisites hold.
static func quests_to_activate(content: ContentRegistry, state: Dictionary) -> Array[String]:
	var result: Array[String] = []
	var snapshot: Dictionary = prerequisite_state(state)
	var quests: Dictionary = state.get("quests", {})
	var active: Array = _list(quests, "active_quest_ids")
	var completed: Array = _list(quests, "completed_quest_ids")
	for quest_id: String in content.quests.quest_ids():
		if active.has(quest_id) or completed.has(quest_id):
			continue
		var quest_definition: Dictionary = content.quests.get_definition(quest_id)
		var quest_dimension_id: String = str(quest_definition.get("dimension_id", ""))
		if not quest_dimension_id.is_empty():
			var unlocked_ids: Array = _list(state, "unlocked_dimension_ids")
			if not unlocked_ids.has(quest_dimension_id):
				continue
		if Prerequisite.evaluate_all(quest_definition["prerequisites"], snapshot):
			result.append(quest_id)
	return result


# Counts each event toward every matching objective of every active quest. Counts never
# exceed the objective's target. Returns {"quests": updated quest data, "completed": quest IDs,
# "rewards": [{quest_id, currency_id, amount}]}; a completed quest leaves the active list and is
# rewarded exactly once because it can never be active again.
static func apply_objective_events(content: ContentRegistry, state: Dictionary, events: Array[Dictionary]) -> Dictionary:
	var quests: Dictionary = (state.get("quests", {}) as Dictionary).duplicate(true)
	var active: Array = _list(quests, "active_quest_ids")
	var completed: Array = _list(quests, "completed_quest_ids")
	var progress: Dictionary = quests.get("progress_by_quest_id", {})
	var finished: Array[String] = []
	var rewards: Array[Dictionary] = []
	var remaining: Array = []
	for quest_id: String in active:
		var definition: Dictionary = content.quests.get_definition(quest_id)
		if definition.is_empty():
			remaining.append(quest_id)
			continue
		var objectives: Array = definition["objectives"]
		var counts: Array = _counts_for(progress.get(quest_id, []), objectives.size())
		for event: Dictionary in events:
			for index: int in range(objectives.size()):
				var objective: Dictionary = objectives[index]
				if objective["type"] == event.get("type") and objective["target_id"] == event.get("target_id"):
					counts[index] = mini(int(counts[index]) + 1, int(objective["count"]))
		if _all_met(counts, objectives):
			progress.erase(quest_id)
			completed.append(quest_id)
			finished.append(quest_id)
			var reward: Dictionary = definition["reward_data"]
			rewards.append({
				"quest_id": quest_id, "currency_id": str(reward["currency_id"]), "amount": int(reward["amount"])
			})
		else:
			progress[quest_id] = counts
			remaining.append(quest_id)
	quests["active_quest_ids"] = remaining
	quests["completed_quest_ids"] = completed
	quests["progress_by_quest_id"] = progress
	return {"quests": quests, "completed": finished, "rewards": rewards}


# Collectibles, in catalog order, not yet owned whose condition holds: a discover_item condition
# needs a produce_item or merge_to_item event for that item, anything else is a Prerequisite.
static func collectibles_to_unlock(content: ContentRegistry, state: Dictionary, events: Array[Dictionary]) -> Array[String]:
	var result: Array[String] = []
	var snapshot: Dictionary = prerequisite_state(state)
	var owned: Array = _list(state.get("collections", {}), "owned_collectible_ids")
	for collectible_id: String in content.collectibles.collectible_ids():
		if owned.has(collectible_id):
			continue
		var condition: Dictionary = content.collectibles.get_definition(collectible_id)["unlock_condition"]
		var met: bool = false
		if condition["type"] == CollectibleCatalog.DISCOVER_ITEM:
			for event: Dictionary in events:
				if event.get("type") in [EVENT_PRODUCE, EVENT_MERGE] and event.get("target_id") == condition["target_id"]:
					met = true
		else:
			met = Prerequisite.evaluate(condition, snapshot)
		if met:
			result.append(collectible_id)
	return result


# Chapters, in catalog order, whose prerequisites hold and that have not been triggered,
# started, or completed.
static func chapters_to_trigger(content: ContentRegistry, state: Dictionary) -> Array[String]:
	var result: Array[String] = []
	var snapshot: Dictionary = prerequisite_state(state)
	var story: Dictionary = state.get("story", {})
	var pending: Array = _list(story, "pending_trigger_ids")
	var finished: Array = _list(story, "completed_chapter_ids")
	for chapter_id: String in content.dialogue.chapter_ids():
		if pending.has(chapter_id) or finished.has(chapter_id) or chapter_started(content, story, chapter_id):
			continue
		if Prerequisite.evaluate_all(content.dialogue.get_chapter(chapter_id)["prerequisites"], snapshot):
			result.append(chapter_id)
	return result


static func chapter_started(content: ContentRegistry, story: Dictionary, chapter_id: String) -> bool:
	var scene_ids: Array = content.dialogue.get_chapter(chapter_id).get("scene_ids", [])
	for scene_id: Variant in scene_ids:
		if _list(story, "completed_scene_ids").has(scene_id) or str(story.get("active_scene_id", "")) == str(scene_id):
			return true
	return false


# Applies one action's events and then repeats the unlock rules until nothing changes, so
# a quest completed by this action can unlock a dimension, a collectible, a chapter, or the
# next quest in the same pass. Returns {"state": updated copy, "report": what changed}.
static func evaluate(content: ContentRegistry, input_state: Dictionary, events: Array[Dictionary]) -> Dictionary:
	var state: Dictionary = input_state.duplicate(true)
	var report: Dictionary = {
		"unlocked_dimension_ids": [], "activated_quest_ids": [], "completed_quest_ids": [],
		"rewards": [], "unlocked_collectible_ids": [], "triggered_chapter_ids": []
	}
	var objective_result: Dictionary = apply_objective_events(content, state, events)
	state["quests"] = objective_result["quests"]
	report["completed_quest_ids"] = objective_result["completed"]
	report["rewards"] = objective_result["rewards"]
	var balances: Dictionary = state["balances"]
	for reward: Dictionary in objective_result["rewards"]:
		var currency_id: String = str(reward["currency_id"])
		balances[currency_id] = int(balances.get(currency_id, 0)) + int(reward["amount"])

	var pending_events: Array[Dictionary] = events
	for _pass: int in range(MAX_PASSES):
		var changed: bool = false
		for dimension_id: String in newly_unlocked_dimensions(content, state):
			(state["unlocked_dimension_ids"] as Array).append(dimension_id)
			(report["unlocked_dimension_ids"] as Array).append(dimension_id)
			changed = true
		for quest_id: String in quests_to_activate(content, state):
			var objectives: Array = content.quests.get_definition(quest_id)["objectives"]
			(state["quests"]["active_quest_ids"] as Array).append(quest_id)
			state["quests"]["progress_by_quest_id"][quest_id] = _counts_for([], objectives.size())
			(report["activated_quest_ids"] as Array).append(quest_id)
			changed = true
		for collectible_id: String in collectibles_to_unlock(content, state, pending_events):
			var collections: Dictionary = state["collections"]
			(collections["owned_collectible_ids"] as Array).append(collectible_id)
			collections["discovery_order_by_id"][collectible_id] = int(collections["next_discovery_order"])
			collections["next_discovery_order"] = int(collections["next_discovery_order"]) + 1
			(report["unlocked_collectible_ids"] as Array).append(collectible_id)
			changed = true
		for chapter_id: String in chapters_to_trigger(content, state):
			(state["story"]["pending_trigger_ids"] as Array).append(chapter_id)
			(report["triggered_chapter_ids"] as Array).append(chapter_id)
			changed = true
		pending_events = []
		if not changed:
			break
	return {"state": state, "report": report}


# Player-readable text for each prerequisite in the list that does not yet hold.
static func missing_prerequisites(content: ContentRegistry, records: Array, state: Dictionary) -> Array[String]:
	var result: Array[String] = []
	var snapshot: Dictionary = prerequisite_state(state)
	for record: Dictionary in records:
		if not Prerequisite.evaluate(record, snapshot):
			result.append(describe_prerequisite(content, record))
	return result


static func describe_prerequisite(content: ContentRegistry, record: Dictionary) -> String:
	var target_id: String = str(record.get("target_id", ""))
	match str(record.get("type", "")):
		Prerequisite.TYPE_COMPLETED_QUEST:
			return "Needs quest: %s" % str(content.quests.get_definition(target_id).get("title", target_id))
		Prerequisite.TYPE_COMPLETED_SCENE:
			return "Needs story scene: %s" % target_id.capitalize()
		Prerequisite.TYPE_COMPLETED_ORDER:
			return "Needs completed order: %s" % target_id.replace("_", " ")
		Prerequisite.TYPE_INSTALLED_UPGRADE:
			return "Needs upgrade: %s" % str(content.nursery.get_definition(target_id).get("display_name", target_id))
		Prerequisite.TYPE_UNLOCKED_DIMENSION:
			return "Needs dimension: %s" % str(content.dimensions.get_definition(target_id).get("display_name", target_id))
		Prerequisite.TYPE_BALANCE_AT_LEAST:
			return "Needs %d %s" % [int(record["amount"]), EconomyState.display_name(str(record["currency_id"]))]
	return "Needs milestone %d" % (int(record.get("index", 0)) + 1)


static func _list(container: Dictionary, key: String) -> Array:
	var value: Variant = container.get(key, [])
	return (value as Array) if typeof(value) == TYPE_ARRAY else []


# Existing counts padded with zeros (or trimmed) to the quest's objective count.
static func _counts_for(existing: Variant, size: int) -> Array:
	var counts: Array = []
	for index: int in range(size):
		var value: int = 0
		if typeof(existing) == TYPE_ARRAY and index < (existing as Array).size():
			value = int((existing as Array)[index])
		counts.append(value)
	return counts


static func _all_met(counts: Array, objectives: Array) -> bool:
	for index: int in range(objectives.size()):
		if int(counts[index]) < int((objectives[index] as Dictionary)["count"]):
			return false
	return true
