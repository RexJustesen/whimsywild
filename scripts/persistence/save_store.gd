extends RefCounted
class_name SaveStore

const SNAPSHOT_SCRIPT = preload("res://scripts/persistence/save_snapshot.gd")
const SAVE_ARTIFACTS: Array[String] = [
	"slot_a.json",
	"slot_b.json",
	"commit_a.json",
	"commit_b.json"
]
const COMMIT_VERSION: int = 1

var storage: Object
var catalog: ItemCatalog
var snapshot_service: SaveSnapshot = SNAPSHOT_SCRIPT.new()
var last_committed_generation: int = -1
var _active_slot: String = ""
var _needs_preservation: bool = true


func configure(injected_storage: Object = null, item_catalog: ItemCatalog = null) -> void:
	storage = injected_storage if injected_storage != null else LocalStorage.new()
	catalog = item_catalog
	_active_slot = ""
	_needs_preservation = true


func inspect() -> Dictionary:
	if storage == null or catalog == null:
		return _result("load_failed", "Save storage or the validated item catalog is unavailable.")
	var access_result: Dictionary = _check_access()
	if not bool(access_result.get("ok", false)):
		return _result(
			"load_failed",
			"Save storage is inaccessible; it was not treated as an empty first launch.",
			[],
			[str(access_result.get("error", "Storage access failed."))]
		)

	var artifact_names: Array[String] = _existing_artifacts()
	if artifact_names.is_empty():
		return _result("empty", "")

	var errors: Array[String] = []
	var snapshot_inaccessible: bool = false
	var snapshots_by_slot: Dictionary = {}
	var source_digests_by_slot: Dictionary = {}
	var commits_by_name: Dictionary = {}

	for slot_name: String in ["slot_a.json", "slot_b.json"]:
		if not artifact_names.has(slot_name):
			continue
		var read_result: Dictionary = _read_bytes(slot_name, "open")
		if not bool(read_result.get("ok", false)):
			errors.append(str(read_result.get("error", "Could not read %s." % slot_name)))
			snapshot_inaccessible = true
			continue
		var parsed: Dictionary = snapshot_service.from_json(
			(read_result["bytes"] as PackedByteArray).get_string_from_utf8(),
			catalog
		)
		if bool(parsed.get("ok", false)):
			snapshots_by_slot[slot_name] = parsed["snapshot"]
			source_digests_by_slot[slot_name] = _stored_digest(parsed)
		else:
			errors.append("%s is invalid: %s" % [slot_name, str(parsed.get("error", ""))])

	for commit_name: String in ["commit_a.json", "commit_b.json"]:
		if not artifact_names.has(commit_name):
			continue
		var read_result: Dictionary = _read_bytes(commit_name, "open")
		if not bool(read_result.get("ok", false)):
			errors.append(str(read_result.get("error", "Could not read %s." % commit_name)))
			continue
		var parsed: Dictionary = _parse_commit(
			(read_result["bytes"] as PackedByteArray).get_string_from_utf8()
		)
		if bool(parsed.get("ok", false)):
			commits_by_name[commit_name] = parsed["commit"]
		else:
			errors.append("%s is invalid: %s" % [commit_name, str(parsed.get("error", ""))])

	var valid_candidates: Array[Dictionary] = []
	var matched_commit_slots: Dictionary = {}
	var max_generation: int = -1
	for slot_name: String in ["slot_a.json", "slot_b.json"]:
		if not snapshots_by_slot.has(slot_name):
			continue
		var snapshot: Dictionary = snapshots_by_slot[slot_name]
		max_generation = maxi(max_generation, int(snapshot.get("generation", -1)))
		for commit_name: String in commits_by_name:
			var commit: Dictionary = commits_by_name[commit_name]
			if (
				commit.get("slot") == slot_name
				and commit.get("generation") == snapshot.get("generation")
				and commit.get("snapshot_digest") == str(source_digests_by_slot.get(slot_name, ""))
			):
				matched_commit_slots[slot_name] = true
		valid_candidates.append(_candidate(slot_name, snapshot))

	for commit_name: String in commits_by_name:
		var commit: Dictionary = commits_by_name[commit_name]
		var referenced_slot: String = str(commit.get("slot", ""))
		if (
			not snapshots_by_slot.has(referenced_slot)
			or int(snapshots_by_slot[referenced_slot].get("generation", -1)) != int(commit.get("generation", -2))
			or str(source_digests_by_slot.get(referenced_slot, ""))
				!= str(commit.get("snapshot_digest", ""))
		):
			errors.append("%s does not identify a matching valid snapshot." % commit_name)

	var distinct_candidates: Array[Dictionary] = _distinct_candidates(valid_candidates)
	if snapshot_inaccessible:
		return _result(
			"load_failed",
			"Save data could not be read safely. Preserve the files and retry; no new game was started.",
			distinct_candidates,
			errors,
			max_generation
		)
	if distinct_candidates.size() >= 2:
		var ordering_established: bool = true
		var generations: Dictionary = {}
		for candidate: Dictionary in valid_candidates:
			var slot_id: String = str(candidate.get("id", ""))
			var slot_file: String = "%s.json" % slot_id
			var candidate_generation: int = int(
				candidate.get("snapshot", {}).get("generation", -1)
			)
			if not bool(matched_commit_slots.get(slot_file, false)):
				ordering_established = false
			if generations.has(candidate_generation):
				ordering_established = false
			generations[candidate_generation] = true
		if not ordering_established:
			errors.append("Candidate ordering is indeterminate from valid commit metadata.")
		return _result(
			"recovery_choice",
			"Two distinct valid player states are available. Their confirmation order is not asserted.",
			distinct_candidates,
			errors,
			max_generation
		)
	if distinct_candidates.size() == 1:
		var only_candidate: Dictionary = distinct_candidates[0]
		var has_valid_commit: bool = bool(matched_commit_slots.get(str(only_candidate["id"]) + ".json", false))
		if not has_valid_commit:
			errors.append("A valid snapshot is available without matching valid commit metadata.")
		if not errors.is_empty():
			return _result(
				"load_failed",
				"Save data is inconsistent. Retry or preserve the available candidate before recovery.",
				distinct_candidates,
				errors,
				max_generation
			)
		return {
			"status": "ready",
			"message": "",
			"candidate": only_candidate,
			"candidates": distinct_candidates,
			"max_generation": max_generation,
			"errors": []
		}
	if errors.is_empty():
		errors.append("Save artifacts exist but contain no valid player state.")
	return _result(
		"load_failed",
		"Save data is invalid or incomplete. It was not treated as an empty first launch.",
		distinct_candidates,
		errors,
		max_generation
	)


