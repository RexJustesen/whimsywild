extends RefCounted

const SNAPSHOT_PATH: String = "res://scripts/persistence/save_snapshot.gd"
const CATALOG_PATH: String = "res://scripts/game/item_catalog.gd"
const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")


class FailingHash extends SaveSnapshot:
	func _digest(_payload: Dictionary) -> String:
		return ""


# Builds stored format 1 snapshots exactly as the previous release wrote them.
class LegacyWriter extends SaveSnapshot:
	func legacy_snapshot(generation: int, board: Dictionary, progress: Dictionary) -> Dictionary:
		var payload: Dictionary = {
			"format_version": 1,
			"generation": generation,
			"board": board,
			"progress": progress
		}
		var snapshot: Dictionary = payload.duplicate(true)
		snapshot["integrity"] = {"algorithm": "sha256", "digest": _digest(payload)}
		return snapshot


# Builds stored format 2 and 3 snapshots exactly as previous releases wrote them.
class PreviousWriter extends SaveSnapshot:
	func previous_snapshot(
		generation: int, board: Dictionary, progress: Dictionary, generator: Dictionary,
		orders: Dictionary, economy: Dictionary
	) -> Dictionary:
		var payload: Dictionary = {
			"format_version": 2,
			"generation": generation,
			"board": board,
			"progress": progress,
			"generator": generator,
			"orders": orders,
			"economy": economy
		}
		var snapshot: Dictionary = payload.duplicate(true)
		snapshot["integrity"] = {"algorithm": "sha256", "digest": _digest(payload)}
		return snapshot

	func reseal(snapshot: Dictionary) -> Dictionary:
		var payload: Dictionary = snapshot.duplicate(true)
		payload.erase("integrity")
		var sealed: Dictionary = payload.duplicate(true)
		sealed["integrity"] = {"algorithm": "sha256", "digest": _digest(payload)}
		return sealed


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	for path: String in [SNAPSHOT_PATH, CATALOG_PATH]:
		if not ResourceLoader.exists(path):
			return {
				"tests_run": 1,
				"failures": ["snapshot validation: persistence implementation is not present yet: %s" % path]
			}
	tests_run += 1
	_test_round_trip_preserves_state(failures)
	tests_run += 1
	_test_rejects_bad_dimensions_and_cells(failures)
	tests_run += 1
	_test_rejects_invalid_progress_and_badge(failures)
	tests_run += 1
	_test_rejects_versions_generation_and_integrity(failures)
	tests_run += 1
	_test_hash_failure_is_not_accepted(failures)
	tests_run += 1
	_test_rejects_missing_and_unknown_fields(failures)
	tests_run += 1
	_test_generator_must_agree_with_the_board(failures)
	tests_run += 1
	_test_rejects_invalid_orders_and_economy(failures)
	tests_run += 1
	_test_format_one_migrates_without_inventing_history(failures)
	tests_run += 1
	_test_format_one_migration_rejects_a_full_board(failures)
	tests_run += 1
	_test_damaged_format_one_is_not_migrated(failures)
	tests_run += 1
	_test_order_and_economy_round_trip(failures)
	tests_run += 1
	_test_format_three_full_state_round_trip(failures)
	tests_run += 1
	_test_format_three_migrates_to_four(failures)
	tests_run += 1
	_test_format_three_rejects_missing_and_unexpected_fields(failures)
	tests_run += 1
	_test_format_three_detects_tampering(failures)
	tests_run += 1
	_test_format_two_migrates_into_the_default_dimension(failures)
	tests_run += 1
	_test_damaged_format_two_is_not_migrated(failures)
	tests_run += 1
	_test_format_one_chains_through_to_format_three(failures)
	tests_run += 1
	_test_format_four_migrates_pending_introductions(failures)
	return {"tests_run": tests_run, "failures": failures}


func _test_format_four_migrates_pending_introductions(failures: Array[String]) -> void:
	var context: Dictionary = _context(failures)
	if context.is_empty():
		return
	var service: SaveSnapshot = context["snapshot_service"]
	var catalog: ItemCatalog = context["catalog"]
	var created: Dictionary = _create(service, catalog, 7, FIXTURES.empty_board())
	if not bool(created.get("ok", false)):
		failures.append("format 4 migration: could not create fixture")
		return
	var source: Dictionary = created["snapshot"].duplicate(true)
	source["format_version"] = 4
	source["hubs"] = {"seen_introduction_ids": ["welcome"]}
	var writer: PreviousWriter = PreviousWriter.new()
	source = writer.reseal(source)
	var result: Dictionary = service.validate(source, catalog)
	if not bool(result.get("ok", false)):
		failures.append("format 4 migration rejected: " + str(result.get("error", "")))
		return
	var migrated: Dictionary = result["snapshot"]
	if migrated.get("format_version") != 5 \
			or migrated.get("hubs") != {"seen_introduction_ids": ["welcome"], "pending_introduction_ids": []} \
			or migrated.get("world") != source["world"] \
			or result.get("source_digest") != source["integrity"]["digest"] \
			or not bool(result.get("migrated", false)):
		failures.append("format 4 migration changed progress, omitted the pending queue, or lost the source digest")
	var tampered: Dictionary = source.duplicate(true)
	tampered["hubs"]["seen_introduction_ids"].append("another")
	if bool(service.validate(tampered, catalog).get("ok", false)):
		failures.append("format 4 migration accepted a tampered introduction history")
	var unexpected: Dictionary = source.duplicate(true)
	unexpected["hubs"]["pending_introduction_ids"] = []
	unexpected = writer.reseal(unexpected)
	if bool(service.validate(unexpected, catalog).get("ok", false)):
		failures.append("format 4 migration accepted unsupported hub fields")


