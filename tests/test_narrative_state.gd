extends RefCounted

# Saved-state containers for story, quests, collectibles, the nursery, and the nursery tray.
# Catalog validation for the matching definitions lives in test_narrative_catalog.gd.


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_story_state(failures)
	tests_run += 1
	_test_quest_state(failures)
	tests_run += 1
	_test_collectible_state(failures)
	tests_run += 1
	_test_nursery_state(failures)
	tests_run += 1
	_test_nursery_tray_state(failures)
	tests_run += 1
	_test_states_are_bounded(failures)
	tests_run += 1
	_test_failed_load_keeps_the_previous_state(failures)
	tests_run += 1
	_test_getters_return_copies(failures)
	return {"tests_run": tests_run, "failures": failures}


func _story(overrides: Dictionary = {}) -> Dictionary:
	var data: Dictionary = {
		"active_scene_id": "verdant_arrival_one",
		"active_line_index": 2,
		"completed_scene_ids": ["intro_scene"],
		"completed_chapter_ids": ["intro_chapter"],
		"seen_character_ids": ["moss_keeper"],
		"pending_trigger_ids": ["next_chapter"]
	}
	data.merge(overrides, true)
	return data


func _quests(overrides: Dictionary = {}) -> Dictionary:
	var data: Dictionary = {
		"active_quest_ids": ["first_bloom", "tidy_up"],
		"completed_quest_ids": ["first_seed"],
		"progress_by_quest_id": {"first_bloom": [1, 0]}
	}
	data.merge(overrides, true)
	return data


func _collectibles(overrides: Dictionary = {}) -> Dictionary:
	var data: Dictionary = {
		"owned_collectible_ids": ["glow_pebble", "silver_leaf"],
		"discovery_order_by_id": {"glow_pebble": 1, "silver_leaf": 3},
		"next_discovery_order": 4
	}
	data.merge(overrides, true)
	return data


func _nursery(overrides: Dictionary = {}) -> Dictionary:
	var data: Dictionary = {
		"installed_upgrade_ids": ["potting_bench"],
		"nursery_stage": 2,
		"completed_upgrade_ids": ["potting_bench", "lantern_rack"],
		"decor_slot_states": {"window_sill": "fern_pot"}
	}
	data.merge(overrides, true)
	return data


func _tray(overrides: Dictionary = {}) -> Dictionary:
	var data: Dictionary = {
		"slots": [
			{"item_id": "moonflower_bloom", "origin_dimension_id": "verdant_hollow"},
			{"item_id": "glow_pebble", "origin_dimension_id": "glimmer_reach"}
		]
	}
	data.merge(overrides, true)
	return data


func _check_cases(
	failures: Array[String], label: String, state: Object, valid: Dictionary, cases: Array[Dictionary]
) -> void:
	if not bool(state.call("load_data", valid)) or state.call("to_data") != valid:
		failures.append("%s: a valid state was rejected or changed: %s" % [label, str(state.get("error_message"))])
		return
	# A JSON round trip turns every integer into a float; it must still load and normalize.
	var reparsed: Variant = JSON.parse_string(JSON.stringify(valid))
	if not bool(state.call("load_data", reparsed)) or state.call("to_data") != valid:
		failures.append("%s: the state did not survive a JSON round trip." % label)
	if bool(state.call("load_data", "not an object")) or bool(state.call("load_data", null)):
		failures.append("%s: a non-object was accepted." % label)
	for key: Variant in valid.keys():
		var missing: Dictionary = valid.duplicate(true)
		missing.erase(key)
		if bool(state.call("load_data", missing)):
			failures.append("%s: accepted a state without '%s'." % [label, str(key)])
	var extra: Dictionary = valid.duplicate(true)
	extra["unexpected"] = 1
	if bool(state.call("load_data", extra)):
		failures.append("%s: accepted an unexpected field." % label)
	for case: Dictionary in cases:
		var fresh: Object = (state.get_script() as Script).new()
		if bool(fresh.call("load_data", case["data"])):
			failures.append("%s: accepted %s." % [label, case["name"]])
		elif str(fresh.get("error_message")).is_empty():
			failures.append("%s: rejected %s without an error message." % [label, case["name"]])


