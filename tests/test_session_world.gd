extends RefCounted

# GameSession works on the active hub's slice of a WorldState and saves format 4.

const SESSION_PATH: String = "res://scripts/game/session.gd"
const STORE_PATH: String = "res://scripts/persistence/save_store.gd"
const CATALOG_PATH: String = "res://scripts/game/item_catalog.gd"
const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")
const SECOND_DIMENSION: String = "glimmer_reach"


# Writes stored format 2 snapshots exactly as the previous release did.
class PreviousWriter extends SaveSnapshot:
	func previous_snapshot(generation: int, board: Dictionary, progress: Dictionary) -> Dictionary:
		var payload: Dictionary = {
			"format_version": 2,
			"generation": generation,
			"board": board,
			"progress": progress,
			"generator": FIXTURES.active_generator(),
			"orders": FIXTURES.initial_orders(),
			"economy": FIXTURES.initial_economy()
		}
		var snapshot: Dictionary = payload.duplicate(true)
		snapshot["integrity"] = {"algorithm": "sha256", "digest": _digest(payload)}
		return snapshot


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_fresh_game_has_one_dimension(failures)
	tests_run += 1
	_test_action_saves_one_snapshot_with_world_state(failures)
	tests_run += 1
	_test_actions_change_only_the_active_dimension(failures)
	tests_run += 1
	_test_full_state_round_trips_through_save_and_reopen(failures)
	tests_run += 1
	_test_format_two_save_loads_and_plays(failures)
	FIXTURES.cleanup_created_storages()
	return {"tests_run": tests_run, "failures": failures}


func _test_fresh_game_has_one_dimension(failures: Array[String]) -> void:
	var context: Dictionary = _ready_context("world_fresh", failures)
	if context.is_empty():
		return
	var session: Variant = context["session"]
	var world: Dictionary = session.call("world_data")
	var slice: Dictionary = world["dimensions"]["verdant_hollow"]
	if (
		world["dimensions"].size() != 1
		or world["active_dimension_id"] != "verdant_hollow"
		or world["unlocked_dimension_ids"] != ["verdant_hollow"]
		or world["visited_dimension_ids"] != ["verdant_hollow"]
		or world["nursery_tray"] != {"slots": []}
		or slice["board"] != session.call("board_data")
		or slice["generator"] != session.call("generator_data")
		or slice["orders"] != session.call("order_data")
		or slice["generator"].get("active") != true
		or slice["board"]["cells"].size() != 1
	):
		failures.append("fresh world: a new game must have exactly the verdant_hollow dimension: %s" % str(world))
	if (
		session.call("story_data")["active_scene_id"] != ""
		or not session.call("quest_data")["active_quest_ids"].is_empty()
		or session.call("nursery_data")["nursery_stage"] != 0
		or not session.call("collection_data")["owned_collectible_ids"].is_empty()
	):
		failures.append("fresh world: story, quests, nursery, and collections must start empty.")
	var stored: Dictionary = context["store"].call("inspect")
	var snapshot: Dictionary = stored["candidate"]["snapshot"] if stored.get("status") == "ready" else {}
	if snapshot.get("format_version") != 4 or snapshot.get("world") != world:
		failures.append("fresh world: the confirmed initial save must be format 4 and hold the same world.")
	session.call("finish_writer")


func _test_action_saves_one_snapshot_with_world_state(failures: Array[String]) -> void:
	var context: Dictionary = _ready_context("world_action", failures)
	if context.is_empty():
		return
	var session: Variant = context["session"]
	var result: Dictionary = session.call("generate_seed")
	if result.get("status") != "saving" or session.get("pending_count") != 1:
		failures.append("world action: one action must queue exactly one snapshot: %s" % str(result))
		return
	var queued: Dictionary = (session.get("_pending") as Array)[0]["snapshot"]
	var expected_keys: Array = [
		"format_version", "generation", "progress", "economy", "world", "narratives",
		"nursery", "collections", "hubs", "integrity"
	]
	var keys: Array = queued.keys()
	keys.sort()
	expected_keys.sort()
	if (
		keys != expected_keys
		or queued["world"] != session.call("world_data")
		or queued["world"]["dimensions"]["verdant_hollow"]["board"] != session.call("board_data")
		or queued["world"]["dimensions"]["verdant_hollow"]["board"]["cells"].size() != 2
	):
		failures.append("world action: the queued snapshot must be format 4 and contain the updated world.")
	var written: Dictionary = _process_and_wait(session)
	if not bool(written.get("ok", false)) or session.get("pending_count") != 0:
		failures.append("world action: the queued snapshot was not written.")
	session.call("finish_writer")