func _test_round_trip_preserves_state(failures: Array[String]) -> void:
	var context: Dictionary = _context(failures)
	if context.is_empty():
		return
	var snapshot_service: Variant = context["snapshot_service"]
	var catalog: Variant = context["catalog"]
	var board: Dictionary = {
		"width": 4,
		"height": 5,
		"cells": [
			{"x": 0, "y": 0, "item_id": "moonflower_seed"},
			{"x": 3, "y": 2, "item_id": "moonflower_bloom"}
		]
	}
	var progress: Dictionary = {
		"milestone_completion": [true, true, false],
		"badge_awarded": false
	}
	var created: Dictionary = _create(snapshot_service, catalog, 7, board, progress)
	if not bool(created.get("ok", false)):
		failures.append("snapshot round trip: valid state was rejected: %s" % str(created.get("error", "")))
		return
	var json_text: String = str(snapshot_service.call("to_json", created["snapshot"]))
	var parsed: Variant = JSON.parse_string(json_text)
	var validated: Dictionary = snapshot_service.call("validate", parsed, catalog)
	if not bool(validated.get("ok", false)):
		failures.append(
			"snapshot round trip: serialized snapshot failed validation: %s"
			% str(validated.get("error", "unknown error"))
		)
		return
	var snapshot: Dictionary = validated["snapshot"]
	var slice: Dictionary = SaveSnapshot.active_slice(snapshot)
	if (
		snapshot.get("format_version") != 5
		or snapshot.get("generation") != 7
		or slice.get("board") != board
		or snapshot.get("progress") != progress
		or slice.get("generator") != FIXTURES.inactive_generator()
		or slice.get("orders") != FIXTURES.initial_orders()
		or snapshot.get("economy") != FIXTURES.initial_economy()
		or snapshot.has("board") or snapshot.has("generator") or snapshot.has("orders")
		or snapshot.get("integrity", {}).get("algorithm") != "sha256"
		or bool(validated.get("migrated", true))
		or validated.get("source_digest") != snapshot["integrity"]["digest"]
	):
		failures.append("snapshot round trip: dimensions, cells, state, version, or integrity changed.")


func _test_rejects_bad_dimensions_and_cells(failures: Array[String]) -> void:
	var context: Dictionary = _context(failures)
	if context.is_empty():
		return
	var snapshot_service: Variant = context["snapshot_service"]
	var catalog: Variant = context["catalog"]
	var invalid_boards: Array[Dictionary] = [
		{"width": 2, "height": 3, "cells": []},
		{"width": 3, "height": 8, "cells": []},
		{"width": 3, "height": 3, "cells": [{"x": 3, "y": 0, "item_id": "moonflower_seed"}]},
		{
			"width": 3,
			"height": 3,
			"cells": [
				{"x": 1, "y": 1, "item_id": "moonflower_seed"},
				{"x": 1, "y": 1, "item_id": "moonflower_sprout"}
			]
		},
		{"width": 3, "height": 3, "cells": [{"x": 0, "y": 0, "item_id": "unknown_item"}]}
	]
	for invalid_board: Dictionary in invalid_boards:
		var result: Dictionary = _create(snapshot_service, catalog, 0, invalid_board)
		if bool(result.get("ok", false)):
			failures.append("snapshot validation: accepted invalid dimensions, coordinates, duplicate cells, or item ID.")
			return


func _test_rejects_invalid_progress_and_badge(failures: Array[String]) -> void:
	var context: Dictionary = _context(failures)
	if context.is_empty():
		return
	var snapshot_service: Variant = context["snapshot_service"]
	var catalog: Variant = context["catalog"]
	var invalid_progress: Array[Dictionary] = [
		{"milestone_completion": [false, true, false], "badge_awarded": false},
		{"milestone_completion": [true, true, true], "badge_awarded": false},
		{"milestone_completion": [true, 0, false], "badge_awarded": false},
		{"milestone_completion": [false, false], "badge_awarded": false}
	]
	for progress: Dictionary in invalid_progress:
		var result: Dictionary = _create(snapshot_service, catalog, 0, FIXTURES.empty_board(), progress)
		if bool(result.get("ok", false)):
			failures.append("snapshot validation: accepted unordered milestones or an inconsistent badge.")
			return