func save(snapshot_data: Dictionary) -> Dictionary:
	return _save_validated(snapshot_data)


func start_new_game(snapshot_data: Dictionary, confirmed: bool = false) -> Dictionary:
	if catalog == null or storage == null:
		return _write_failure("Save storage or the validated item catalog is unavailable.")
	var existing_state: Dictionary = inspect()
	if existing_state.get("status") != "empty" and not confirmed:
		return _write_failure(
			"Existing save artifacts require explicit fresh-start confirmation and preservation."
		)
	var had_existing_artifacts: bool = not _existing_artifacts().is_empty()
	var saved: Dictionary = _save_validated(snapshot_data, true)
	if not bool(saved.get("ok", false)) or not had_existing_artifacts:
		return saved
	for artifact: String in SAVE_ARTIFACTS:
		if artifact in [str(saved.get("slot", "")), str(saved.get("commit_record", ""))]:
			continue
		if bool(storage.call("file_exists", artifact)) and (
			not storage.has_method("remove_file")
			or not bool(storage.call("remove_file", artifact))
		):
			return _write_failure(
				"Fresh state was saved, but obsolete artifacts could not be retired; preserve and retry.",
				str(saved.get("backup_path", "")),
				true
			)
	var verified: Dictionary = inspect()
	if verified.get("status") != "ready":
		return _write_failure(
			"Fresh state was saved, but the resulting save set could not be validated.",
			str(saved.get("backup_path", "")),
			true
		)
	return saved