func _test_story_state(failures: Array[String]) -> void:
	var cases: Array[Dictionary] = [
		{"name": "a line index with no active scene", "data": _story({"active_scene_id": "", "active_line_index": 1})},
		{"name": "a negative line index", "data": _story({"active_line_index": -1})},
		{"name": "a fractional line index", "data": _story({"active_line_index": 1.5})},
		{"name": "a string line index", "data": _story({"active_line_index": "1"})},
		{"name": "a non-snake-case scene id", "data": _story({"active_scene_id": "Verdant Arrival"})},
		{"name": "a null scene id", "data": _story({"active_scene_id": null})},
		{"name": "duplicate completed scenes", "data": _story({"completed_scene_ids": ["a_scene", "a_scene"]})},
		{"name": "duplicate chapters", "data": _story({"completed_chapter_ids": ["a_chapter", "a_chapter"]})},
		{"name": "duplicate characters", "data": _story({"seen_character_ids": ["moss_keeper", "moss_keeper"]})},
		{"name": "duplicate triggers", "data": _story({"pending_trigger_ids": ["a_trigger", "a_trigger"]})},
		{"name": "a non-string trigger id", "data": _story({"pending_trigger_ids": [3]})},
		{"name": "an id list that is not an array", "data": _story({"seen_character_ids": "moss_keeper"})}
	]
	var state: StoryState = StoryState.new()
	_check_cases(failures, "story state", state, _story(), cases)
	if not state.load_data(_story({"active_scene_id": "", "active_line_index": 0})):
		failures.append("story state: no active scene at line 0 must be accepted: %s" % state.error_message)
	var fresh: StoryState = StoryState.new()
	if fresh.to_data() != _story({
		"active_scene_id": "", "active_line_index": 0, "completed_scene_ids": [],
		"completed_chapter_ids": [], "seen_character_ids": [], "pending_trigger_ids": []
	}):
		failures.append("story state: a fresh state must be empty.")


func _test_quest_state(failures: Array[String]) -> void:
	var cases: Array[Dictionary] = [
		{"name": "a quest both active and completed", "data": _quests({"completed_quest_ids": ["first_bloom"]})},
		{"name": "duplicate active quests", "data": _quests({"active_quest_ids": ["first_bloom", "first_bloom"]})},
		{"name": "duplicate completed quests", "data": _quests({"completed_quest_ids": ["first_seed", "first_seed"]})},
		{"name": "progress for an inactive quest", "data": _quests({"progress_by_quest_id": {"first_seed": [1]}})},
		{"name": "progress for an unknown quest", "data": _quests({"progress_by_quest_id": {"ghost_quest": [1]}})},
		{"name": "negative progress", "data": _quests({"progress_by_quest_id": {"first_bloom": [-1]}})},
		{"name": "fractional progress", "data": _quests({"progress_by_quest_id": {"first_bloom": [0.5]}})},
		{"name": "progress that is not an array", "data": _quests({"progress_by_quest_id": {"first_bloom": 3}})},
		{"name": "progress that is not an object", "data": _quests({"progress_by_quest_id": []})},
		{"name": "a non-snake-case quest id", "data": _quests({"active_quest_ids": ["First Bloom"]})}
	]
	_check_cases(failures, "quest state", QuestState.new(), _quests(), cases)
	var state: QuestState = QuestState.new()
	if not state.load_data(_quests({"progress_by_quest_id": {}})) or not state.is_completed("first_seed"):
		failures.append("quest state: active quests without recorded progress must be accepted.")


func _test_collectible_state(failures: Array[String]) -> void:
	var cases: Array[Dictionary] = [
		{"name": "duplicate owned collectibles", "data": _collectibles({"owned_collectible_ids": ["glow_pebble", "glow_pebble"]})},
		{"name": "an order for a collectible that is not owned", "data": _collectibles({"discovery_order_by_id": {"glow_pebble": 1, "silver_leaf": 3, "ghost_leaf": 2}})},
		{"name": "an owned collectible without an order", "data": _collectibles({"discovery_order_by_id": {"glow_pebble": 1, "ghost_leaf": 3}})},
		{"name": "a zero discovery order", "data": _collectibles({"discovery_order_by_id": {"glow_pebble": 0, "silver_leaf": 3}})},
		{"name": "a negative discovery order", "data": _collectibles({"discovery_order_by_id": {"glow_pebble": -2, "silver_leaf": 3}})},
		{"name": "a repeated discovery order", "data": _collectibles({"discovery_order_by_id": {"glow_pebble": 3, "silver_leaf": 3}})},
		{"name": "a fractional discovery order", "data": _collectibles({"discovery_order_by_id": {"glow_pebble": 1.5, "silver_leaf": 3}})},
		{"name": "a counter equal to the highest order", "data": _collectibles({"next_discovery_order": 3})},
		{"name": "a counter below an order", "data": _collectibles({"next_discovery_order": 2})},
		{"name": "a zero counter", "data": _collectibles({"owned_collectible_ids": [], "discovery_order_by_id": {}, "next_discovery_order": 0})},
		{"name": "a counter that is not an integer", "data": _collectibles({"next_discovery_order": "4"})},
		{"name": "orders that are not an object", "data": _collectibles({"discovery_order_by_id": [1, 3]})}
	]
	_check_cases(failures, "collectible state", CollectibleState.new(), _collectibles(), cases)
	var fresh: CollectibleState = CollectibleState.new()
	if fresh.next_discovery_order != 1 or not fresh.owned_collectible_ids.is_empty():
		failures.append("collectible state: a fresh state must be empty with the counter at 1.")
	if not fresh.load_data(_collectibles({"next_discovery_order": 9})) or fresh.next_discovery_order != 9:
		failures.append("collectible state: the counter may skip ahead of the highest order.")


