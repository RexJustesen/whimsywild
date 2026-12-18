extends RefCounted

# WorldProgress is pure: plain state in, plain results out, against the real authored content.

const EMPTY_STORY: Dictionary = {
	"active_scene_id": "", "active_line_index": 0, "completed_scene_ids": [], "completed_chapter_ids": [],
	"seen_character_ids": [], "pending_trigger_ids": []
}
const EMPTY_QUESTS: Dictionary = {"active_quest_ids": [], "completed_quest_ids": [], "progress_by_quest_id": {}}
const EMPTY_NURSERY: Dictionary = {
	"installed_upgrade_ids": [], "nursery_stage": 0, "completed_upgrade_ids": [], "decor_slot_states": {}
}
const EMPTY_COLLECTIONS: Dictionary = {
	"owned_collectible_ids": [], "discovery_order_by_id": {}, "next_discovery_order": 1
}


func run() -> Dictionary:
	var failures: Array[String] = []
	var content: ContentRegistry = ContentRegistry.new()
	if not content.load_from_file():
		return {"tests_run": 1, "failures": ["world progress: could not load content: %s" % content.error_message]}
	var tests_run: int = 0
	tests_run += 1
	_test_prerequisite_state(content, failures)
	tests_run += 1
	_test_dimension_unlock_detection(content, failures)
	tests_run += 1
	_test_quest_activation(content, failures)
	tests_run += 1
	_test_objective_counting_and_completion(content, failures)
	tests_run += 1
	_test_completion_and_rewards_apply_once(content, failures)
	tests_run += 1
	_test_cascade_and_determinism(content, failures)
	tests_run += 1
	_test_collectible_conditions(content, failures)
	tests_run += 1
	_test_chapter_triggers(content, failures)
	tests_run += 1
	_test_scene_objectives(content, failures)
	tests_run += 1
	_test_prerequisite_descriptions(content, failures)
	return {"tests_run": tests_run, "failures": failures}


func _state(overrides: Dictionary = {}) -> Dictionary:
	var state: Dictionary = WorldProgress.make_state(
		["verdant_hollow"], EMPTY_STORY, EMPTY_QUESTS, EMPTY_NURSERY, EMPTY_COLLECTIONS,
		{"bronze_marks": 0, "silver_marks": 0, "gold_marks": 0}, [false, false, false]
	)
	for key: String in overrides:
		state[key] = overrides[key]
	return state


func _quests(active: Array, completed: Array, progress: Dictionary = {}) -> Dictionary:
	return {"active_quest_ids": active, "completed_quest_ids": completed, "progress_by_quest_id": progress}