func _test_actions_change_only_the_active_dimension(failures: Array[String]) -> void:
	var context: Dictionary = _ready_context("world_active_slice", failures)
	if context.is_empty():
		return
	var session: Variant = context["session"]
	var two: Dictionary = _two_dimension_world(session, SECOND_DIMENSION)
	if not _install_world(session, two):
		failures.append("active slice: could not install a two-dimension world.")
		return
	var hollow_before: Dictionary = session.call("world_data")["dimensions"]["verdant_hollow"]
	if session.call("board_data") != two["dimensions"][SECOND_DIMENSION]["board"]:
		failures.append("active slice: board_data must return the active dimension's board.")
		return
	var moved: Dictionary = session.call("drop", Vector2i(2, 2), Vector2i(3, 3))
	if moved.get("status") != "saving":
		failures.append("active slice: a move on the active dimension was rejected: %s" % str(moved))
		return
	var world: Dictionary = session.call("world_data")
	var reach_board: Dictionary = world["dimensions"][SECOND_DIMENSION]["board"]
	if (
		world["dimensions"]["verdant_hollow"] != hollow_before
		or reach_board["cells"] != [{"x": 3, "y": 3, "item_id": "moonflower_seed"}]
		or session.call("board_data") != reach_board
		or session.get("pending_count") != 1
	):
		failures.append("active slice: an action must change only the active dimension and queue one snapshot.")
	var rejected: Dictionary = session.call("drop", Vector2i(2, 2), Vector2i(0, 0))
	if rejected.get("status") == "saving" or session.get("pending_count") != 1:
		failures.append("active slice: moving from an empty cell of the active dimension must be rejected.")
	_process_and_wait(session)
	session.call("finish_writer")


func _test_full_state_round_trips_through_save_and_reopen(failures: Array[String]) -> void:
	var context: Dictionary = _ready_context("world_reopen", failures)
	if context.is_empty():
		return
	var session: Variant = context["session"]
	var two: Dictionary = _two_dimension_world(session, "verdant_hollow")
	two["current_story_chapter_id"] = "verdant_arrival"
	two["nursery_tray"] = {"slots": [{"item_id": "moonflower_bloom", "origin_dimension_id": SECOND_DIMENSION}]}
	if not _install_world(session, two):
		failures.append("world reopen: could not install a two-dimension world.")
		return
	var story: Dictionary = {
		"active_scene_id": "verdant_arrival_two", "active_line_index": 2,
		"completed_scene_ids": ["verdant_arrival_one"], "completed_chapter_ids": [],
		"seen_character_ids": ["moss_keeper"], "pending_trigger_ids": ["glimmer_chapter"]
	}
	var quests: Dictionary = {
		"active_quest_ids": ["first_bloom"], "completed_quest_ids": ["first_seed"],
		"progress_by_quest_id": {"first_bloom": [1, 0]}
	}
	var nursery: Dictionary = {
		"installed_upgrade_ids": ["potting_bench"], "nursery_stage": 1,
		"completed_upgrade_ids": ["potting_bench"], "decor_slot_states": {"window_sill": "fern_pot"}
	}
	var collections: Dictionary = {
		"owned_collectible_ids": ["glow_pebble"], "discovery_order_by_id": {"glow_pebble": 1},
		"next_discovery_order": 2
	}
	if (
		not (session.get("_story") as StoryState).load_data(story)
		or not (session.get("_quests") as QuestState).load_data(quests)
		or not (session.get("_nursery") as NurseryState).load_data(nursery)
		or not (session.get("_collections") as CollectibleState).load_data(collections)
	):
		failures.append("world reopen: could not install narrative state.")
		return
	if session.call("generate_seed").get("status") != "saving":
		failures.append("world reopen: the gameplay action was rejected.")
		return
	if not bool(_process_and_wait(session).get("ok", false)):
		failures.append("world reopen: the snapshot was not written.")
		return
	var expected: Dictionary = _everything(session)
	session.call("finish_writer")
	var reopened: Variant = _reopen(context)
	if reopened == null or _everything(reopened) != expected:
		failures.append("world reopen: reopening must restore the complete format 4 state.")
		return
	if (
		reopened.call("world_data")["dimensions"].size() != 2
		or reopened.call("story_data") != story
		or reopened.call("quest_data") != quests
		or reopened.call("nursery_data") != nursery
		or reopened.call("collection_data") != collections
		or reopened.call("board_data")["cells"].size() != 2
	):
		failures.append("world reopen: the restored session differs from the saved world, story, quests, nursery, or collections.")
	if reopened.call("generate_seed").get("status") != "saving":
		failures.append("world reopen: play must continue after reopening a multi-dimension save.")
	_process_and_wait(reopened)
	reopened.call("finish_writer")