func _test_rejects_versions_generation_and_integrity(failures: Array[String]) -> void:
	var context: Dictionary = _context(failures)
	if context.is_empty():
		return
	var snapshot_service: Variant = context["snapshot_service"]
	var catalog: Variant = context["catalog"]
	var created: Dictionary = _create(snapshot_service, catalog, 0, FIXTURES.empty_board())
	if not bool(created.get("ok", false)):
		failures.append("snapshot validation: could not create valid source snapshot.")
		return
	var source: Dictionary = created["snapshot"]
	var invalid_snapshots: Array[Dictionary] = []
	var unsupported: Dictionary = source.duplicate(true)
	unsupported["format_version"] = 99
	invalid_snapshots.append(unsupported)
	var negative_generation: Dictionary = source.duplicate(true)
	negative_generation["generation"] = -1
	invalid_snapshots.append(negative_generation)
	var damaged: Dictionary = source.duplicate(true)
	damaged["world"]["dimensions"]["verdant_hollow"]["board"]["width"] = 4
	invalid_snapshots.append(damaged)
	var damaged_economy: Dictionary = source.duplicate(true)
	damaged_economy["economy"]["balances"]["bronze_marks"] = 99
	invalid_snapshots.append(damaged_economy)
	var damaged_orders: Dictionary = source.duplicate(true)
	damaged_orders["world"]["dimensions"]["verdant_hollow"]["orders"]["completed_order_ids"] = []
	damaged_orders["world"]["dimensions"]["verdant_hollow"]["orders"]["active_order_id"] = null
	invalid_snapshots.append(damaged_orders)
	var malformed_integrity: Dictionary = source.duplicate(true)
	malformed_integrity["integrity"]["digest"] = "00"
	invalid_snapshots.append(malformed_integrity)
	for invalid_snapshot: Dictionary in invalid_snapshots:
		var result: Dictionary = snapshot_service.call("validate", invalid_snapshot, catalog)
		if bool(result.get("ok", false)):
			failures.append("snapshot validation: accepted an unsupported version, generation, or damaged digest.")
			return


func _test_hash_failure_is_not_accepted(failures: Array[String]) -> void:
	var context: Dictionary = _context(failures)
	if context.is_empty():
		return
	var broken: SaveSnapshot = FailingHash.new()
	var created: Dictionary = _create(broken, context["catalog"], 0, FIXTURES.empty_board())
	var snapshot: Dictionary = _create(
		context["snapshot_service"], context["catalog"], 0, FIXTURES.empty_board()
	)["snapshot"]
	snapshot["integrity"]["digest"] = ""
	var validated: Dictionary = broken.validate(snapshot, context["catalog"])
	if bool(created.get("ok", true)) or bool(validated.get("ok", true)):
		failures.append("snapshot validation: a hashing failure was accepted as valid integrity.")


func _test_rejects_missing_and_unknown_fields(failures: Array[String]) -> void:
	var context: Dictionary = _context(failures)
	if context.is_empty():
		return
	var snapshot_service: Variant = context["snapshot_service"]
	var catalog: Variant = context["catalog"]
	var source: Dictionary = _create(snapshot_service, catalog, 0, FIXTURES.empty_board())["snapshot"]
	for removed: String in ["progress", "economy", "world", "narratives", "nursery", "collections", "integrity"]:
		var missing: Dictionary = source.duplicate(true)
		missing.erase(removed)
		if bool(snapshot_service.call("validate", missing, catalog).get("ok", false)):
			failures.append("snapshot validation: accepted a snapshot missing '%s'." % removed)
			return
	var extra: Dictionary = source.duplicate(true)
	extra["premium_currency"] = 5
	if bool(snapshot_service.call("validate", extra, catalog).get("ok", false)):
		failures.append("snapshot validation: accepted an unknown top-level field.")
	var extra_generator: Dictionary = source.duplicate(true)
	extra_generator["world"]["dimensions"]["verdant_hollow"]["generator"]["extra"] = true
	if bool(snapshot_service.call("validate", extra_generator, catalog).get("ok", false)):
		failures.append("snapshot validation: accepted an unknown generator field.")


func _test_generator_must_agree_with_the_board(failures: Array[String]) -> void:
	var context: Dictionary = _context(failures)
	if context.is_empty():
		return
	var snapshot_service: Variant = context["snapshot_service"]
	var catalog: Variant = context["catalog"]
	var generator_cell: Dictionary = {"x": 0, "y": 0, "item_id": "moonflower_generator"}
	var with_generator: Dictionary = {"width": 5, "height": 6, "cells": [generator_cell]}
	var two_generators: Dictionary = {
		"width": 5,
		"height": 6,
		"cells": [generator_cell, {"x": 1, "y": 0, "item_id": "moonflower_generator"}]
	}
	var cases: Array[Dictionary] = [
		{"name": "active generator missing from the board", "board": FIXTURES.empty_board(), "generator": FIXTURES.active_generator(), "valid": false},
		{"name": "generator on the board while inactive", "board": with_generator, "generator": FIXTURES.inactive_generator(), "valid": false},
		{"name": "two generators on the board", "board": two_generators, "generator": FIXTURES.active_generator(), "valid": false},
		{"name": "active generator on the board", "board": with_generator, "generator": FIXTURES.active_generator(), "valid": true},
		{"name": "unknown generator id", "board": with_generator, "generator": {"generator_id": "mystery", "level": 1, "remaining_cooldown_seconds": 0, "active": true}, "valid": false},
		{"name": "negative cooldown", "board": with_generator, "generator": {"generator_id": "moonflower_generator", "level": 1, "remaining_cooldown_seconds": -1, "active": true}, "valid": false},
		{"name": "zero level", "board": with_generator, "generator": {"generator_id": "moonflower_generator", "level": 0, "remaining_cooldown_seconds": 0, "active": true}, "valid": false}
	]
	for case: Dictionary in cases:
		var result: Dictionary = _create(
			snapshot_service, catalog, 0, case["board"], null, case["generator"]
		)
		if bool(result.get("ok", false)) != bool(case["valid"]):
			failures.append("generator consistency: %s was %s." % [case["name"], "accepted" if bool(result.get("ok", false)) else "rejected"])