func _test_prerequisite_state(content: ContentRegistry, failures: Array[String]) -> void:
	var state: Dictionary = _state({
		"quests": _quests([], ["verdant_first_bloom"]),
		"orders_by_hub": {
			"verdant_hollow": {"completed_order_ids": ["moonflower_first_request"]},
			"nursery": {"completed_order_ids": ["nursery_first_request"]}
		},
		"nursery": {"installed_upgrade_ids": ["clear_the_courtyard"], "nursery_stage": 1, "completed_upgrade_ids": ["clear_the_courtyard"], "decor_slot_states": {}},
		"story": {"active_scene_id": "", "active_line_index": 0, "completed_scene_ids": ["nursery_order_06"], "completed_chapter_ids": [], "seen_character_ids": [], "pending_trigger_ids": []},
		"balances": {"bronze_marks": 2, "silver_marks": 0, "gold_marks": 0},
		"milestone_completion": [true, false, false]
	})
	var snapshot: Dictionary = WorldProgress.prerequisite_state(state)
	if (
		snapshot["completed_quest_ids"] != ["verdant_first_bloom"]
		or snapshot["completed_scene_ids"] != ["nursery_order_06"]
		or snapshot["completed_order_ids"] != ["moonflower_first_request", "nursery_first_request"]
		or snapshot["installed_upgrade_ids"] != ["clear_the_courtyard"]
		or snapshot["unlocked_dimension_ids"] != ["verdant_hollow"]
		or snapshot["balances"]["bronze_marks"] != 2
		or snapshot["milestone_completion"] != [true, false, false]
		or snapshot.size() != 7
	):
		failures.append("prerequisite state: the snapshot must expose exactly the six Prerequisite keys: %s" % str(snapshot))
	var records: Array = [
		{"type": "completed_quest", "target_id": "verdant_first_bloom"},
		{"type": "completed_scene", "target_id": "nursery_order_06"},
		{"type": "completed_order", "target_id": "nursery_first_request"},
		{"type": "installed_upgrade", "target_id": "clear_the_courtyard"},
		{"type": "unlocked_dimension", "target_id": "verdant_hollow"},
		{"type": "balance_at_least", "currency_id": "bronze_marks", "amount": 2},
		{"type": "milestone_complete", "index": 0}
	]
	if not Prerequisite.evaluate_all(records, snapshot):
		failures.append("prerequisite state: every prerequisite type must hold against the snapshot.")
	if Prerequisite.evaluate({"type": "completed_order", "target_id": "missing_order"}, snapshot):
		failures.append("prerequisite state: an unknown order must not satisfy completed_order.")
	var unfinished: Dictionary = WorldProgress.prerequisite_state(_state({
		"orders_by_hub": {"nursery": {"completed_order_ids": []}}
	}))
	if Prerequisite.evaluate({"type": "completed_order", "target_id": "nursery_first_request"}, unfinished):
		failures.append("prerequisite state: an incomplete order must not satisfy completed_order.")
	var untouched: Dictionary = _state()
	WorldProgress.evaluate(content, untouched, [])
	if untouched != _state():
		failures.append("prerequisite state: evaluate must not modify the state it is given.")


func _test_dimension_unlock_detection(content: ContentRegistry, failures: Array[String]) -> void:
	if not WorldProgress.newly_unlocked_dimensions(content, _state()).is_empty():
		failures.append("dimension unlock: nothing unlocks from a fresh state.")
	var upgrade_only: Dictionary = _state({"nursery": {
		"installed_upgrade_ids": ["wake_the_wayroot_heart"], "nursery_stage": 3,
		"completed_upgrade_ids": ["wake_the_wayroot_heart"], "decor_slot_states": {}
	}})
	var scene_only: Dictionary = _state({"story": {
		"active_scene_id": "", "active_line_index": 0, "completed_scene_ids": ["verdant_finale"],
		"completed_chapter_ids": [], "seen_character_ids": [], "pending_trigger_ids": []
	}})
	var both: Dictionary = upgrade_only.duplicate(true)
	both["story"] = scene_only["story"]
	if (
		not WorldProgress.newly_unlocked_dimensions(content, upgrade_only).is_empty()
		or not WorldProgress.newly_unlocked_dimensions(content, scene_only).is_empty()
		or WorldProgress.newly_unlocked_dimensions(content, both) != ["cloudmere_isles"]
	):
		failures.append("dimension unlock: Cloudmere needs both the upgrade and the finale scene.")
	both["unlocked_dimension_ids"] = ["verdant_hollow", "cloudmere_isles"]
	if not WorldProgress.newly_unlocked_dimensions(content, both).is_empty():
		failures.append("dimension unlock: an unlocked dimension must not be reported again.")
	var marks: Dictionary = _state({"balances": {"bronze_marks": 0, "silver_marks": 3, "gold_marks": 0}})
	if not WorldProgress.newly_unlocked_dimensions(content, marks).is_empty():
		failures.append("dimension unlock: Marks alone must not unlock Cloudmere.")