func preserve_artifacts() -> Dictionary:
	if storage == null:
		return _preservation_failure("Save storage is unavailable.")
	var artifact_names: Array[String] = _existing_artifacts()
	if artifact_names.is_empty():
		return {"ok": true, "backup_path": "", "copied": [], "error": ""}

	var backup_path: String = _unique_backup_path()
	var directory_result: Dictionary = _make_directory(backup_path)
	if not bool(directory_result.get("ok", false)):
		return _preservation_failure(str(directory_result.get("error", "Could not create preservation directory.")), backup_path)

	var copied: Array[String] = []
	for artifact: String in artifact_names:
		var source_result: Dictionary = _read_bytes(artifact, "backup")
		if not bool(source_result.get("ok", false)):
			return _preservation_failure(
				str(source_result.get("error", "Could not read original save artifact.")),
				backup_path
			)
		var destination: String = "%s/%s" % [backup_path, artifact]
		var write_result: Dictionary = _write_bytes(
			destination, source_result["bytes"], "backup"
		)
		if not bool(write_result.get("ok", false)):
			return _preservation_failure(
				str(write_result.get("error", "Could not copy original save artifact.")),
				backup_path
			)
		var verify_result: Dictionary = _read_bytes(destination, "backup")
		if (
			not bool(verify_result.get("ok", false))
			or verify_result.get("bytes") != source_result.get("bytes")
		):
			return _preservation_failure(
				str(verify_result.get("error", "Preserved artifact verification failed.")),
				backup_path
			)
		copied.append(artifact)
	return {
		"ok": true,
		"backup_path": backup_path,
		"copied": copied,
		"error": ""
	}


func select_candidate(candidate_id: String) -> Dictionary:
	var inspection: Dictionary = inspect()
	var candidate: Dictionary = {}
	for possible: Dictionary in inspection.get("candidates", []):
		if str(possible.get("id", "")) == candidate_id:
			candidate = possible
			break
	if candidate.is_empty():
		return _write_failure("The selected recovery candidate is no longer available.")
	var preserved: Dictionary = preserve_artifacts()
	if not bool(preserved.get("ok", false)):
		return _write_failure(
			"Could not preserve all original save artifacts: %s" % str(preserved.get("error", "")),
			str(preserved.get("backup_path", ""))
		)
	var reloaded: Dictionary = _read_bytes("%s.json" % candidate_id, "reopen")
	if not bool(reloaded.get("ok", false)):
		return _write_failure(
			"Could not re-verify the selected candidate: %s" % str(reloaded.get("error", "")),
			str(preserved.get("backup_path", ""))
		)
	var validation: Dictionary = snapshot_service.from_json(
		(reloaded["bytes"] as PackedByteArray).get_string_from_utf8(),
		catalog
	)
	if (
		not bool(validation.get("ok", false))
		or validation.get("snapshot") != candidate.get("snapshot")
	):
		return _write_failure(
			"The selected candidate changed or failed validation after preservation.",
			str(preserved.get("backup_path", ""))
		)
	var selected_slot: String = "%s.json" % candidate_id
	_active_slot = selected_slot if not _latest_valid_commit(inspection, selected_slot).is_empty() else ""
	_needs_preservation = _active_slot.is_empty()
	return {
		"ok": true,
		"candidate": candidate,
		"snapshot": candidate["snapshot"],
		"backup_path": preserved["backup_path"],
		"error": ""
	}