func _test_nursery_state(failures: Array[String]) -> void:
	var cases: Array[Dictionary] = [
		{"name": "an installed upgrade that is not completed", "data": _nursery({"installed_upgrade_ids": ["potting_bench", "ghost_upgrade"]})},
		{"name": "a stage above the maximum", "data": _nursery({"nursery_stage": 7})},
		{"name": "a negative stage", "data": _nursery({"nursery_stage": -1})},
		{"name": "a fractional stage", "data": _nursery({"nursery_stage": 1.5})},
		{"name": "duplicate installed upgrades", "data": _nursery({"installed_upgrade_ids": ["potting_bench", "potting_bench"]})},
		{"name": "duplicate completed upgrades", "data": _nursery({"completed_upgrade_ids": ["potting_bench", "potting_bench"]})},
		{"name": "a non-snake-case upgrade id", "data": _nursery({"completed_upgrade_ids": ["Potting Bench"]})},
		{"name": "decor states that are not an object", "data": _nursery({"decor_slot_states": ["fern_pot"]})},
		{"name": "a non-string decor state", "data": _nursery({"decor_slot_states": {"window_sill": 4}})},
		{"name": "a non-snake-case decor slot", "data": _nursery({"decor_slot_states": {"Window Sill": "fern_pot"}})}
	]
	var state: NurseryState = NurseryState.new()
	_check_cases(failures, "nursery state", state, _nursery(), cases)
	if not state.load_data(_nursery({"nursery_stage": 6})) or state.nursery_stage != 6:
		failures.append("nursery state: the maximum stage must be accepted.")
	if not state.load_data(_nursery({"installed_upgrade_ids": []})) or state.is_upgrade_installed("potting_bench"):
		failures.append("nursery state: a completed upgrade need not remain installed.")
	if NurseryState.new().to_data()["nursery_stage"] != 0:
		failures.append("nursery state: a fresh nursery starts at stage 0.")


func _test_nursery_tray_state(failures: Array[String]) -> void:
	var full_slots: Array = []
	for index: int in range(NurseryTrayState.TRAY_CAPACITY + 1):
		full_slots.append({"item_id": "moonflower_bloom", "origin_dimension_id": "verdant_hollow"})
	var cases: Array[Dictionary] = [
		{"name": "more items than the capacity", "data": {"slots": full_slots}},
		{"name": "a slot missing its origin", "data": {"slots": [{"item_id": "moonflower_bloom"}]}},
		{"name": "a slot with an extra field", "data": {"slots": [{"item_id": "moonflower_bloom", "origin_dimension_id": "verdant_hollow", "count": 2}]}},
		{"name": "a non-snake-case item id", "data": {"slots": [{"item_id": "Moonflower Bloom", "origin_dimension_id": "verdant_hollow"}]}},
		{"name": "a non-snake-case origin", "data": {"slots": [{"item_id": "moonflower_bloom", "origin_dimension_id": "Verdant"}]}},
		{"name": "an empty item id", "data": {"slots": [{"item_id": "", "origin_dimension_id": "verdant_hollow"}]}},
		{"name": "a slot that is not an object", "data": {"slots": ["moonflower_bloom"]}},
		{"name": "slots that are not an array", "data": {"slots": {}}}
	]
	var state: NurseryTrayState = NurseryTrayState.new()
	_check_cases(failures, "nursery tray", state, _tray(), cases)
	if NurseryTrayState.TRAY_CAPACITY != 4:
		failures.append("nursery tray: the placeholder capacity is 4.")
	var tray: NurseryTrayState = NurseryTrayState.new()
	for index: int in range(NurseryTrayState.TRAY_CAPACITY):
		if not tray.add_item("moonflower_bloom", "verdant_hollow"):
			failures.append("nursery tray: could not fill the tray to capacity.")
			return
	var before: Dictionary = tray.to_data()
	if tray.add_item("moonflower_seed", "verdant_hollow") or tray.to_data() != before or not tray.is_full():
		failures.append("nursery tray: a full tray must reject an item and change nothing.")
	if tray.add_item("Bad Id", "verdant_hollow") or tray.remove_item_at(9) or tray.to_data() != before:
		failures.append("nursery tray: an invalid add or remove must change nothing.")
	if not tray.remove_item_at(0) or tray.slot_count != NurseryTrayState.TRAY_CAPACITY - 1 or tray.is_full():
		failures.append("nursery tray: removing a slot must free capacity.")