func _test_rejects_invalid_orders_and_economy(failures: Array[String]) -> void:
	var context: Dictionary = _context(failures)
	if context.is_empty():
		return
	var snapshot_service: Variant = context["snapshot_service"]
	var catalog: Variant = context["catalog"]
	var bad_orders: Array[Dictionary] = [
		{"active_order_id": "mystery_order", "completed_order_ids": []},
		{"active_order_id": "moonflower_first_request", "completed_order_ids": ["moonflower_first_request"]},
		{"active_order_id": null, "completed_order_ids": ["moonflower_first_request", "moonflower_first_request"]},
		{"active_order_id": null, "completed_order_ids": ["mystery_order"]},
		{"active_order_id": null}
	]
	for orders: Dictionary in bad_orders:
		if bool(_create(snapshot_service, catalog, 0, FIXTURES.empty_board(), null, null, orders).get("ok", false)):
			failures.append("order validation: accepted %s." % str(orders))
			return
	var bad_economies: Array[Dictionary] = [
		{"balances": {"bronze_marks": -1, "silver_marks": 0, "gold_marks": 0}},
		{"balances": {"bronze_marks": 0, "silver_marks": 1.5, "gold_marks": 0}},
		{"balances": {"bronze_marks": 0, "silver_marks": 0, "gold_marks": "4"}},
		{"balances": {"bronze_marks": 1.0e100, "silver_marks": 0, "gold_marks": 0}},
		{"balances": {"bronze_marks": 1, "silver_marks": 0, "gold_marks": 0, "premium_gems": 3}},
		{"balances": {"bronze_marks": 1}},
		{"balances": {"whimsy_marks": 1, "silver_marks": 0, "gold_marks": 0}},
		{"balances": {}},
		{"bronze_marks": 1}
	]
	for economy: Dictionary in bad_economies:
		if bool(_create(snapshot_service, catalog, 0, FIXTURES.empty_board(), null, null, null, economy).get("ok", false)):
			failures.append("economy validation: accepted %s." % str(economy))
			return


func _test_order_and_economy_round_trip(failures: Array[String]) -> void:
	var context: Dictionary = _context(failures)
	if context.is_empty():
		return
	var snapshot_service: Variant = context["snapshot_service"]
	var catalog: Variant = context["catalog"]
	var orders: Dictionary = {"active_order_id": "moonflower_second_request", "completed_order_ids": ["moonflower_first_request"]}
	var economy: Dictionary = {"balances": {"bronze_marks": 4, "silver_marks": 2, "gold_marks": 1}}
	var created: Dictionary = _create(snapshot_service, catalog, 3, FIXTURES.empty_board(), null, null, orders, economy)
	if not bool(created.get("ok", false)):
		failures.append("order round trip: completed order and balance were rejected: %s" % str(created.get("error", "")))
		return
	var reloaded: Dictionary = snapshot_service.call(
		"from_json", str(snapshot_service.call("to_json", created["snapshot"])), catalog
	)
	if (
		not bool(reloaded.get("ok", false))
		or SaveSnapshot.active_slice(reloaded["snapshot"]).get("orders") != orders
		or reloaded["snapshot"].get("economy") != economy
	):
		failures.append("order round trip: completed order or balance changed after JSON reload.")


func _test_format_one_migrates_without_inventing_history(failures: Array[String]) -> void:
	var context: Dictionary = _context(failures)
	if context.is_empty():
		return
	var catalog: Variant = context["catalog"]
	var writer: LegacyWriter = LegacyWriter.new()
	var board: Dictionary = {
		"width": 5,
		"height": 6,
		"cells": [
			{"x": 0, "y": 0, "item_id": "moonflower_seed"},
			{"x": 1, "y": 0, "item_id": "moonflower_bloom"}
		]
	}
	var progress: Dictionary = {"milestone_completion": [true, true, true], "badge_awarded": true}
	var legacy: Dictionary = writer.legacy_snapshot(11, board, progress)
	var result: Dictionary = writer.validate(JSON.parse_string(writer.to_json(legacy)), catalog)
	if not bool(result.get("ok", false)):
		failures.append("migration: a valid format 1 snapshot was rejected: %s" % str(result.get("error", "")))
		return
	var migrated: Dictionary = result["snapshot"]
	var old_slice: Dictionary = migrated["world"]["dimensions"]["verdant_hollow"]
	var migrated_cells: Array = old_slice["board"]["cells"]
	var generator_cells: Array = migrated_cells.filter(
		func(cell: Dictionary) -> bool: return cell["item_id"] == "moonflower_generator"
	)
	if (
		not bool(result.get("migrated", false))
		or migrated.get("format_version") != 5
		or migrated["world"]["active_dimension_id"] != "nursery"
		or not migrated["world"]["dimensions"].has("nursery")
		or migrated.get("generation") != 11
		or migrated_cells.size() != 3
		or generator_cells.size() != 1
		or generator_cells[0]["x"] != 2 or generator_cells[0]["y"] != 0
		or migrated.get("progress") != progress
		or old_slice.get("generator") != FIXTURES.active_generator()
		or old_slice.get("orders") != FIXTURES.initial_orders()
		or migrated["hubs"] != {"seen_introduction_ids": [], "pending_introduction_ids": []}
		or migrated.get("economy") != FIXTURES.initial_economy()
	):
		failures.append("migration: format 1 state was not preserved with only the documented defaults added: %s" % str(migrated))
	if result.get("source_digest") != legacy["integrity"]["digest"]:
		failures.append("migration: commit records must still match the stored format 1 digest.")
	var again: Dictionary = writer.validate(migrated, catalog)
	if not bool(again.get("ok", false)) or bool(again.get("migrated", true)):
		failures.append("migration: the migrated snapshot must itself be a valid format 4 snapshot.")
	var repeated: Dictionary = writer.validate(JSON.parse_string(writer.to_json(legacy)), catalog)
	if repeated.get("snapshot") != migrated:
		failures.append("migration: migrating the same snapshot twice must give an identical result.")