func _save_validated(snapshot_data: Dictionary, force_preservation: bool = false) -> Dictionary:
	var preserve_before_write: bool = _needs_preservation or force_preservation
	_needs_preservation = true
	if storage == null or catalog == null:
		return _write_failure("Save storage or the validated item catalog is unavailable.")
	var access_result: Dictionary = _check_access()
	if not bool(access_result.get("ok", false)):
		return _write_failure(str(access_result.get("error", "Save storage is inaccessible.")))
	var validation: Dictionary = snapshot_service.validate(snapshot_data, catalog)
	if not bool(validation.get("ok", false)):
		return _write_failure("Snapshot rejected: %s" % str(validation.get("error", "")))
	var snapshot: Dictionary = validation["snapshot"]
	var existing: Array[String] = _existing_artifacts()
	var inspection: Dictionary = inspect()
	if not inspection.get("errors", []).is_empty():
		preserve_before_write = true
	if not _active_slot.is_empty() and _latest_valid_commit(inspection, _active_slot).is_empty():
		return _write_failure("The active committed snapshot could not be verified; no save was overwritten.")
	var generation_error: String = _check_generation(snapshot, existing)
	if not generation_error.is_empty():
		return _write_failure(generation_error)
	var backup_path: String = ""
	if not existing.is_empty() and (preserve_before_write or _active_slot.is_empty()):
		var preservation: Dictionary = preserve_artifacts()
		if not bool(preservation.get("ok", false)):
			return _write_failure(
				"Could not preserve save artifacts before writing: %s"
				% str(preservation.get("error", "")),
				str(preservation.get("backup_path", ""))
			)
		backup_path = str(preservation.get("backup_path", ""))

	var target_slot: String = _choose_snapshot_slot(inspection, existing)
	var commit_name: String = _choose_commit_name(inspection)
	var commit: Dictionary = _create_commit(
		int(snapshot["generation"]),
		target_slot,
		snapshot_service.snapshot_digest(snapshot)
	)
	if commit.is_empty():
		return _write_failure("Could not calculate the commit integrity digest.", backup_path)
	var snapshot_text: String = snapshot_service.to_json(snapshot)
	var snapshot_bytes: PackedByteArray = snapshot_text.to_utf8_buffer()
	var snapshot_write: Dictionary = _write_bytes(target_slot, snapshot_bytes, "write")
	if not bool(snapshot_write.get("ok", false)):
		return _write_failure(
			str(snapshot_write.get("error", "Snapshot write failed.")),
			backup_path,
			bool(snapshot_write.get("uncertain", false))
		)
	var snapshot_readback: Dictionary = _read_bytes(target_slot, "verification")
	if (
		not bool(snapshot_readback.get("ok", false))
		or snapshot_readback.get("bytes") != snapshot_bytes
	):
		return _write_failure(
			str(snapshot_readback.get("error", "Snapshot byte verification failed.")),
			backup_path,
			true
		)
	var snapshot_check: Dictionary = snapshot_service.from_json(
		(snapshot_readback["bytes"] as PackedByteArray).get_string_from_utf8(),
		catalog
	)
	if (
		not bool(snapshot_check.get("ok", false))
		or snapshot_check.get("snapshot") != snapshot
	):
		return _write_failure(
			"Written snapshot did not pass content verification: %s"
			% str(snapshot_check.get("error", "normalized content mismatch")),
			backup_path,
			true
		)

	var commit_bytes: PackedByteArray = JSON.stringify(commit, "", true).to_utf8_buffer()
	var commit_write: Dictionary = _write_bytes(commit_name, commit_bytes, "commit")
	if not bool(commit_write.get("ok", false)):
		return _write_failure(
			str(commit_write.get("error", "Commit record write failed.")),
			backup_path,
			bool(commit_write.get("uncertain", false))
		)
	var commit_readback: Dictionary = _read_bytes(commit_name, "reopen")
	if (
		not bool(commit_readback.get("ok", false))
		or commit_readback.get("bytes") != commit_bytes
	):
		return _write_failure(
			str(commit_readback.get("error", "Commit record could not be re-opened and verified.")),
			backup_path,
			true
		)
	var final_snapshot_read: Dictionary = _read_bytes(target_slot, "reopen")
	if not bool(final_snapshot_read.get("ok", false)):
		return _write_failure(
			str(final_snapshot_read.get("error", "Committed snapshot could not be reopened.")),
			backup_path,
			true
		)
	var final_validation: Dictionary = snapshot_service.from_json(
		(final_snapshot_read["bytes"] as PackedByteArray).get_string_from_utf8(),
		catalog
	)
	var final_commit: Dictionary = _parse_commit(
		(commit_readback["bytes"] as PackedByteArray).get_string_from_utf8()
	)
	if (
		not bool(final_validation.get("ok", false))
		or not bool(final_commit.get("ok", false))
		or int(final_commit["commit"].get("generation", -1)) != int(snapshot["generation"])
		or str(final_commit["commit"].get("slot", "")) != target_slot
		or str(final_commit["commit"].get("snapshot_digest", ""))
			!= snapshot_service.snapshot_digest(snapshot)
	):
		return _write_failure("Commit metadata and reopened snapshot did not agree.", backup_path, true)

	last_committed_generation = int(snapshot["generation"])
	_active_slot = target_slot
	_needs_preservation = false
	return {
		"ok": true,
		"status": "saved",
		"generation": last_committed_generation,
		"slot": target_slot,
		"commit_record": commit_name,
		"backup_path": backup_path,
		"uncertain": false,
		"error": ""
	}


