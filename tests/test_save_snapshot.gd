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
	return {"tests_run": tests_run, "failures": failures}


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
	if (
		snapshot.get("format_version") != 2
		or snapshot.get("generation") != 7
		or snapshot.get("board") != board
		or snapshot.get("progress") != progress
		or snapshot.get("generator") != FIXTURES.inactive_generator()
		or snapshot.get("orders") != FIXTURES.initial_orders()
		or snapshot.get("economy") != FIXTURES.initial_economy()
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
	damaged["board"]["width"] = 4
	invalid_snapshots.append(damaged)
	var damaged_economy: Dictionary = source.duplicate(true)
	damaged_economy["economy"]["balances"]["bronze_marks"] = 99
	invalid_snapshots.append(damaged_economy)
	var damaged_orders: Dictionary = source.duplicate(true)
	damaged_orders["orders"]["completed_order_ids"] = []
	damaged_orders["orders"]["active_order_id"] = null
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
	for removed: String in ["generator", "orders", "economy", "board", "progress", "integrity"]:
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
	extra_generator["generator"]["extra"] = true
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
		or reloaded["snapshot"].get("orders") != orders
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
	var migrated_cells: Array = migrated["board"]["cells"]
	var generator_cells: Array = migrated_cells.filter(
		func(cell: Dictionary) -> bool: return cell["item_id"] == "moonflower_generator"
	)
	if (
		not bool(result.get("migrated", false))
		or migrated.get("format_version") != 2
		or migrated.get("generation") != 11
		or migrated_cells.size() != 3
		or generator_cells.size() != 1
		or generator_cells[0]["x"] != 2 or generator_cells[0]["y"] != 0
		or migrated.get("progress") != progress
		or migrated.get("generator") != FIXTURES.active_generator()
		or migrated.get("orders") != FIXTURES.initial_orders()
		or migrated.get("economy") != FIXTURES.initial_economy()
	):
		failures.append("migration: format 1 state was not preserved with only the documented defaults added: %s" % str(migrated))
	if result.get("source_digest") != legacy["integrity"]["digest"]:
		failures.append("migration: commit records must still match the stored format 1 digest.")
	var again: Dictionary = writer.validate(migrated, catalog)
	if not bool(again.get("ok", false)) or bool(again.get("migrated", true)):
		failures.append("migration: the migrated snapshot must itself be a valid format 2 snapshot.")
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