func _test_quest_activation(content: ContentRegistry, failures: Array[String]) -> void:
	if WorldProgress.quests_to_activate(content, _state()) != ["verdant_first_bloom"]:
		failures.append("quest activation: only the quest without prerequisites activates at the start.")
	var after_first: Dictionary = _state({"quests": _quests([], ["verdant_first_bloom"])})
	if WorldProgress.quests_to_activate(content, after_first) != ["verdant_seed_supply", "verdant_sprout_sorting", "verdant_dawn_patrol"]:
		failures.append("quest activation: finishing the first quest must open its three followers in catalog order: %s" % str(WorldProgress.quests_to_activate(content, after_first)))
	var partly: Dictionary = _state({"quests": _quests(["verdant_seed_supply"], ["verdant_first_bloom", "verdant_sprout_sorting"], {"verdant_seed_supply": [0]})})
	if WorldProgress.quests_to_activate(content, partly) != ["verdant_dawn_patrol"]:
		failures.append("quest activation: active and completed quests must not activate again.")


func _test_objective_counting_and_completion(content: ContentRegistry, failures: Array[String]) -> void:
	var seeds: Dictionary = _state({"quests": _quests(["verdant_seed_supply"], ["verdant_first_bloom"], {"verdant_seed_supply": [8]})})
	var produce_seed: Dictionary = {"type": "produce_item", "target_id": "moonflower_seed"}
	var one: Dictionary = WorldProgress.apply_objective_events(content, seeds, [produce_seed])
	if one["quests"]["progress_by_quest_id"] != {"verdant_seed_supply": [9]} or not one["completed"].is_empty():
		failures.append("objectives: one produced seed must move 8 to 9 without completing: %s" % str(one))
	var wrong: Array[Dictionary] = [
		{"type": "produce_item", "target_id": "moonflower_sprout"},
		{"type": "merge_to_item", "target_id": "moonflower_seed"},
		{"type": "fulfill_order", "target_id": "moonflower_seed"}
	]
	if WorldProgress.apply_objective_events(content, seeds, wrong)["quests"] != seeds["quests"]:
		failures.append("objectives: events with a different type or target must not count.")
	var overshoot: Dictionary = WorldProgress.apply_objective_events(content, _with_progress(seeds, {"verdant_seed_supply": [9]}), [produce_seed, produce_seed, produce_seed])
	if (
		overshoot["completed"] != ["verdant_seed_supply"]
		or overshoot["rewards"] != [{"quest_id": "verdant_seed_supply", "currency_id": "bronze_marks", "amount": 3}]
		or overshoot["quests"]["active_quest_ids"] != []
		or overshoot["quests"]["completed_quest_ids"] != ["verdant_first_bloom", "verdant_seed_supply"]
		or overshoot["quests"]["progress_by_quest_id"] != {}
	):
		failures.append("objectives: reaching the target must complete the quest once, even with surplus events: %s" % str(overshoot))
	var blooms: Dictionary = _state({"quests": _quests(["verdant_dawn_patrol"], ["verdant_first_bloom"])})
	var merged: Array[Dictionary] = [
		{"type": "merge_to_item", "target_id": "moonflower_bloom"},
		{"type": "merge_to_item", "target_id": "moonflower_bloom"}
	]
	var partial: Dictionary = WorldProgress.apply_objective_events(content, blooms, merged)
	if partial["quests"]["progress_by_quest_id"] != {"verdant_dawn_patrol": [2]} or not partial["completed"].is_empty():
		failures.append("objectives: missing progress must start at zero and count each merge: %s" % str(partial))


func _with_progress(state: Dictionary, progress: Dictionary) -> Dictionary:
	var copy: Dictionary = state.duplicate(true)
	copy["quests"]["progress_by_quest_id"] = progress
	return copy