func _test_format_two_save_loads_and_plays(failures: Array[String]) -> void:
	var context: Dictionary = _context("world_format_two", failures)
	if context.is_empty():
		return
	var writer: PreviousWriter = PreviousWriter.new()
	var board: Dictionary = {"width": 5, "height": 6, "cells": [
		{"x": 0, "y": 0, "item_id": "moonflower_generator"},
		{"x": 1, "y": 0, "item_id": "moonflower_sprout"}
	]}
	var progress: Dictionary = {"milestone_completion": [true, false, false], "badge_awarded": false}
	var stored: Dictionary = writer.previous_snapshot(8, board, progress)
	var slot_write: Dictionary = context["storage"].call(
		"write_bytes", "slot_a.json", writer.to_json(stored).to_utf8_buffer(), "write"
	)
	var commit: Dictionary = context["store"].call("_create_commit", 8, "slot_a.json", stored["integrity"]["digest"])
	var commit_write: Dictionary = context["storage"].call(
		"write_bytes", "commit_a.json", JSON.stringify(commit, "", true).to_utf8_buffer(), "commit"
	)
	if not bool(slot_write.get("ok", false)) or not bool(commit_write.get("ok", false)):
		failures.append("world format 2: could not seed the stored format 2 files.")
		return
	var session: Variant = context["session"]
	var loaded: Dictionary = session.call("load_game")
	if loaded.get("status") != "ready" or session.get("state") != "ready":
		failures.append("world format 2: a committed format 2 save must load without a prompt: %s" % str(loaded))
		return
	var world: Dictionary = session.call("world_data")
	var migrated_verdant: Dictionary = world["dimensions"].get("verdant_hollow", {})
	if (
		migrated_verdant.get("board") != board
		or migrated_verdant.get("generator") != FIXTURES.active_generator()
		or migrated_verdant.get("orders") != FIXTURES.initial_orders()
		or world["dimensions"].size() != 2
		or not world["dimensions"].has("verdant_hollow")
		or not world["dimensions"].has("nursery")
		or world["active_dimension_id"] != "nursery"
		or world["unlocked_dimension_ids"] != ["verdant_hollow", "nursery"]
		or session.call("board_data") != world["dimensions"]["nursery"]["board"]
		or session.call("nursery_data")["nursery_stage"] != 0
	):
		failures.append("world format 2: Verdant must remain unchanged while the migrated Nursery becomes active: %s" % str(world))
		return
	var played: Dictionary = session.call("generate_seed")
	if played.get("status") != "saving" or int(played.get("generation", -1)) != 9:
		failures.append("world format 2: play must continue and save as the next generation: %s" % str(played))
		return
	if not bool(_process_and_wait(session).get("ok", false)):
		failures.append("world format 2: the first format 4 save failed.")
		return
	session.call("finish_writer")
	var reopened: Variant = _reopen(context)
	if (
		reopened == null
		or reopened.call("board_data")["cells"].size() != 3
		or reopened.call("progress_data") != progress
		or reopened.call("world_data")["dimensions"].size() != 2
		or not reopened.call("world_data")["dimensions"].has("verdant_hollow")
		or not reopened.call("world_data")["dimensions"].has("nursery")
		or reopened.call("world_data")["dimensions"]["verdant_hollow"]["board"] != board
	):
		failures.append("world format 2: upgraded Format-4 state differs after reopen: %s" % (
			"null" if reopened == null else str(reopened.call("world_data"))
		))
	if reopened != null:
		reopened.call("finish_writer")


