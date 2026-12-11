extends RefCounted

const SNAPSHOT_PATH: String = "res://scripts/persistence/save_snapshot.gd"
const CATALOG_PATH: String = "res://scripts/game/item_catalog.gd"

class FailingHash extends SaveSnapshot:
	func _digest(_payload: Dictionary) -> String:
		return ""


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
	var created: Dictionary = snapshot_service.call("create", 7, board, progress, catalog)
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
		snapshot.get("format_version") != 1
		or snapshot.get("generation") != 7
		or snapshot.get("board") != board
		or snapshot.get("progress") != progress
		or snapshot.get("integrity", {}).get("algorithm") != "sha256"
	):
		failures.append("snapshot round trip: dimensions, cells, progress, version, or integrity changed.")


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
		var result: Dictionary = snapshot_service.call(
			"create", 0, invalid_board, _initial_progress(), catalog
		)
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
		var result: Dictionary = snapshot_service.call(
			"create", 0, _empty_board(), progress, catalog
		)
		if bool(result.get("ok", false)):
			failures.append("snapshot validation: accepted unordered milestones or an inconsistent badge.")
			return


func _test_rejects_versions_generation_and_integrity(failures: Array[String]) -> void:
	var context: Dictionary = _context(failures)
	if context.is_empty():
		return
	var snapshot_service: Variant = context["snapshot_service"]
	var catalog: Variant = context["catalog"]
	var created: Dictionary = snapshot_service.call(
		"create", 0, _empty_board(), _initial_progress(), catalog
	)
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
	var malformed_integrity: Dictionary = source.duplicate(true)
	malformed_integrity["integrity"]["digest"] = "00"
	invalid_snapshots.append(malformed_integrity)
	for invalid_snapshot: Dictionary in invalid_snapshots:
		var result: Dictionary = snapshot_service.call("validate", invalid_snapshot, catalog)
		if bool(result.get("ok", false)):
			failures.append("snapshot validation: accepted an unsupported version, generation, or damaged digest.")
			return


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


func _test_hash_failure_is_not_accepted(failures: Array[String]) -> void:
	var context: Dictionary = _context(failures)
	if context.is_empty():
		return
	var broken: SaveSnapshot = FailingHash.new()
	var created: Dictionary = broken.create(0, _empty_board(), _initial_progress(), context["catalog"])
	var snapshot: Dictionary = context["snapshot_service"].call(
		"create", 0, _empty_board(), _initial_progress(), context["catalog"]
	)["snapshot"]
	snapshot["integrity"]["digest"] = ""
	var validated: Dictionary = broken.validate(snapshot, context["catalog"])
	if bool(created.get("ok", true)) or bool(validated.get("ok", true)):
		failures.append("snapshot validation: a hashing failure was accepted as valid integrity.")


func _empty_board() -> Dictionary:
	return {"width": 5, "height": 6, "cells": []}


func _initial_progress() -> Dictionary:
	return {"milestone_completion": [false, false, false], "badge_awarded": false}