func _test_completion_and_rewards_apply_once(content: ContentRegistry, failures: Array[String]) -> void:
	var state: Dictionary = _state({"quests": _quests(["verdant_first_bloom"], [], {"verdant_first_bloom": [0]})})
	var fulfilled: Array[Dictionary] = [{"type": "fulfill_order", "target_id": "moonflower_first_request"}]
	var first: Dictionary = WorldProgress.evaluate(content, state, fulfilled)
	var again: Dictionary = WorldProgress.evaluate(content, first["state"], fulfilled)
	if (
		first["report"]["completed_quest_ids"] != ["verdant_first_bloom"]
		or first["report"]["rewards"] != [{"quest_id": "verdant_first_bloom", "currency_id": "bronze_marks", "amount": 4}]
		or first["state"]["balances"]["bronze_marks"] != 4
		or not again["report"]["completed_quest_ids"].is_empty()
		or not again["report"]["rewards"].is_empty()
		or again["state"]["balances"]["bronze_marks"] != 4
		or again["state"]["quests"]["completed_quest_ids"] != ["verdant_first_bloom"]
	):
		failures.append("once only: a completed quest must reward once and never complete again: %s" % str(again))
	if (
		not again["report"]["unlocked_collectible_ids"].is_empty()
		or not again["report"]["activated_quest_ids"].is_empty()
		or not again["report"]["triggered_chapter_ids"].is_empty()
		or again["state"]["collections"] != first["state"]["collections"]
	):
		failures.append("once only: collectibles, activations, and chapter triggers must not repeat.")


func _test_cascade_and_determinism(content: ContentRegistry, failures: Array[String]) -> void:
	var state: Dictionary = _state({"quests": _quests(["verdant_first_bloom"], [], {"verdant_first_bloom": [0]})})
	var events: Array[Dictionary] = [{"type": "fulfill_order", "target_id": "moonflower_first_request"}]
	var result: Dictionary = WorldProgress.evaluate(content, state, events)
	var report: Dictionary = result["report"]
	var updated: Dictionary = result["state"]
	if (
		report["activated_quest_ids"] != ["verdant_seed_supply", "verdant_sprout_sorting", "verdant_dawn_patrol"]
		or report["unlocked_collectible_ids"] != ["longlog_gavel"]
		or 		report["triggered_chapter_ids"] != ["verdant_ch1_last_open_door"]
		or updated["quests"]["active_quest_ids"] != ["verdant_seed_supply", "verdant_sprout_sorting", "verdant_dawn_patrol"]
		or updated["quests"]["progress_by_quest_id"] != {"verdant_seed_supply": [0], "verdant_sprout_sorting": [0], "verdant_dawn_patrol": [0]}
		or updated["collections"] != {"owned_collectible_ids": ["longlog_gavel"], "discovery_order_by_id": {"longlog_gavel": 1}, "next_discovery_order": 2}
		or 		updated["story"]["pending_trigger_ids"] != ["verdant_ch1_last_open_door"]
	):
		failures.append("cascade: one completed quest must open followers, the collectible, and the chapter in the same evaluation: %s" % str(result))
	if WorldProgress.evaluate(content, state, events) != result:
		failures.append("cascade: evaluation must be deterministic.")
	var balance_gate: Dictionary = WorldProgress.evaluate(content, _state(), [])
	if balance_gate["report"]["activated_quest_ids"] != ["verdant_first_bloom"]:
		failures.append("cascade: a fresh state must activate the opening quest.")