func _test_format_one_migration_rejects_a_full_board(failures: Array[String]) -> void:
	var context: Dictionary = _context(failures)
	if context.is_empty():
		return
	var writer: LegacyWriter = LegacyWriter.new()
	var cells: Array[Dictionary] = []
	for y: int in range(3):
		for x: int in range(3):
			cells.append({"x": x, "y": y, "item_id": "moonflower_seed"})
	var board: Dictionary = {"width": 3, "height": 3, "cells": cells}
	var legacy: Dictionary = writer.legacy_snapshot(2, board, FIXTURES.initial_progress())
	var result: Dictionary = writer.validate(legacy, context["catalog"])
	if bool(result.get("ok", false)) or not str(result.get("error", "")).to_lower().contains("full"):
		failures.append("migration: a full board must be rejected without overwriting an item: %s" % str(result))


func _test_damaged_format_one_is_not_migrated(failures: Array[String]) -> void:
	var context: Dictionary = _context(failures)
	if context.is_empty():
		return
	var writer: LegacyWriter = LegacyWriter.new()
	var legacy: Dictionary = writer.legacy_snapshot(2, FIXTURES.empty_board(), FIXTURES.initial_progress())
	var tampered: Dictionary = legacy.duplicate(true)
	tampered["board"]["cells"] = [{"x": 0, "y": 0, "item_id": "moonflower_seed"}]
	var extra: Dictionary = legacy.duplicate(true)
	extra["economy"] = {"balances": {"bronze_marks": 100, "silver_marks": 0, "gold_marks": 0}}
	for damaged: Dictionary in [tampered, extra]:
		if bool(writer.validate(damaged, context["catalog"]).get("ok", false)):
			failures.append("migration: a damaged or extended format 1 snapshot must not migrate.")
			return


func _full_world() -> Dictionary:
	var generator_cell: Dictionary = {"x": 0, "y": 0, "item_id": "moonflower_generator"}
	return {
		"active_dimension_id": "verdant_hollow",
		"unlocked_dimension_ids": ["verdant_hollow", "glimmer_reach"],
		"visited_dimension_ids": ["verdant_hollow", "glimmer_reach"],
		"current_story_chapter_id": "verdant_arrival",
		"dimensions": {
			"verdant_hollow": {
				"board": {"width": 5, "height": 6, "cells": [generator_cell, {"x": 1, "y": 0, "item_id": "moonflower_seed"}]},
				"generator": FIXTURES.active_generator(),
				"orders": FIXTURES.initial_orders()
			},
			"glimmer_reach": {
				"board": FIXTURES.empty_board(4, 4),
				"generator": FIXTURES.inactive_generator(),
				"orders": FIXTURES.initial_orders()
			}
		},
		"nursery_tray": {"slots": [{"item_id": "moonflower_bloom", "origin_dimension_id": "glimmer_reach"}]}
	}


func _full_narratives() -> Dictionary:
	return {
		"story": {
			"active_scene_id": "verdant_arrival_two",
			"active_line_index": 2,
			"completed_scene_ids": ["verdant_arrival_one"],
			"completed_chapter_ids": [],
			"seen_character_ids": ["moss_keeper"],
			"pending_trigger_ids": ["glimmer_chapter"]
		},
		"quests": {
			"active_quest_ids": ["first_bloom"],
			"completed_quest_ids": ["first_seed"],
			"progress_by_quest_id": {"first_bloom": [1, 0]}
		}
	}


func _full_nursery() -> Dictionary:
	return {
		"installed_upgrade_ids": ["potting_bench"],
		"nursery_stage": 1,
		"completed_upgrade_ids": ["potting_bench", "lantern_rack"],
		"decor_slot_states": {"window_sill": "fern_pot"}
	}


func _full_collections() -> Dictionary:
	return {
		"owned_collectible_ids": ["glow_pebble", "silver_leaf"],
		"discovery_order_by_id": {"glow_pebble": 1, "silver_leaf": 3},
		"next_discovery_order": 4
	}


func _create_full(service: Variant, catalog: Variant, generation: int = 9) -> Dictionary:
	return service.call(
		"create_world", generation, _full_world(), FIXTURES.initial_progress(),
		{"balances": {"bronze_marks": 3, "silver_marks": 0, "gold_marks": 0}},
		_full_narratives(), _full_nursery(), _full_collections(), catalog
	)