func _create_commit(generation: int, slot: String, snapshot_digest: String) -> Dictionary:
	var payload: Dictionary = {
		"format_version": COMMIT_VERSION,
		"generation": generation,
		"slot": slot,
		"snapshot_digest": snapshot_digest
	}
	var commit: Dictionary = payload.duplicate(true)
	var digest: String = _commit_digest(payload)
	if digest.length() != 64:
		return {}
	commit["integrity"] = {
		"algorithm": "sha256",
		"digest": digest
	}
	return commit


func _parse_commit(json_text: String) -> Dictionary:
	var parser: JSON = JSON.new()
	var parse_result: Error = parser.parse(json_text)
	if parse_result != OK:
		return {"ok": false, "error": "Commit record is not valid JSON: %s" % parser.get_error_message()}
	var parsed: Variant = parser.data
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "error": "Commit record is not a JSON object."}
	var source: Dictionary = parsed
	if not _has_exact_keys(
		source,
		["format_version", "generation", "slot", "snapshot_digest", "integrity"]
	):
		return {"ok": false, "error": "Commit record has missing or unexpected fields."}
	if (
		not _is_integer_value(source["format_version"])
		or int(source["format_version"]) != COMMIT_VERSION
		or not _is_integer_value(source["generation"])
		or int(source["generation"]) < 0
		or typeof(source["slot"]) != TYPE_STRING
		or not str(source["slot"]) in ["slot_a.json", "slot_b.json"]
		or typeof(source["snapshot_digest"]) != TYPE_STRING
	):
		return {"ok": false, "error": "Commit record fields are invalid."}
	var integrity_value: Variant = source["integrity"]
	if typeof(integrity_value) != TYPE_DICTIONARY:
		return {"ok": false, "error": "Commit integrity metadata is invalid."}
	var integrity: Dictionary = integrity_value
	if (
		not _has_exact_keys(integrity, ["algorithm", "digest"])
		or integrity.get("algorithm") != "sha256"
		or typeof(integrity.get("digest")) != TYPE_STRING
	):
		return {"ok": false, "error": "Commit integrity metadata is invalid."}
	var payload: Dictionary = {
		"format_version": COMMIT_VERSION,
		"generation": int(source["generation"]),
		"slot": str(source["slot"]),
		"snapshot_digest": str(source["snapshot_digest"])
	}
	var expected_digest: String = _commit_digest(payload)
	if expected_digest.length() != 64:
		return {"ok": false, "error": "Could not calculate commit integrity digest."}
	if str(integrity["digest"]) != expected_digest:
		return {"ok": false, "error": "Commit integrity check failed."}
	var normalized: Dictionary = payload.duplicate(true)
	normalized["integrity"] = {
		"algorithm": "sha256",
		"digest": str(integrity["digest"])
	}
	return {"ok": true, "commit": normalized, "error": ""}


func _commit_digest(payload: Dictionary) -> String:
	var context: HashingContext = HashingContext.new()
	if context.start(HashingContext.HASH_SHA256) != OK:
		return ""
	if context.update(JSON.stringify(payload, "", true).to_utf8_buffer()) != OK:
		return ""
	return context.finish().hex_encode()


func _choose_snapshot_slot(inspection: Dictionary, existing: Array[String]) -> String:
	var latest_commit: Dictionary = _active_commit(inspection)
	if not latest_commit.is_empty():
		return "slot_b.json" if latest_commit.get("slot") == "slot_a.json" else "slot_a.json"
	var has_a: bool = existing.has("slot_a.json")
	var has_b: bool = existing.has("slot_b.json")
	if has_a and not has_b:
		return "slot_b.json"
	if has_b and not has_a:
		return "slot_a.json"
	return "slot_a.json"


func _choose_commit_name(inspection: Dictionary) -> String:
	var latest_commit: Dictionary = _active_commit(inspection)
	if not latest_commit.is_empty():
		return "commit_b.json" if latest_commit.get("_file") == "commit_a.json" else "commit_a.json"
	var existing: Array[String] = _existing_artifacts()
	if existing.has("commit_a.json") and not existing.has("commit_b.json"):
		return "commit_b.json"
	if existing.has("commit_b.json") and not existing.has("commit_a.json"):
		return "commit_a.json"
	return "commit_a.json"