func _test_collectible_conditions(content: ContentRegistry, failures: Array[String]) -> void:
	var custom: ContentRegistry = ContentRegistry.new()
	custom.load_from_file()
	var raw: Array = [
		{"id": "seed_find", "dimension_id": "verdant_hollow", "display_name": "Seed Find", "rarity": "common", "unlock_condition": {"type": "discover_item", "target_id": "moonflower_bloom"}},
		{"id": "scene_find", "dimension_id": "verdant_hollow", "display_name": "Scene Find", "rarity": "common", "unlock_condition": {"type": "completed_scene", "target_id": "nursery_order_06"}},
		{"id": "marks_find", "dimension_id": "verdant_hollow", "display_name": "Marks Find", "rarity": "common", "unlock_condition": {"type": "balance_at_least", "currency_id": "silver_marks", "amount": 2}}
	]
	if not custom.collectibles.load_definitions(raw, custom.dimensions):
		failures.append("collectibles: custom definitions did not load: %s" % custom.collectibles.error_message)
		return
	if not WorldProgress.collectibles_to_unlock(custom, _state(), []).is_empty():
		failures.append("collectibles: nothing unlocks without its condition.")
	var bloom: Array[Dictionary] = [{"type": "merge_to_item", "target_id": "moonflower_bloom"}]
	var unrelated: Array[Dictionary] = [{"type": "merge_to_item", "target_id": "moonflower_sprout"}]
	if (
		WorldProgress.collectibles_to_unlock(custom, _state(), bloom) != ["seed_find"]
		or not WorldProgress.collectibles_to_unlock(custom, _state(), unrelated).is_empty()
	):
		failures.append("collectibles: discover_item must unlock only on an event for that item.")
	var rich: Dictionary = _state({
		"balances": {"bronze_marks": 0, "silver_marks": 2, "gold_marks": 0},
		"story": {"active_scene_id": "", "active_line_index": 0, "completed_scene_ids": ["nursery_order_06"], "completed_chapter_ids": [], "seen_character_ids": [], "pending_trigger_ids": []}
	})
	if WorldProgress.collectibles_to_unlock(custom, rich, []) != ["scene_find", "marks_find"]:
		failures.append("collectibles: prerequisite conditions must be read from the state in catalog order.")
	var evaluated: Dictionary = WorldProgress.evaluate(custom, rich, bloom)
	var collections: Dictionary = evaluated["state"]["collections"]
	if (
		collections["owned_collectible_ids"] != ["seed_find", "scene_find", "marks_find"]
		or collections["discovery_order_by_id"] != {"seed_find": 1, "scene_find": 2, "marks_find": 3}
		or collections["next_discovery_order"] != 4
		or not WorldProgress.collectibles_to_unlock(custom, evaluated["state"], bloom).is_empty()
	):
		failures.append("collectibles: discovery order must use the state's own counter and never repeat: %s" % str(collections))


func _test_chapter_triggers(content: ContentRegistry, failures: Array[String]) -> void:
	if WorldProgress.chapters_to_trigger(content, _state()) != ["verdant_ch1_last_open_door"]:
		failures.append("chapters: only the chapter without prerequisites triggers at the start.")
	var story: Dictionary = {
		"active_scene_id": "", "active_line_index": 0, "completed_scene_ids": [], "completed_chapter_ids": [],
		"seen_character_ids": [], "pending_trigger_ids": ["verdant_ch1_last_open_door"]
	}
	if not WorldProgress.chapters_to_trigger(content, _state({"story": story})).is_empty():
		failures.append("chapters: a pending chapter must not trigger twice.")
	story["pending_trigger_ids"] = []
	story["active_scene_id"] = "nursery_opening_01"
	if not WorldProgress.chapters_to_trigger(content, _state({"story": story})).is_empty():
		failures.append("chapters: a chapter with an active scene is already started.")
	story["active_scene_id"] = ""
	story["completed_scene_ids"] = ["nursery_order_06"]
	if not WorldProgress.chapters_to_trigger(content, _state({"story": story})).is_empty():
		failures.append("chapters: a chapter with a completed scene is already started.")
	story["completed_scene_ids"] = []
	story["completed_chapter_ids"] = ["verdant_ch1_last_open_door"]
	var done: Dictionary = _state({
		"story": story,
		"quests": _quests([], ["verdant_first_bloom"]),
		"nursery": {"installed_upgrade_ids": ["clear_the_courtyard", "mend_the_greenhouse"], "nursery_stage": 2, "completed_upgrade_ids": ["clear_the_courtyard", "mend_the_greenhouse"], "decor_slot_states": {}}
	})
	if WorldProgress.chapters_to_trigger(content, done) != ["verdant_ch2_council"]:
		failures.append("chapters: a completed chapter must not trigger and a satisfied one must.")
	var travel: Dictionary = _state({"unlocked_dimension_ids": ["verdant_hollow", "cloudmere_isles"], "story": story})
	if WorldProgress.chapters_to_trigger(content, travel) != ["cloudmere_ch1_windward"]:
		failures.append("chapters: unlocking a dimension must trigger its first chapter: %s" % str(WorldProgress.chapters_to_trigger(content, travel)))


