extends RefCounted
class_name SaveSnapshot

const FORMAT_VERSION: int = 1
const BOARD_STATE_SCRIPT = preload("res://scripts/game/board_state.gd")
const PROGRESS_STATE_SCRIPT = preload("res://scripts/game/progress_state.gd")


func create(
	generation: int,
	board_data: Dictionary,
	progress_data: Dictionary,
	catalog: ItemCatalog
) -> Dictionary:
	if generation < 0:
		return _failure("Snapshot generation must be a nonnegative integer.")
	var validated_state: Dictionary = _validate_state(board_data, progress_data, catalog)
	if not bool(validated_state.get("ok", false)):
		return validated_state
	var payload: Dictionary = {
		"format_version": FORMAT_VERSION,
		"generation": generation,
		"board": validated_state["board"],
		"progress": validated_state["progress"]
	}
	var digest: String = _digest(payload)
	if digest.length() != 64:
		return _failure("Could not calculate the snapshot integrity digest.")
	var snapshot: Dictionary = payload.duplicate(true)
	snapshot["integrity"] = {
		"algorithm": "sha256",
		"digest": digest
	}
	return {"ok": true, "snapshot": snapshot, "error": ""}


func validate(snapshot_data: Variant, catalog: ItemCatalog) -> Dictionary:
	if typeof(snapshot_data) != TYPE_DICTIONARY:
		return _failure("Save snapshot must be an object.")
	var source: Dictionary = snapshot_data
	if not _has_exact_keys(
		source,
		["format_version", "generation", "board", "progress", "integrity"]
	):
		return _failure("Save snapshot has missing or unexpected fields.")
	if not _is_integer_value(source["format_version"]) or int(source["format_version"]) != FORMAT_VERSION:
		return _failure("Unsupported save snapshot format version.")
	if not _is_integer_value(source["generation"]) or int(source["generation"]) < 0:
		return _failure("Snapshot generation must be a nonnegative integer.")

	var validated_state: Dictionary = _validate_state(
		source["board"], source["progress"], catalog
	)
	if not bool(validated_state.get("ok", false)):
		return validated_state
	var integrity_value: Variant = source["integrity"]
	if typeof(integrity_value) != TYPE_DICTIONARY:
		return _failure("Snapshot integrity metadata must be an object.")
	var integrity: Dictionary = integrity_value
	if not _has_exact_keys(integrity, ["algorithm", "digest"]):
		return _failure("Snapshot integrity metadata is incomplete or unexpected.")
	if integrity.get("algorithm") != "sha256":
		return _failure("Unsupported snapshot integrity algorithm.")
	if typeof(integrity.get("digest")) != TYPE_STRING:
		return _failure("Snapshot integrity digest must be a string.")

	var payload: Dictionary = {
		"format_version": FORMAT_VERSION,
		"generation": int(source["generation"]),
		"board": validated_state["board"],
		"progress": validated_state["progress"]
	}
	var expected_digest: String = _digest(payload)
	if expected_digest.length() != 64:
		return _failure("Could not calculate the snapshot integrity digest.")
	if str(integrity["digest"]) != expected_digest:
		return _failure("Snapshot integrity check failed.")
	var result: Dictionary = payload.duplicate(true)
	result["integrity"] = {
		"algorithm": "sha256",
		"digest": expected_digest
	}
	return {"ok": true, "snapshot": result, "error": ""}


func from_json(json_text: String, catalog: ItemCatalog) -> Dictionary:
	var parser: JSON = JSON.new()
	var parse_result: Error = parser.parse(json_text)
	if parse_result != OK:
		return _failure("Save snapshot is not valid JSON: %s" % parser.get_error_message())
	return validate(parser.data, catalog)


func to_json(snapshot_data: Dictionary) -> String:
	return JSON.stringify(snapshot_data, "", true)


func snapshot_digest(snapshot_data: Dictionary) -> String:
	var integrity: Variant = snapshot_data.get("integrity", {})
	if typeof(integrity) != TYPE_DICTIONARY:
		return ""
	return str(integrity.get("digest", ""))


func _validate_state(
	board_data: Variant,
	progress_data: Variant,
	catalog: ItemCatalog
) -> Dictionary:
	if catalog == null:
		return _failure("A validated item catalog is required for save snapshots.")
	var board: Variant = BOARD_STATE_SCRIPT.new()
	if not bool(board.call("load_data", board_data, catalog)):
		return _failure("Invalid saved board: %s" % str(board.get("error_message")))
	var progress: Variant = PROGRESS_STATE_SCRIPT.new()
	if not bool(progress.call("load_data", progress_data)):
		return _failure("Invalid saved progress: %s" % str(progress.get("error_message")))
	return {
		"ok": true,
		"board": board.call("to_data"),
		"progress": progress.call("to_data"),
		"error": ""
	}


func _digest(payload: Dictionary) -> String:
	var context: HashingContext = HashingContext.new()
	if context.start(HashingContext.HASH_SHA256) != OK:
		return ""
	if context.update(JSON.stringify(payload, "", true).to_utf8_buffer()) != OK:
		return ""
	return context.finish().hex_encode()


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


func _failure(message: String) -> Dictionary:
	return {"ok": false, "snapshot": {}, "error": message}
