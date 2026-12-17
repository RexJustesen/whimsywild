extends RefCounted

const SNAPSHOT_PATH: String = "res://scripts/persistence/save_snapshot.gd"
const STORE_PATH: String = "res://scripts/persistence/save_store.gd"
const FIXTURES_PATH: String = "res://tests/support/test_fixtures.gd"
const FIXTURES_SCRIPT: Script = preload("res://tests/support/test_fixtures.gd")
const CATALOG_PATH: String = "res://scripts/game/item_catalog.gd"

class FailingCommitHash extends SaveStore:
	func _commit_digest(_payload: Dictionary) -> String:
		return ""


# Writes stored format 1 snapshots exactly as the previous release did.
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

	func reseal(snapshot: Dictionary) -> Dictionary:
		var payload: Dictionary = snapshot.duplicate(true)
		payload.erase("integrity")
		var sealed: Dictionary = payload.duplicate(true)
		sealed["integrity"] = {"algorithm": "sha256", "digest": _digest(payload)}
		return sealed


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	for path: String in [SNAPSHOT_PATH, STORE_PATH, FIXTURES_PATH, CATALOG_PATH]:
		if not ResourceLoader.exists(path):
			return {
				"tests_run": 1,
				"failures": ["recovery: persistence implementation is not present yet: %s" % path]
			}
	tests_run += 1
	_test_normal_and_uncertain_two_state_restarts_are_conservative(failures)
	tests_run += 1
	_test_valid_snapshot_without_commit_is_not_silently_loaded(failures)
	tests_run += 1
	_test_indeterminate_candidates_are_preserved_before_each_choice(failures)
	tests_run += 1
	_test_failed_write_preserves_previous_valid_candidates(failures)
	tests_run += 1
	_test_preservation_failure_blocks_overwrite(failures)
	tests_run += 1
	_test_injected_storage_boundaries_are_explicit(failures)
	tests_run += 1
	_test_fresh_start_requires_confirmation_and_preserves_artifacts(failures)
	tests_run += 1
	_test_corrupt_data_requires_confirmation_and_is_preserved(failures)
	tests_run += 1
	_test_uncommitted_valid_snapshot_is_preserved_before_overwrite(failures)
	tests_run += 1
	_test_chosen_older_candidate_survives_interrupted_next_write(failures)
	tests_run += 1
	_test_normal_writes_do_not_create_unbounded_backups(failures)
	tests_run += 1
	_test_commit_hash_failure_blocks_write(failures)
	tests_run += 1
	_test_inaccessible_storage_is_not_a_first_launch(failures)
	tests_run += 1
	_test_committed_format_one_save_loads_and_upgrades_on_next_save(failures)
	tests_run += 1
	_test_unknown_item_and_damaged_format_two_are_not_silently_reset(failures)
	tests_run += 1
	_test_committed_format_two_save_loads_and_upgrades_on_next_save(failures)
	tests_run += 1
	_test_committed_format_four_migrates_with_source_digest(failures)
	FIXTURES_SCRIPT.cleanup_created_storages()
	return {"tests_run": tests_run, "failures": failures}