func _as_format3(snapshot: Dictionary, sealer: PreviousWriter) -> Dictionary:
	var payload: Dictionary = snapshot.duplicate(true)
	payload.erase("integrity")
	payload.erase("hubs")
	payload["format_version"] = 3
	return sealer.reseal(payload)


func _test_format_three_full_state_round_trip(failures: Array[String]) -> void:
	var context: Dictionary = _context(failures)
	if context.is_empty():
		return
	var service: Variant = context["snapshot_service"]
	var catalog: Variant = context["catalog"]
	var created: Dictionary = _create_full(service, catalog)
	if not bool(created.get("ok", false)):
		failures.append("format 3 round trip: full state was rejected: %s" % str(created.get("error", "")))
		return
	var snapshot: Dictionary = created["snapshot"]
	var expected_keys: Array = [
		"format_version", "generation", "progress", "economy", "world", "narratives",
		"nursery", "collections", "hubs", "integrity"
	]
	var actual_keys: Array = snapshot.keys()
	actual_keys.sort()
	expected_keys.sort()
	if actual_keys != expected_keys:
		failures.append("format 4 round trip: the snapshot must have exactly the format 4 keys: %s" % str(actual_keys))
	var reloaded: Dictionary = service.call("from_json", str(service.call("to_json", snapshot)), catalog)
	if not bool(reloaded.get("ok", false)):
		failures.append("format 3 round trip: serialized full state failed validation: %s" % str(reloaded.get("error", "")))
		return
	var restored: Dictionary = reloaded["snapshot"]
	if (
		restored != snapshot
		or bool(reloaded.get("migrated", true))
		or reloaded.get("source_digest") != snapshot["integrity"]["digest"]
		or restored["world"]["dimensions"].size() != 2
		or restored["world"]["dimensions"]["glimmer_reach"]["board"] != FIXTURES.empty_board(4, 4)
		or restored["narratives"] != _full_narratives()
		or restored["nursery"] != _full_nursery()
		or restored["collections"] != _full_collections()
	):
		failures.append("format 3 round trip: world, narratives, nursery, or collections changed after a JSON reload.")
	var single: Dictionary = _create(service, catalog, 1, FIXTURES.empty_board())
	if (
		not bool(single.get("ok", false))
		or single["snapshot"]["world"]["dimensions"].keys() != ["verdant_hollow"]
		or single["snapshot"]["world"]["unlocked_dimension_ids"] != ["verdant_hollow"]
		or single["snapshot"]["world"]["nursery_tray"] != {"slots": []}
		or single["snapshot"]["nursery"]["nursery_stage"] != 0
		or single["snapshot"]["collections"]["next_discovery_order"] != 1
	):
		failures.append("format 3 create: the seven-argument create must build a single-dimension snapshot with empty new sections.")


func _test_format_three_migrates_to_four(failures: Array[String]) -> void:
	var context: Dictionary = _context(failures)
	if context.is_empty():
		return
	var service: Variant = context["snapshot_service"]
	var catalog: Variant = context["catalog"]
	var writer: PreviousWriter = PreviousWriter.new()
	var current: Dictionary = _create_full(service, catalog)["snapshot"]
	var source: Dictionary = _as_format3(current, writer)
	var result: Dictionary = service.call("validate", source, catalog)
	if not bool(result.get("ok", false)):
		failures.append("format 3 migration: valid source was rejected: %s" % str(result.get("error", "")))
		return
	var migrated: Dictionary = result["snapshot"]
	if (
		migrated.get("format_version") != 5
		or migrated["world"]["active_dimension_id"] != "nursery"
		or migrated["world"]["dimensions"]["verdant_hollow"] != source["world"]["dimensions"]["verdant_hollow"]
		or not migrated["world"]["dimensions"].has("nursery")
		or migrated["hubs"] != {"seen_introduction_ids": [], "pending_introduction_ids": []}
		or result.get("source_digest") != source["integrity"]["digest"]
		or not bool(result.get("migrated", false))
	):
		failures.append("format 3 migration: progress was not preserved with a deterministic Nursery slice and hub state.")


func _test_format_three_rejects_missing_and_unexpected_fields(failures: Array[String]) -> void:
	var context: Dictionary = _context(failures)
	if context.is_empty():
		return
	var service: Variant = context["snapshot_service"]
	var catalog: Variant = context["catalog"]
	var sealer: PreviousWriter = PreviousWriter.new()
	var source: Dictionary = _as_format3(_create_full(service, catalog)["snapshot"], sealer)
	var paths: Array[Array] = [
		[],
		["world"],
		["world", "dimensions", "verdant_hollow"],
		["narratives"],
		["narratives", "story"],
		["narratives", "quests"],
		["nursery"],
		["collections"],
		["world", "nursery_tray"]
	]
	for path: Array in paths:
		var container: Dictionary = source.duplicate(true)
		var target: Dictionary = container
		for step: Variant in path:
			target = target[step]
		for key: Variant in target.keys():
			if path.is_empty() and (key == "format_version" or key == "integrity"):
				continue
			var missing: Dictionary = container.duplicate(true)
			var missing_target: Dictionary = missing
			for step: Variant in path:
				missing_target = missing_target[step]
			missing_target.erase(key)
			if bool(service.call("validate", sealer.reseal(missing), catalog).get("ok", false)):
				failures.append("format 3 keys: accepted %s without '%s'." % [str(path), str(key)])
				return
		var extra: Dictionary = container.duplicate(true)
		var extra_target: Dictionary = extra
		for step: Variant in path:
			extra_target = extra_target[step]
		extra_target["unexpected_field"] = 1
		if bool(service.call("validate", sealer.reseal(extra), catalog).get("ok", false)):
			failures.append("format 3 keys: accepted an unexpected field under %s." % str(path))
			return
	var with_legacy_board: Dictionary = source.duplicate(true)
	with_legacy_board["board"] = FIXTURES.empty_board()
	if bool(service.call("validate", sealer.reseal(with_legacy_board), catalog).get("ok", false)):
		failures.append("format 3 keys: a top-level board must be rejected.")