func _test_scene_objectives(content: ContentRegistry, failures: Array[String]) -> void:
	var custom: ContentRegistry = ContentRegistry.new()
	custom.load_from_file()
	var raw: Array = [{
		"id": "watch_finale", "dimension_id": "verdant_hollow", "character_id": "hortense_mossop", "title": "Watch", "description": "",
		"objectives": [{"type": "complete_scene", "target_id": "verdant_finale", "count": 1}],
		"prerequisites": [], "reward_data": {"currency_id": "silver_marks", "amount": 2}
	}]
	if not custom.quests.load_definitions(raw, custom.dimensions, custom.characters):
		failures.append("scene objectives: custom quest did not load: %s" % custom.quests.error_message)
		return
	var state: Dictionary = _state({"quests": _quests(["watch_finale"], [], {"watch_finale": [0]})})
	var other: Dictionary = WorldProgress.evaluate(custom, state, [WorldProgress.scene_completed_event("nursery_order_06")])
	var finale: Dictionary = WorldProgress.evaluate(custom, state, [WorldProgress.scene_completed_event("verdant_finale")])
	if (
		not other["report"]["completed_quest_ids"].is_empty()
		or finale["report"]["completed_quest_ids"] != ["watch_finale"]
		or finale["state"]["balances"]["silver_marks"] != 2
	):
		failures.append("scene objectives: only completing the named scene may complete a complete_scene quest.")
	var events: Array[Dictionary] = WorldProgress.events_from_action({"status": "merged", "item_id": "moonflower_bloom"})
	events.append_array(WorldProgress.events_from_action({"status": "generated", "item_id": "moonflower_seed"}))
	events.append_array(WorldProgress.events_from_action({"status": "fulfilled", "order_id": "moonflower_first_request"}))
	if (
		events != [
			{"type": "merge_to_item", "target_id": "moonflower_bloom"},
			{"type": "produce_item", "target_id": "moonflower_seed"},
			{"type": "fulfill_order", "target_id": "moonflower_first_request"}
		]
		or not WorldProgress.events_from_action({"status": "moved", "item_id": "moonflower_bloom"}).is_empty()
		or not WorldProgress.events_from_action({"status": "rejected", "item_id": "moonflower_seed"}).is_empty()
	):
		failures.append("scene objectives: only generated, merged, and fulfilled results produce events.")


func _test_prerequisite_descriptions(content: ContentRegistry, failures: Array[String]) -> void:
	var cloudmere: Array = content.dimensions.get_definition("cloudmere_isles")["unlock"]["prerequisites"]
	var missing: Array[String] = WorldProgress.missing_prerequisites(content, cloudmere, _state())
	if missing != ["Needs upgrade: Wake the Wayroot Heart", "Needs story scene: Verdant Finale"]:
		failures.append("descriptions: missing Cloudmere requirements must read plainly: %s" % str(missing))
	var texts: Array[String] = [
		WorldProgress.describe_prerequisite(content, {"type": "completed_quest", "target_id": "verdant_first_bloom"}),
		WorldProgress.describe_prerequisite(content, {"type": "unlocked_dimension", "target_id": "cloudmere_isles"}),
		WorldProgress.describe_prerequisite(content, {"type": "balance_at_least", "currency_id": "silver_marks", "amount": 3}),
		WorldProgress.describe_prerequisite(content, {"type": "milestone_complete", "index": 1})
	]
	if texts != ["Needs quest: The First Bloom", "Needs dimension: Cloudmere Isles", "Needs 3 Silver Marks", "Needs milestone 2"]:
		failures.append("descriptions: prerequisite text is wrong: %s" % str(texts))