# Writes stored format 2 snapshots exactly as the previous release did.
class PreviousWriter extends SaveSnapshot:
	func previous_snapshot(generation: int, board: Dictionary) -> Dictionary:
		var payload: Dictionary = {
			"format_version": 2,
			"generation": generation,
			"board": board,
			"progress": FIXTURES_SCRIPT.initial_progress(),
			"generator": FIXTURES_SCRIPT.active_generator(),
			"orders": FIXTURES_SCRIPT.initial_orders(),
			"economy": FIXTURES_SCRIPT.initial_economy()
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


func _test_committed_format_four_migrates_with_source_digest(failures: Array[String]) -> void:
	var context: Dictionary = _context("format_four_upgrade", failures)
	if context.is_empty():
		return
	var writer: PreviousWriter = PreviousWriter.new()
	var stored: Dictionary = _snapshot(context["snapshot_service"], context["catalog"], 6, 0)
	stored["format_version"] = 4
	stored["hubs"] = {"seen_introduction_ids": ["welcome"]}
	stored = writer.reseal(stored)
	var slot_write: Dictionary = context["storage"].call(
		"write_bytes", "slot_a.json", writer.to_json(stored).to_utf8_buffer(), "write"
	)
	var commit: Dictionary = context["store"].call("_create_commit", 6, "slot_a.json", stored["integrity"]["digest"])
	var commit_write: Dictionary = context["storage"].call(
		"write_bytes", "commit_a.json", JSON.stringify(commit, "", true).to_utf8_buffer(), "commit"
	)
	if not bool(slot_write.get("ok", false)) or not bool(commit_write.get("ok", false)):
		failures.append("format 4 upgrade: could not seed the committed save")
		return
	var inspected: Dictionary = context["store"].call("inspect")
	if inspected.get("status") != "ready" or not inspected.get("errors", []).is_empty() \
			or inspected["candidate"]["snapshot"]["hubs"] != {
				"seen_introduction_ids": ["welcome"], "pending_introduction_ids": []
			}:
		failures.append("format 4 upgrade: original commit did not match the migrated snapshot: %s" % str(inspected))


# T016: the commit record of a stored format 2 file refers to that file's own digest.
func _test_committed_format_two_save_loads_and_upgrades_on_next_save(failures: Array[String]) -> void:
	var context: Dictionary = _context("format_two_upgrade", failures)
	if context.is_empty():
		return
	var writer: PreviousWriter = PreviousWriter.new()
	var board: Dictionary = {
		"width": 5, "height": 6,
		"cells": [
			{"x": 0, "y": 0, "item_id": "moonflower_generator"},
			{"x": 1, "y": 0, "item_id": "moonflower_seed"}
		]
	}
	var stored: Dictionary = writer.previous_snapshot(6, board)
	var slot_write: Dictionary = context["storage"].call(
		"write_bytes", "slot_a.json", writer.to_json(stored).to_utf8_buffer(), "write"
	)
	var commit: Dictionary = context["store"].call("_create_commit", 6, "slot_a.json", stored["integrity"]["digest"])
	var commit_write: Dictionary = context["storage"].call(
		"write_bytes", "commit_a.json", JSON.stringify(commit, "", true).to_utf8_buffer(), "commit"
	)
	if not bool(slot_write.get("ok", false)) or not bool(commit_write.get("ok", false)):
		failures.append("format 2 upgrade: could not seed the stored format 2 files.")
		return
	var inspected: Dictionary = context["store"].call("inspect")
	if inspected.get("status") != "ready" or not inspected.get("errors", []).is_empty():
		failures.append("format 2 upgrade: a committed format 2 save must load cleanly: %s" % str(inspected))
		return
	var candidate: Dictionary = inspected["candidate"]["snapshot"]
	if (
		candidate.get("format_version") != 5
		or candidate["world"]["dimensions"]["verdant_hollow"]["board"] != board
		or SaveSnapshot.active_slice(candidate)["board"]["width"] != 6
		or inspected["candidate"]["summary"] != "6x7, 2 items, 0/3 goals, no badge"
	):
		failures.append("format 2 upgrade: the loaded candidate lost its board or omitted the new Nursery hub.")
		return
	var next_payload: Dictionary = candidate.duplicate(true)
	next_payload["generation"] = 7
	next_payload.erase("integrity")
	var next: Dictionary = writer.reseal(next_payload)
	var saved: Dictionary = context["store"].call("save", next)
	if not bool(saved.get("ok", false)):
		failures.append("format 2 upgrade: the first format 4 save failed: %s" % str(saved.get("error", "")))
		return
	var reinspected: Dictionary = context["store"].call("inspect")
	if not reinspected.get("errors", []).is_empty() or reinspected.get("status") not in ["ready", "recovery_choice"]:
		failures.append("format 2 upgrade: format 2 and format 4 saves must both validate against their own commits: %s" % str(reinspected))


func _test_committed_format_one_save_loads_and_upgrades_on_next_save(failures: Array[String]) -> void:
	var context: Dictionary = _context("format_one_upgrade", failures)
	if context.is_empty():
		return
	var writer: LegacyWriter = LegacyWriter.new()
	var board: Dictionary = {"width": 5, "height": 6, "cells": [{"x": 0, "y": 0, "item_id": "moonflower_seed"}]}
	var progress: Dictionary = {"milestone_completion": [true, false, false], "badge_awarded": false}
	var legacy: Dictionary = writer.legacy_snapshot(3, board, progress)
	var slot_write: Dictionary = context["storage"].call(
		"write_bytes", "slot_a.json", writer.to_json(legacy).to_utf8_buffer(), "write"
	)
	var commit: Dictionary = context["store"].call("_create_commit", 3, "slot_a.json", legacy["integrity"]["digest"])
	var commit_write: Dictionary = context["storage"].call(
		"write_bytes", "commit_a.json", JSON.stringify(commit, "", true).to_utf8_buffer(), "commit"
	)
	if not bool(slot_write.get("ok", false)) or not bool(commit_write.get("ok", false)):
		failures.append("format 1 upgrade: could not seed the stored format 1 files.")
		return
	var inspected: Dictionary = context["store"].call("inspect")
	if inspected.get("status") != "ready" or not inspected.get("errors", []).is_empty():
		failures.append("format 1 upgrade: a committed format 1 save must load cleanly: %s" % str(inspected))
		return
	var candidate: Dictionary = inspected["candidate"]["snapshot"]
	var slice: Dictionary = SaveSnapshot.active_slice(candidate)
	if (
		candidate.get("format_version") != 5
		or candidate.get("progress") != progress
		or slice["generator"].get("active") != true
		or slice["board"]["cells"].size() != 2
		or candidate["world"]["dimensions"]["verdant_hollow"]["board"]["cells"].size() != 2
	):
		failures.append("format 1 upgrade: the loaded candidate lost progress or the migrated boards.")
		return
	var next_payload: Dictionary = candidate.duplicate(true)
	next_payload["generation"] = 4
	next_payload["world"]["dimensions"]["nursery"]["board"]["cells"].append(
		{"x": 2, "y": 0, "item_id": "moonflower_seed"}
	)
	next_payload.erase("integrity")
	var next: Dictionary = writer.reseal(next_payload)
	var saved: Dictionary = context["store"].call("save", next)
	if not bool(saved.get("ok", false)):
		failures.append("format 1 upgrade: the first format 4 save failed: %s" % str(saved.get("error", "")))
		return
	var reinspected: Dictionary = context["store"].call("inspect")
	if (
		reinspected.get("status") != "recovery_choice"
		or reinspected.get("candidates", []).size() != 2
		or not reinspected.get("errors", []).is_empty()
	):
		failures.append("format 1 upgrade: format 1 and format 4 saves must both validate against their own commits: %s" % str(reinspected))


func _test_unknown_item_and_damaged_format_two_are_not_silently_reset(failures: Array[String]) -> void:
	var context: Dictionary = _context("damaged_format_two", failures)
	if context.is_empty():
		return
	var good: Dictionary = _snapshot(context["snapshot_service"], context["catalog"], 1, 0)
	var unknown_item: Dictionary = good.duplicate(true)
	unknown_item["world"]["dimensions"]["verdant_hollow"]["board"]["cells"][0]["item_id"] = "moonflower_unknown"
	var missing_economy: Dictionary = good.duplicate(true)
	missing_economy.erase("economy")
	for damaged: Dictionary in [unknown_item, missing_economy]:
		var fresh: Dictionary = _context("damaged_variant", failures)
		var text: String = JSON.stringify(damaged, "", true)
		fresh["storage"].call("write_bytes", "slot_a.json", text.to_utf8_buffer(), "write")
		var inspected: Dictionary = fresh["store"].call("inspect")
		if inspected.get("status") == "empty" or inspected.get("status") == "ready":
			failures.append("damaged format 2: unknown items or missing state must not load or look like a first launch.")
			return
		if inspected.get("errors", []).is_empty():
			failures.append("damaged format 2: the problem must be reported.")
			return


func _test_normal_and_uncertain_two_state_restarts_are_conservative(failures: Array[String]) -> void:
	var left: Dictionary = _context("normal_restart", failures)
	var right: Dictionary = _context("uncertain_restart", failures)
	if left.is_empty() or right.is_empty():
		return
	var snapshot_service: Variant = left["snapshot_service"]
	var start: Dictionary = _snapshot(snapshot_service, left["catalog"], 0, 0)
	var next: Dictionary = _snapshot(snapshot_service, left["catalog"], 1, 1)
	var final: Dictionary = _snapshot(snapshot_service, left["catalog"], 2, 2)
	if not _seed(left["store"], start, failures) or not _seed(left["store"], next, failures):
		return
	if not _seed(right["store"], start, failures) or not _seed(right["store"], next, failures):
		return
	var successful: Dictionary = left["store"].call("save", final)
	right["storage"].call("fail_next", "reopen")
	var uncertain: Dictionary = right["store"].call("save", final)
	if bool(successful.get("ok", false)) != true or bool(uncertain.get("ok", true)):
		failures.append("recovery: expected matching success and uncertain post-write failure outcomes.")
		return
	if not bool(uncertain.get("uncertain", false)):
		failures.append("recovery: failed post-commit verification did not identify uncertain outcome.")
		return
	right["storage"].call("clear_failure", "reopen")
	if _artifact_bytes(left["storage"]) != _artifact_bytes(right["storage"]):
		failures.append("recovery: reported success and failure did not leave identical active artifacts.")
		return
	for store: Variant in [left["store"], right["store"]]:
		var inspected: Dictionary = store.call("inspect")
		if inspected.get("status") != "recovery_choice":
			failures.append("recovery: distinct valid states must prompt after normal and uncertain restarts.")
			return
		if inspected.get("candidates", []).size() < 2:
			failures.append("recovery: both valid state candidates must remain available.")
			return


func _test_valid_snapshot_without_commit_is_not_silently_loaded(failures: Array[String]) -> void:
	var context: Dictionary = _context("missing_commit", failures)
	if context.is_empty():
		return
	var snapshot: Dictionary = _snapshot(
		context["snapshot_service"], context["catalog"], 4, 1
	)
	var serialized: String = str(context["snapshot_service"].call("to_json", snapshot))
	var write_result: Dictionary = context["storage"].call(
		"write_bytes", "slot_a.json", serialized.to_utf8_buffer(), "write"
	)
	if not bool(write_result.get("ok", false)):
		failures.append("recovery: isolated fixture could not write the uncommitted snapshot.")
		return
	var inspected: Dictionary = context["store"].call("inspect")
	if inspected.get("status") != "load_failed":
		failures.append("recovery: valid snapshot without a valid commit record must not become a silent load.")
		return
	if inspected.get("candidates", []).is_empty():
		failures.append("recovery: valid but uncommitted snapshot must remain available for conservative recovery.")


func _test_indeterminate_candidates_are_preserved_before_each_choice(failures: Array[String]) -> void:
	for selected_cell: int in [0, 1]:
		var context: Dictionary = _context("choose_candidate_%d" % selected_cell, failures)
		if context.is_empty():
			return
		var first: Dictionary = _snapshot(
			context["snapshot_service"], context["catalog"], 5, 0
		)
		var second: Dictionary = _snapshot(
			context["snapshot_service"], context["catalog"], 8, 1
		)
		_write_slot(context, "slot_a.json", first, failures)
		_write_slot(context, "slot_b.json", second, failures)
		var inspected: Dictionary = context["store"].call("inspect")
		var candidates: Array = inspected.get("candidates", [])
		if inspected.get("status") != "recovery_choice" or candidates.size() != 2:
			failures.append("recovery: distinct valid candidates with indeterminate order must be offered.")
			return
		if inspected.get("errors", []).is_empty():
			failures.append("recovery: indeterminate candidate order was not reported.")
			return
		for candidate: Dictionary in candidates:
			var label: String = str(candidate.get("label", "")).to_lower()
			if label.contains("older") or label.contains("confirmed") or label.contains("newer"):
				failures.append("recovery: candidate labels made an unsupported age or confirmation claim.")
				return
		var chosen: Dictionary = candidates[selected_cell]
		var result: Dictionary = context["store"].call("select_candidate", str(chosen.get("id", "")))
		if not bool(result.get("ok", false)):
			failures.append("recovery: candidate selection failed before resume: %s" % str(result.get("error", "")))
			return
		if result.get("snapshot") != chosen.get("snapshot"):
			failures.append("recovery: selection returned a different player state.")
			return
		if str(result.get("backup_path", "")).is_empty():
			failures.append("recovery: originals were not preserved and verified before resuming.")
			return
		if not bool(context["storage"].call("backup_matches_originals", str(result["backup_path"]))):
			failures.append("recovery: preserved candidate copies do not match original bytes.")
			return


func _test_failed_write_preserves_previous_valid_candidates(failures: Array[String]) -> void:
	var context: Dictionary = _context("retry_preservation", failures)
	if context.is_empty():
		return
	for generation: int in [0, 1]:
		if not _seed(context["store"], _snapshot(context["snapshot_service"], context["catalog"], generation, generation), failures):
			return
	var before: Dictionary = _artifact_bytes(context["storage"])
	context["storage"].call("fail_next", "write")
	var failed: Dictionary = context["store"].call(
		"save", _snapshot(context["snapshot_service"], context["catalog"], 2, 2)
	)
	if bool(failed.get("ok", true)):
		failures.append("recovery: injected write failure was reported as success.")
		return
	if before != _artifact_bytes(context["storage"]):
		failures.append("recovery: a failed retry overwrote a prior valid candidate.")
		return
	var retried: Dictionary = context["store"].call(
		"save", _snapshot(context["snapshot_service"], context["catalog"], 2, 2)
	)
	if not bool(retried.get("ok", false)):
		failures.append("recovery: retry failed after the injected write error.")
		return
	var backup_path: String = str(retried.get("backup_path", ""))
	if backup_path.is_empty() or not bool(
		context["storage"].call("backup_matches_originals", backup_path)
	):
		failures.append("recovery: exact prior candidates were not verified before retry.")


func _test_preservation_failure_blocks_overwrite(failures: Array[String]) -> void:
	var context: Dictionary = _context("backup_failure", failures)
	if context.is_empty():
		return
	for generation: int in [0, 1]:
		if not _seed(context["store"], _snapshot(context["snapshot_service"], context["catalog"], generation, generation), failures):
			return
	context["storage"].call("fail_next", "write")
	context["store"].call(
		"save", _snapshot(context["snapshot_service"], context["catalog"], 2, 2)
	)
	var before: Dictionary = _artifact_bytes(context["storage"])
	context["storage"].call("fail_next", "backup")
	var result: Dictionary = context["store"].call(
		"save", _snapshot(context["snapshot_service"], context["catalog"], 2, 2)
	)
	if bool(result.get("ok", true)) or before != _artifact_bytes(context["storage"]):
		failures.append("recovery: preservation failure must block overwrite and leave originals intact.")


func _test_injected_storage_boundaries_are_explicit(failures: Array[String]) -> void:
	for operation: String in ["open", "write", "flush", "verification", "commit", "reopen"]:
		var context: Dictionary = _context("failure_%s" % operation, failures)
		if context.is_empty():
			return
		context["storage"].call("fail_next", operation)
		var result: Dictionary = context["store"].call(
			"start_new_game",
			_snapshot(context["snapshot_service"], context["catalog"], 0, 0),
			false
		)
		if bool(result.get("ok", true)) or str(result.get("error", "")).is_empty():
			failures.append(
				"recovery: %s failure was not surfaced explicitly: %s, operations=%s, queued=%s"
				% [
					operation,
					str(result),
					str(context["storage"].get("operation_log")),
					str(context["storage"].get("failure_counts"))
				]
			)
			return
		var active_artifacts: Dictionary = context["storage"].call("artifact_bytes")
		if not active_artifacts.is_empty():
			var after_interruption: Dictionary = context["store"].call("inspect")
			if after_interruption.get("status") == "empty":
				failures.append(
					"recovery: %s interruption with surviving artifacts looked like an empty first launch."
					% operation
				)
				return
			if operation in ["flush", "verification", "commit"] and after_interruption.get("candidates", []).is_empty():
				failures.append(
					"recovery: %s interruption lost a complete valid snapshot candidate." % operation
				)
				return


func _test_fresh_start_requires_confirmation_and_preserves_artifacts(failures: Array[String]) -> void:
	var context: Dictionary = _context("confirmed_fresh_start", failures)
	if context.is_empty():
		return
	if not _seed(
		context["store"],
		_snapshot(context["snapshot_service"], context["catalog"], 0, 0),
		failures
	):
		return
	var before: Dictionary = _artifact_bytes(context["storage"])
	var denied: Dictionary = context["store"].call(
		"start_new_game",
		_snapshot(context["snapshot_service"], context["catalog"], 0, -1),
		false
	)
	if bool(denied.get("ok", true)) or before != _artifact_bytes(context["storage"]):
		failures.append("recovery: existing player data was replaced without fresh-start confirmation.")
		return
	var accepted: Dictionary = context["store"].call(
		"start_new_game",
		_snapshot(context["snapshot_service"], context["catalog"], 1, -1),
		true
	)
	if not bool(accepted.get("ok", false)):
		failures.append("recovery: confirmed new game failed: %s" % str(accepted.get("error", "")))
		return
	if str(accepted.get("backup_path", "")).is_empty() or not bool(
		context["storage"].call("backup_matches_originals", str(accepted["backup_path"]))
	):
		failures.append("recovery: fresh start proceeded without verified preservation.")


func _test_corrupt_data_requires_confirmation_and_is_preserved(failures: Array[String]) -> void:
	var context: Dictionary = _context("corrupt_data", failures)
	if context.is_empty():
		return
	var corrupt_bytes: PackedByteArray = "{ definitely not json".to_utf8_buffer()
	context["storage"].call("write_bytes", "slot_a.json", corrupt_bytes, "write")
	var inspection: Dictionary = context["store"].call("inspect")
	if inspection.get("status") != "load_failed":
		failures.append("recovery: corrupt save data was silently treated as a first launch.")
		return
	var fresh_snapshot: Dictionary = _snapshot(
		context["snapshot_service"], context["catalog"], 0, -1
	)
	var unconfirmed: Dictionary = context["store"].call(
		"start_new_game", fresh_snapshot, false
	)
	if bool(unconfirmed.get("ok", true)):
		failures.append("recovery: corrupt data was overwritten without explicit confirmation.")
		return
	var confirmed: Dictionary = context["store"].call(
		"start_new_game", fresh_snapshot, true
	)
	if (
		not bool(confirmed.get("ok", false))
		or str(confirmed.get("backup_path", "")).is_empty()
		or not bool(
			context["storage"].call("backup_matches_originals", str(confirmed["backup_path"]))
		)
	):
		failures.append("recovery: confirmed corrupt-data recovery did not preserve original bytes.")
		return
	if context["store"].call("inspect").get("status") != "ready":
		failures.append("recovery: confirmed fresh state retained invalid active artifacts.")


func _test_uncommitted_valid_snapshot_is_preserved_before_overwrite(failures: Array[String]) -> void:
	var context: Dictionary = _context("uncommitted_overwrite", failures)
	if context.is_empty():
		return
	for generation: int in [0, 1]:
		if not _seed(
			context["store"],
			_snapshot(context["snapshot_service"], context["catalog"], generation, generation),
			failures
		):
			return
	context["storage"].call("remove_file", "commit_b.json")
	var inspection: Dictionary = context["store"].call("inspect")
	if (
		inspection.get("status") != "recovery_choice"
		or inspection.get("candidates", []).size() != 2
	):
		failures.append("recovery: valid snapshot without commit metadata was not retained as evidence.")
		return
	var previous: Dictionary = _artifact_bytes(context["storage"])
	var blocked: Dictionary = context["store"].call(
		"save", _snapshot(context["snapshot_service"], context["catalog"], 2, 2)
	)
	if bool(blocked.get("ok", true)) or previous != _artifact_bytes(context["storage"]):
		failures.append("recovery: a missing active commit did not block the in-session write.")
		return
	var saved: Dictionary = context["store"].call(
		"select_candidate", "slot_a"
	)
	if not bool(saved.get("ok", false)):
		failures.append("recovery: could not preserve and select the remaining committed candidate.")
		return
	saved = context["store"].call(
		"save", _snapshot(context["snapshot_service"], context["catalog"], 2, 2)
	)
	if not bool(saved.get("ok", false)):
		failures.append("recovery: retry with an uncommitted candidate failed unexpectedly.")
		return
	if str(saved.get("slot", "")) == "slot_a.json":
		failures.append("recovery: retry overwrote the slot identified by the valid prior commit.")
		return
	if str(saved.get("backup_path", "")).is_empty() or not bool(
		context["storage"].call("backup_matches_originals", str(saved["backup_path"]))
	):
		failures.append("recovery: uncommitted candidate and metadata were not exactly preserved.")
		return
	if previous.get("slot_b.json") == null:
		failures.append("recovery setup: expected a complete uncommitted snapshot before retry.")


func _test_inaccessible_storage_is_not_a_first_launch(failures: Array[String]) -> void:
	var context: Dictionary = _context("inaccessible_storage", failures)
	if context.is_empty():
		return
	context["storage"].call("fail_on", "access")
	var inspection: Dictionary = context["store"].call("inspect")
	if inspection.get("status") != "load_failed":
		failures.append("recovery: inaccessible storage was mistaken for a first launch.")


func _test_normal_writes_do_not_create_unbounded_backups(failures: Array[String]) -> void:
	var context: Dictionary = _context("normal_write_retention", failures)
	if context.is_empty():
		return
	for generation: int in range(12):
		var saved: Dictionary = context["store"].call(
			"save", _snapshot(context["snapshot_service"], context["catalog"], generation, generation)
		)
		if not bool(saved.get("ok", false)):
			failures.append("recovery: normal sequential save failed: %s" % str(saved.get("error", "")))
			return
		if not str(saved.get("backup_path", "")).is_empty():
			failures.append("recovery: ordinary sequential saves created permanent backup directories.")
			return


func _test_commit_hash_failure_blocks_write(failures: Array[String]) -> void:
	var context: Dictionary = _context("commit_hash_failure", failures)
	if context.is_empty():
		return
	var store: SaveStore = FailingCommitHash.new()
	store.configure(context["storage"], context["catalog"])
	var result: Dictionary = store.save(
		_snapshot(context["snapshot_service"], context["catalog"], 0, 0)
	)
	if bool(result.get("ok", true)) or not _artifact_bytes(context["storage"]).is_empty():
		failures.append("recovery: commit hashing failure did not block the save before writing.")


func _test_chosen_older_candidate_survives_interrupted_next_write(failures: Array[String]) -> void:
	var context: Dictionary = _context("chosen_candidate_interruption", failures)
	if context.is_empty():
		return
	for generation: int in [0, 1]:
		if not _seed(
			context["store"],
			_snapshot(context["snapshot_service"], context["catalog"], generation, generation),
			failures
		):
			return
	var inspection: Dictionary = context["store"].call("inspect")
	var chosen_id: String = ""
	for candidate: Dictionary in inspection.get("candidates", []):
		if int(candidate["snapshot"]["generation"]) == 0:
			chosen_id = str(candidate["id"])
	if chosen_id.is_empty():
		failures.append("recovery: could not find the older candidate for interruption test.")
		return
	var selected: Dictionary = context["store"].call("select_candidate", chosen_id)
	if not bool(selected.get("ok", false)):
		failures.append("recovery: could not select the older candidate.")
		return
	var chosen_path: String = "%s.json" % chosen_id
	var before: Dictionary = context["storage"].call("read_bytes", chosen_path, "open")
	var commit_before: Dictionary = context["storage"].call("read_bytes", "commit_a.json", "open")
	context["storage"].call("fail_next", "verification")
	var failed: Dictionary = context["store"].call(
		"save", _snapshot(context["snapshot_service"], context["catalog"], 2, 2)
	)
	var after: Dictionary = context["storage"].call("read_bytes", chosen_path, "open")
	if bool(failed.get("ok", true)) or before.get("bytes") != after.get("bytes"):
		failures.append("recovery: interrupted next write overwrote the selected active candidate.")
		return
	context["storage"].call("fail_next", "reopen")
	var retry: Dictionary = context["store"].call(
		"save", _snapshot(context["snapshot_service"], context["catalog"], 2, 2)
	)
	var commit_after: Dictionary = context["storage"].call("read_bytes", "commit_a.json", "open")
	if bool(retry.get("ok", true)) or commit_before.get("bytes") != commit_after.get("bytes"):
		failures.append("recovery: interrupted retry overwrote the selected candidate's valid commit.")


func _context(label: String, failures: Array[String]) -> Dictionary:
	for path: String in [SNAPSHOT_PATH, STORE_PATH, FIXTURES_PATH, CATALOG_PATH]:
		if not ResourceLoader.exists(path):
			failures.append("recovery: required persistence dependency is not present: %s" % path)
			return {}
	var fixtures: Variant = (load(FIXTURES_PATH) as Script).new()
	var storage: Variant = fixtures.call("create_isolated_storage", label)
	var catalog: Variant = (load(CATALOG_PATH) as Script).new()
	if not bool(catalog.call("load_from_file")):
		failures.append("recovery: could not load test catalog.")
		return {}
	var snapshot_service: Variant = (load(SNAPSHOT_PATH) as Script).new()
	var store: Variant = (load(STORE_PATH) as Script).new()
	store.call("configure", storage, catalog)
	return {
		"storage": storage,
		"catalog": catalog,
		"snapshot_service": snapshot_service,
		"store": store
	}


func _snapshot(service: Variant, catalog: Variant, generation: int, occupied_index: int) -> Dictionary:
	var board: Dictionary = {"width": 5, "height": 6, "cells": []}
	if occupied_index >= 0:
		board["cells"] = [
			{"x": occupied_index % 5, "y": occupied_index / 5, "item_id": "moonflower_seed"}
		]
	return (load(FIXTURES_PATH) as Script).call(
		"create_snapshot", service, catalog, generation, board
	)


func _seed(store: Variant, snapshot: Dictionary, failures: Array[String]) -> bool:
	var result: Dictionary = store.call("save", snapshot)
	if not bool(result.get("ok", false)):
		failures.append("recovery setup: could not save isolated candidate: %s" % str(result.get("error", "")))
		return false
	return true


func _write_slot(context: Dictionary, path: String, snapshot: Dictionary, failures: Array[String]) -> void:
	var text: String = str(context["snapshot_service"].call("to_json", snapshot))
	var result: Dictionary = context["storage"].call(
		"write_bytes", path, text.to_utf8_buffer(), "write"
	)
	if not bool(result.get("ok", false)):
		failures.append("recovery setup: could not write isolated candidate.")


func _artifact_bytes(storage: Variant) -> Dictionary:
	return storage.call("artifact_bytes")