func _test_format_three_detects_tampering(failures: Array[String]) -> void:
	var context: Dictionary = _context(failures)
	if context.is_empty():
		return
	var service: Variant = context["snapshot_service"]
	var catalog: Variant = context["catalog"]
	var source: Dictionary = _as_format3(
		_create_full(service, catalog)["snapshot"], PreviousWriter.new()
	)
	var edits: Array[Callable] = [
		func(snapshot: Dictionary) -> void: snapshot["world"]["nursery_tray"]["slots"].clear(),
		func(snapshot: Dictionary) -> void: snapshot["nursery"]["nursery_stage"] = 2,
		func(snapshot: Dictionary) -> void: snapshot["narratives"]["story"]["active_line_index"] = 3,
		func(snapshot: Dictionary) -> void: snapshot["narratives"]["quests"]["progress_by_quest_id"]["first_bloom"] = [2, 0],
		func(snapshot: Dictionary) -> void: snapshot["collections"]["next_discovery_order"] = 5,
		func(snapshot: Dictionary) -> void: snapshot["world"]["current_story_chapter_id"] = "other_chapter",
		func(snapshot: Dictionary) -> void: snapshot["world"]["dimensions"]["glimmer_reach"]["board"]["cells"].append({"x": 0, "y": 0, "item_id": "moonflower_seed"})
	]
	for edit: Callable in edits:
		var tampered: Dictionary = source.duplicate(true)
		edit.call(tampered)
		var result: Dictionary = service.call("validate", tampered, catalog)
		if bool(result.get("ok", false)) or not str(result.get("error", "")).to_lower().contains("integrity"):
			failures.append("format 3 integrity: a hand-edited field was accepted or failed for another reason: %s" % str(result.get("error", "")))
			return


func _test_format_two_migrates_into_the_default_dimension(failures: Array[String]) -> void:
	var context: Dictionary = _context(failures)
	if context.is_empty():
		return
	var catalog: Variant = context["catalog"]
	var writer: PreviousWriter = PreviousWriter.new()
	var board: Dictionary = {
		"width": 5,
		"height": 6,
		"cells": [
			{"x": 0, "y": 0, "item_id": "moonflower_generator"},
			{"x": 1, "y": 0, "item_id": "moonflower_seed"},
			{"x": 2, "y": 3, "item_id": "moonflower_bloom"}
		]
	}
	var progress: Dictionary = {"milestone_completion": [true, false, false], "badge_awarded": false}
	var orders: Dictionary = {"active_order_id": "moonflower_second_request", "completed_order_ids": ["moonflower_first_request"]}
	var economy: Dictionary = {"balances": {"bronze_marks": 4, "silver_marks": 2, "gold_marks": 1}}
	var stored: Dictionary = writer.previous_snapshot(
		13, board, progress, FIXTURES.active_generator(), orders, economy
	)
	var result: Dictionary = writer.validate(JSON.parse_string(writer.to_json(stored)), catalog)
	if not bool(result.get("ok", false)):
		failures.append("format 2 migration: a valid format 2 snapshot was rejected: %s" % str(result.get("error", "")))
		return
	var migrated: Dictionary = result["snapshot"]
	var slice: Dictionary = SaveSnapshot.active_slice(migrated)
	var defaults: Dictionary = {
		"story": {
			"active_scene_id": "", "active_line_index": 0, "completed_scene_ids": [],
			"completed_chapter_ids": [], "seen_character_ids": [], "pending_trigger_ids": []
		},
		"quests": {"active_quest_ids": [], "completed_quest_ids": [], "progress_by_quest_id": {}}
	}
	if (
		not bool(result.get("migrated", false))
		or 		migrated.get("format_version") != 5
		or migrated.get("generation") != 13
		or migrated.has("board") or migrated.has("generator") or migrated.has("orders")
		or slice.get("board") == board
		or migrated["world"]["dimensions"]["verdant_hollow"]["board"] != board
		or migrated["world"]["dimensions"]["verdant_hollow"]["generator"] != FIXTURES.active_generator()
		or migrated["world"]["dimensions"]["verdant_hollow"]["orders"] != orders
		or migrated.get("progress") != progress
		or migrated.get("economy") != economy
		or migrated["world"]["dimensions"].keys() != ["verdant_hollow", "nursery"]
		or migrated["world"]["active_dimension_id"] != "nursery"
		or migrated["world"]["unlocked_dimension_ids"] != ["verdant_hollow", "nursery"]
		or migrated["world"]["visited_dimension_ids"] != ["verdant_hollow", "nursery"]
		or migrated["world"]["current_story_chapter_id"] != ""
		or migrated["world"]["nursery_tray"] != {"slots": []}
		or migrated.get("narratives") != defaults
		or migrated["nursery"]["nursery_stage"] != 0
		or not migrated["nursery"]["installed_upgrade_ids"].is_empty()
		or not migrated["collections"]["owned_collectible_ids"].is_empty()
	):
		failures.append("format 2 migration: existing state and the new Nursery slice must be preserved: %s" % str(migrated))
	# T016: commit records refer to the stored file's digest, never the migrated digest.
	if (
		result.get("source_digest") != stored["integrity"]["digest"]
		or result.get("source_digest") == migrated["integrity"]["digest"]
	):
		failures.append("format 2 migration: source_digest must be the stored file's digest, not the format 4 digest.")
	var again: Dictionary = writer.validate(migrated, catalog)
	if (
		not bool(again.get("ok", false))
		or bool(again.get("migrated", true))
		or again.get("snapshot") != migrated
		or again.get("source_digest") != migrated["integrity"]["digest"]
	):
		failures.append("format 2 migration: the migrated snapshot must itself be a valid format 4 snapshot.")
	var repeated: Dictionary = writer.validate(JSON.parse_string(writer.to_json(stored)), catalog)
	if repeated.get("snapshot") != migrated or repeated.get("source_digest") != result.get("source_digest"):
		failures.append("format 2 migration: migrating the same snapshot twice must give an identical result.")