func _test_states_are_bounded(failures: Array[String]) -> void:
	var many_ids: Array = []
	for index: int in range(StateValidation.MAX_ID_COUNT + 1):
		many_ids.append("id_%d" % index)
	var long_id: String = "a".repeat(StateValidation.MAX_ID_LENGTH + 1)
	var oversized: Array[Dictionary] = [
		{"state": StoryState.new(), "data": _story({"seen_character_ids": many_ids}), "name": "story id lists"},
		{"state": StoryState.new(), "data": _story({"active_line_index": StoryState.MAX_LINE_INDEX + 1}), "name": "story line index"},
		{"state": StoryState.new(), "data": _story({"active_scene_id": long_id}), "name": "story id length"},
		{"state": QuestState.new(), "data": _quests({"active_quest_ids": many_ids}), "name": "quest id lists"},
		{"state": QuestState.new(), "data": _quests({"progress_by_quest_id": {"first_bloom": range(QuestState.MAX_OBJECTIVES + 1)}}), "name": "quest objectives"},
		{"state": QuestState.new(), "data": _quests({"progress_by_quest_id": {"first_bloom": [StateValidation.MAX_COUNTER + 1]}}), "name": "quest progress counts"},
		{"state": CollectibleState.new(), "data": _collectibles({"next_discovery_order": StateValidation.MAX_COUNTER + 1}), "name": "collectible counter"},
		{"state": NurseryState.new(), "data": _nursery({"completed_upgrade_ids": many_ids}), "name": "nursery id lists"},
		{"state": NurseryState.new(), "data": _nursery({"decor_slot_states": _decor_slots(NurseryState.MAX_DECOR_SLOTS + 1)}), "name": "nursery decor slots"}
	]
	for case: Dictionary in oversized:
		if bool((case["state"] as Object).call("load_data", case["data"])):
			failures.append("bounded state: accepted oversized %s." % case["name"])
	var limit_story: StoryState = StoryState.new()
	if not limit_story.load_data(_story({"active_line_index": StoryState.MAX_LINE_INDEX})):
		failures.append("bounded state: the maximum line index must be accepted.")


func _decor_slots(count: int) -> Dictionary:
	var slots: Dictionary = {}
	for index: int in range(count):
		slots["slot_%d" % index] = "empty_state"
	return slots


func _test_failed_load_keeps_the_previous_state(failures: Array[String]) -> void:
	var states: Array[Dictionary] = [
		{"state": StoryState.new(), "valid": _story(), "invalid": _story({"active_line_index": -1})},
		{"state": QuestState.new(), "valid": _quests(), "invalid": _quests({"completed_quest_ids": ["first_bloom"]})},
		{"state": CollectibleState.new(), "valid": _collectibles(), "invalid": _collectibles({"next_discovery_order": 1})},
		{"state": NurseryState.new(), "valid": _nursery(), "invalid": _nursery({"nursery_stage": 99})},
		{"state": NurseryTrayState.new(), "valid": _tray(), "invalid": {"slots": [1]}}
	]
	for entry: Dictionary in states:
		var state: Object = entry["state"]
		if not bool(state.call("load_data", entry["valid"])) or bool(state.call("load_data", entry["invalid"])):
			failures.append("failed load: the valid or invalid case behaved unexpectedly for %s." % str(state.get_script().resource_path))
			continue
		if state.call("to_data") != entry["valid"]:
			failures.append("failed load: a rejected load changed %s." % str(state.get_script().resource_path))


func _test_getters_return_copies(failures: Array[String]) -> void:
	var story: StoryState = StoryState.new()
	story.load_data(_story())
	story.completed_scene_ids.append("tampered")
	var quests: QuestState = QuestState.new()
	quests.load_data(_quests())
	quests.progress_by_quest_id["first_bloom"].append(99)
	var collections: CollectibleState = CollectibleState.new()
	collections.load_data(_collectibles())
	collections.discovery_order_by_id["glow_pebble"] = 99
	var nursery: NurseryState = NurseryState.new()
	nursery.load_data(_nursery())
	nursery.decor_slot_states["window_sill"] = "tampered"
	var tray: NurseryTrayState = NurseryTrayState.new()
	tray.load_data(_tray())
	tray.slots[0]["item_id"] = "tampered"
	if (
		story.to_data() != _story()
		or quests.to_data() != _quests()
		or collections.to_data() != _collectibles()
		or nursery.to_data() != _nursery()
		or tray.to_data() != _tray()
	):
		failures.append("getters: state must not be changeable through a returned collection.")