# Two dimensions: the first keeps the session's board; the second is an empty 5x6 board
# with an inactive generator and one seed. The requested dimension becomes active.
func _two_dimension_world(session: Variant, active_id: String) -> Dictionary:
	var world: Dictionary = session.call("world_data").duplicate(true)
	world["unlocked_dimension_ids"] = ["verdant_hollow", SECOND_DIMENSION]
	world["visited_dimension_ids"] = ["verdant_hollow", SECOND_DIMENSION]
	world["active_dimension_id"] = active_id
	world["dimensions"][SECOND_DIMENSION] = {
		"board": {"width": 5, "height": 6, "cells": [{"x": 2, "y": 2, "item_id": "moonflower_seed"}]},
		"generator": FIXTURES.inactive_generator(),
		"orders": FIXTURES.initial_orders()
	}
	return world


func _install_world(session: Variant, world_data: Dictionary) -> bool:
	var world: WorldState = session.get("_world")
	return world.load_data(
		world_data, session.get("_catalog"), session.get("_generator_catalog"), session.get("_order_catalog")
	)


func _everything(session: Variant) -> Dictionary:
	return {
		"world": session.call("world_data"),
		"progress": session.call("progress_data"),
		"economy": session.call("economy_data"),
		"story": session.call("story_data"),
		"quests": session.call("quest_data"),
		"nursery": session.call("nursery_data"),
		"collections": session.call("collection_data")
	}


func _reopen(context: Dictionary) -> Variant:
	var reopened: Variant = (load(SESSION_PATH) as Script).new()
	reopened.call("configure", context["catalog"], context["store"])
	var loaded: Dictionary = reopened.call("load_game")
	if loaded.get("status") == "recovery_choice":
		var best_id: String = ""
		var best_generation: int = -1
		for candidate: Dictionary in reopened.get("candidates"):
			var generation: int = int(candidate["snapshot"]["generation"])
			if generation > best_generation:
				best_generation = generation
				best_id = str(candidate["id"])
		reopened.call("choose_candidate", best_id)
	if reopened.get("state") != "ready":
		return null
	return reopened


func _ready_context(label: String, failures: Array[String]) -> Dictionary:
	var context: Dictionary = _context(label, failures)
	if context.is_empty():
		return {}
	var started: Dictionary = context["session"].call("start_new_game", false, 5, 6)
	if started.get("status") != "saving":
		failures.append("world setup: initial state was not queued.")
		return {}
	var initial_write: Dictionary = _complete_started_writer(context["session"])
	if not bool(initial_write.get("ok", false)) or context["session"].get("state") != "ready":
		failures.append("world setup: initial state was not confirmed before play.")
		return {}
	return context


func _process_and_wait(session: Variant) -> Dictionary:
	return _complete_started_writer(session, session.call("process_next_save"))


func _complete_started_writer(session: Variant, initial: Dictionary = {}) -> Dictionary:
	var result: Dictionary = initial
	if result.is_empty():
		result = session.call("poll_writer")
	for _attempt: int in range(5000):
		if result.get("status") != "writing":
			return result
		OS.delay_msec(1)
		result = session.call("poll_writer")
	return {"ok": false, "status": "timeout", "error": "Save writer did not finish in time."}


func _context(label: String, failures: Array[String]) -> Dictionary:
	for path: String in [SESSION_PATH, STORE_PATH, CATALOG_PATH]:
		if not ResourceLoader.exists(path):
			failures.append("world session: required dependency is not present: %s" % path)
			return {}
	var storage: Variant = FIXTURES.create_isolated_storage(label)
	var catalog: Variant = (load(CATALOG_PATH) as Script).new()
	if not bool(catalog.call("load_from_file")):
		failures.append("world session: could not load the item catalog.")
		return {}
	var store: Variant = (load(STORE_PATH) as Script).new()
	store.call("configure", storage, catalog)
	var session: Variant = (load(SESSION_PATH) as Script).new()
	session.call("configure", catalog, store)
	return {"storage": storage, "catalog": catalog, "store": store, "session": session}