func _test_damaged_format_two_is_not_migrated(failures: Array[String]) -> void:
	var context: Dictionary = _context(failures)
	if context.is_empty():
		return
	var service: Variant = context["snapshot_service"]
	var catalog: Variant = context["catalog"]
	var writer: PreviousWriter = PreviousWriter.new()
	var stored: Dictionary = writer.previous_snapshot(
		2, FIXTURES.empty_board(), FIXTURES.initial_progress(), FIXTURES.inactive_generator(),
		FIXTURES.initial_orders(), FIXTURES.initial_economy()
	)
	var tampered: Dictionary = stored.duplicate(true)
	tampered["board"]["cells"] = [{"x": 0, "y": 0, "item_id": "moonflower_seed"}]
	var bad_digest: Dictionary = stored.duplicate(true)
	bad_digest["integrity"]["digest"] = "0".repeat(64)
	var missing: Dictionary = stored.duplicate(true)
	missing.erase("economy")
	var extra: Dictionary = stored.duplicate(true)
	extra["world"] = {}
	for damaged: Dictionary in [tampered, bad_digest, missing, extra]:
		if bool(service.call("validate", damaged, catalog).get("ok", false)):
			failures.append("format 2 migration: a damaged or extended format 2 snapshot must not migrate.")
			return


func _test_format_one_chains_through_to_format_three(failures: Array[String]) -> void:
	var context: Dictionary = _context(failures)
	if context.is_empty():
		return
	var catalog: Variant = context["catalog"]
	var writer: LegacyWriter = LegacyWriter.new()
	var legacy: Dictionary = writer.legacy_snapshot(
		5, {"width": 4, "height": 4, "cells": [{"x": 0, "y": 0, "item_id": "moonflower_seed"}]},
		FIXTURES.initial_progress()
	)
	var result: Dictionary = writer.validate(legacy, catalog)
	if not bool(result.get("ok", false)):
		failures.append("format 1 chain: a valid format 1 snapshot was rejected: %s" % str(result.get("error", "")))
		return
	var snapshot: Dictionary = result["snapshot"]
	if (
		snapshot.get("format_version") != 5
		or snapshot["world"]["active_dimension_id"] != "nursery"
		or snapshot["world"]["dimensions"]["verdant_hollow"]["board"]["width"] != 4
		or snapshot["world"]["dimensions"]["verdant_hollow"]["generator"] != FIXTURES.active_generator()
		or not snapshot["world"]["dimensions"].has("nursery")
		or not snapshot["narratives"]["story"]["completed_scene_ids"].is_empty()
		or result.get("source_digest") != legacy["integrity"]["digest"]
	):
		failures.append("format 1 chain: a format 1 save must arrive as a complete format 4 snapshot: %s" % str(snapshot))


func _create(
	service: Variant,
	catalog: Variant,
	generation: int,
	board: Dictionary,
	progress: Variant = null,
	generator: Variant = null,
	orders: Variant = null,
	economy: Variant = null
) -> Dictionary:
	return service.call(
		"create",
		generation,
		board,
		FIXTURES.initial_progress() if progress == null else progress,
		FIXTURES.inactive_generator() if generator == null else generator,
		FIXTURES.initial_orders() if orders == null else orders,
		FIXTURES.initial_economy() if economy == null else economy,
		catalog
	)


func _context(failures: Array[String]) -> Dictionary:
	if not ResourceLoader.exists(SNAPSHOT_PATH):
		failures.append("snapshot validation: SaveSnapshot implementation is not present yet.")
		return {}
	if not ResourceLoader.exists(CATALOG_PATH):
		failures.append("snapshot validation: ItemCatalog dependency is missing.")
		return {}
	var catalog: Variant = (load(CATALOG_PATH) as Script).new()
	if not bool(catalog.call("load_from_file")):
		failures.append("snapshot validation: could not load the project item catalog.")
		return {}
	return {
		"snapshot_service": (load(SNAPSHOT_PATH) as Script).new(),
		"catalog": catalog
	}