func _active_commit(inspection: Dictionary) -> Dictionary:
	if not _active_slot.is_empty():
		var active: Dictionary = _latest_valid_commit(inspection, _active_slot)
		if not active.is_empty():
			return active
	return _latest_valid_commit(inspection)


func _latest_valid_commit(inspection: Dictionary, slot_filter: String = "") -> Dictionary:
	var candidates: Array[Dictionary] = []
	for name: String in ["commit_a.json", "commit_b.json"]:
		if not bool(storage.call("file_exists", name)):
			continue
		var read_result: Dictionary = _read_bytes(name, "open")
		if not bool(read_result.get("ok", false)):
			continue
		var parsed: Dictionary = _parse_commit(
			(read_result["bytes"] as PackedByteArray).get_string_from_utf8()
		)
		if bool(parsed.get("ok", false)):
			var commit: Dictionary = parsed["commit"]
			if not slot_filter.is_empty() and str(commit["slot"]) != slot_filter:
				continue
			var snapshot_result: Dictionary = _read_bytes(str(commit["slot"]), "open")
			if not bool(snapshot_result.get("ok", false)):
				continue
			var snapshot_validation: Dictionary = snapshot_service.from_json(
				(snapshot_result["bytes"] as PackedByteArray).get_string_from_utf8(),
				catalog
			)
			if (
				not bool(snapshot_validation.get("ok", false))
				or int(snapshot_validation["snapshot"].get("generation", -1))
					!= int(commit.get("generation", -2))
				or _stored_digest(snapshot_validation) != str(commit.get("snapshot_digest", ""))
			):
				continue
			var matched_commit: Dictionary = commit.duplicate(true)
			matched_commit["_file"] = name
			candidates.append(matched_commit)
	if candidates.is_empty():
		return {}
	candidates.sort_custom(
		func(left: Dictionary, right: Dictionary) -> bool:
			return int(left.get("generation", -1)) > int(right.get("generation", -1))
	)
	return candidates[0]


func _check_generation(snapshot: Dictionary, existing: Array[String]) -> String:
	var highest_generation: int = -1
	for slot_name: String in ["slot_a.json", "slot_b.json"]:
		if not existing.has(slot_name):
			continue
		var read_result: Dictionary = _read_bytes(slot_name, "open")
		if not bool(read_result.get("ok", false)):
			return "Could not establish save generation order: %s" % str(read_result.get("error", "read failed"))
		var parsed: Dictionary = snapshot_service.from_json(
			(read_result["bytes"] as PackedByteArray).get_string_from_utf8(),
			catalog
		)
		if not bool(parsed.get("ok", false)):
			continue
		var current: Dictionary = parsed["snapshot"]
		var current_generation: int = int(current.get("generation", -1))
		highest_generation = maxi(highest_generation, current_generation)
		if current_generation == int(snapshot["generation"]):
			if _state_key(current) != _state_key(snapshot):
				return "A different valid player state already uses this generation."
	if int(snapshot["generation"]) < highest_generation:
		return "Snapshot generation would move backward from an existing valid save."
	return ""


func _candidate(slot_name: String, snapshot: Dictionary) -> Dictionary:
	var board: Dictionary = snapshot_service.active_slice(snapshot).get("board", {})
	var progress: Dictionary = snapshot.get("progress", {})
	var cell_count: int = (board.get("cells", []) as Array).size()
	var completed: int = 0
	for milestone: Variant in progress.get("milestone_completion", []):
		if bool(milestone):
			completed += 1
	return {
		"id": slot_name.trim_suffix(".json"),
		"label": "Candidate %s" % slot_name.trim_suffix(".json").to_upper(),
		"summary": "%dx%d, %d %s, %d/3 goals, %s badge"
			% [
				int(board.get("width", 0)),
				int(board.get("height", 0)),
				cell_count,
				"item" if cell_count == 1 else "items",
				completed,
				"earned" if bool(progress.get("badge_awarded", false)) else "no"
			],
		"snapshot": snapshot.duplicate(true)
	}


func _distinct_candidates(candidates: Array[Dictionary]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var state_keys: Dictionary = {}
	for candidate: Dictionary in candidates:
		var key: String = _state_key(candidate.get("snapshot", {}))
		if state_keys.has(key):
			continue
		state_keys[key] = true
		result.append(candidate)
	return result


# Player-visible state only; generation and integrity metadata are excluded.
func _state_key(snapshot: Dictionary) -> String:
	return JSON.stringify({
		"progress": snapshot.get("progress", {}),
		"economy": snapshot.get("economy", {}),
		"world": snapshot.get("world", {}),
		"narratives": snapshot.get("narratives", {}),
		"nursery": snapshot.get("nursery", {}),
		"collections": snapshot.get("collections", {}),
		"hubs": snapshot.get("hubs", {})
	}, "", true)


func _stored_digest(validation: Dictionary) -> String:
	if validation.has("source_digest"):
		return str(validation["source_digest"])
	return snapshot_service.snapshot_digest(validation.get("snapshot", {}))


func _existing_artifacts() -> Array[String]:
	var result: Array[String] = []
	if storage == null:
		return result
	for artifact: String in SAVE_ARTIFACTS:
		if bool(storage.call("file_exists", artifact)):
			result.append(artifact)
	return result


func _check_access() -> Dictionary:
	if storage == null or not storage.has_method("check_access"):
		return {"ok": false, "error": "Storage has no check_access() boundary."}
	var result: Variant = storage.call("check_access")
	if typeof(result) != TYPE_DICTIONARY:
		return {"ok": false, "error": "Storage returned an invalid access result."}
	return result


func _read_bytes(path: String, operation: String) -> Dictionary:
	if storage == null or not storage.has_method("read_bytes"):
		return {"ok": false, "bytes": PackedByteArray(), "error": "Storage has no read_bytes() boundary."}
	var result: Variant = storage.call("read_bytes", path, operation)
	if typeof(result) != TYPE_DICTIONARY:
		return {"ok": false, "bytes": PackedByteArray(), "error": "Storage returned an invalid read result."}
	return result


func _write_bytes(path: String, bytes: PackedByteArray, operation: String) -> Dictionary:
	if storage == null or not storage.has_method("write_bytes"):
		return {"ok": false, "error": "Storage has no write_bytes() boundary.", "uncertain": false}
	var result: Variant = storage.call("write_bytes", path, bytes, operation)
	if typeof(result) != TYPE_DICTIONARY:
		return {"ok": false, "error": "Storage returned an invalid write result.", "uncertain": true}
	return result


func _make_directory(path: String) -> Dictionary:
	if storage == null or not storage.has_method("make_directory"):
		return {"ok": false, "error": "Storage has no make_directory() boundary."}
	var result: Variant = storage.call("make_directory", path)
	if typeof(result) != TYPE_DICTIONARY:
		return {"ok": false, "error": "Storage returned an invalid directory result."}
	return result


func _unique_backup_path() -> String:
	var candidate: String = ""
	for attempt: int in range(32):
		var suffix: String = "%d_%d_%d" % [
			Time.get_unix_time_from_system(),
			Time.get_ticks_usec(),
			randi()
		]
		candidate = "recovery/preserved_%s" % suffix
		if (
			storage.has_method("directory_exists")
			and not bool(storage.call("directory_exists", candidate))
			and not bool(storage.call("file_exists", candidate))
		):
			return candidate
	return ""


func _has_exact_keys(value: Dictionary, expected_keys: Array[String]) -> bool:
	if value.size() != expected_keys.size():
		return false
	for key: String in expected_keys:
		if not value.has(key):
			return false
	return true


func _is_integer_value(value: Variant) -> bool:
	if typeof(value) == TYPE_INT:
		return true
	if typeof(value) != TYPE_FLOAT:
		return false
	var number: float = float(value)
	return is_finite(number) and number == floor(number)


func _result(
	status: String,
	message: String,
	candidates: Array[Dictionary] = [],
	errors: Array[String] = [],
	max_generation: int = -1
) -> Dictionary:
	return {
		"status": status,
		"message": message,
		"candidates": candidates,
		"errors": errors,
		"max_generation": max_generation
	}


func _write_failure(
	message: String,
	backup_path: String = "",
	uncertain: bool = false
) -> Dictionary:
	return {
		"ok": false,
		"status": "error",
		"error": message,
		"backup_path": backup_path,
		"uncertain": uncertain
	}


func _preservation_failure(message: String, backup_path: String = "") -> Dictionary:
	return {
		"ok": false,
		"error": message,
		"backup_path": backup_path
	}


class LocalStorage extends RefCounted:
	var root_path: String = ProjectSettings.globalize_path("user://whimsywild_save")


	func _init() -> void:
		DirAccess.make_dir_recursive_absolute(root_path)


	func file_exists(relative_path: String) -> bool:
		var path: String = _resolve(relative_path)
		return not path.is_empty() and FileAccess.file_exists(path)


	func directory_exists(relative_path: String) -> bool:
		var path: String = root_path if relative_path.is_empty() else _resolve(relative_path)
		return not path.is_empty() and DirAccess.dir_exists_absolute(path)


	func check_access() -> Dictionary:
		var directory: DirAccess = DirAccess.open(root_path)
		if directory == null:
			return {
				"ok": false,
				"error": "Could not access local save storage: %s" % error_string(DirAccess.get_open_error())
			}
		return {"ok": true, "error": ""}


	func make_directory(relative_path: String) -> Dictionary:
		var path: String = _resolve(relative_path)
		if path.is_empty():
			return {"ok": false, "error": "Invalid local save directory path."}
		var result: Error = DirAccess.make_dir_recursive_absolute(path)
		if result != OK and result != ERR_ALREADY_EXISTS:
			return {"ok": false, "error": "Could not create local save directory: %s" % error_string(result)}
		return {"ok": true, "error": ""}


	func read_bytes(relative_path: String, _operation: String = "open") -> Dictionary:
		var path: String = _resolve(relative_path)
		if path.is_empty():
			return {"ok": false, "bytes": PackedByteArray(), "error": "Invalid local save file path."}
		var file: FileAccess = FileAccess.open(path, FileAccess.READ)
		if file == null:
			return {"ok": false, "bytes": PackedByteArray(), "error": "Could not open save artifact: %s" % error_string(FileAccess.get_open_error())}
		var bytes: PackedByteArray = file.get_buffer(file.get_length())
		var read_error: Error = file.get_error()
		file.close()
		if read_error != OK:
			return {"ok": false, "bytes": PackedByteArray(), "error": "Could not read save artifact: %s" % error_string(read_error)}
		return {"ok": true, "bytes": bytes, "error": ""}


	func write_bytes(
		relative_path: String,
		bytes: PackedByteArray,
		_operation: String = "write"
	) -> Dictionary:
		var path: String = _resolve(relative_path)
		if path.is_empty():
			return {"ok": false, "error": "Invalid local save file path.", "uncertain": false}
		var directory_error: Error = DirAccess.make_dir_recursive_absolute(path.get_base_dir())
		if directory_error != OK and directory_error != ERR_ALREADY_EXISTS:
			return {"ok": false, "error": "Could not create save directory: %s" % error_string(directory_error), "uncertain": false}
		var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
		if file == null:
			return {"ok": false, "error": "Could not open save file: %s" % error_string(FileAccess.get_open_error()), "uncertain": false}
		file.store_buffer(bytes)
		var write_error: Error = file.get_error()
		file.flush()
		var flush_error: Error = file.get_error()
		file.close()
		if write_error != OK or flush_error != OK:
			return {"ok": false, "error": "Save write or flush failed.", "uncertain": true}
		return {"ok": true, "error": "", "uncertain": false}


	func remove_file(relative_path: String) -> bool:
		var path: String = _resolve(relative_path)
		if path.is_empty() or not FileAccess.file_exists(path):
			return false
		return DirAccess.remove_absolute(path) == OK


	func _resolve(relative_path: String) -> String:
		var normalized: String = relative_path.replace("\\", "/")
		if normalized.is_empty() or normalized.begins_with("/") or normalized.contains(":"):
			return ""
		for segment: String in normalized.split("/"):
			if segment.is_empty() or segment == "." or segment == "..":
				return ""
		var path: String = root_path.path_join(normalized).simplify_path()
		var prefix: String = root_path.trim_suffix("/") + "/"
		if not path.begins_with(prefix):
			return ""
		return path
