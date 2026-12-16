extends RefCounted
class_name HubState

const EXPECTED_KEYS: Array[String] = ["seen_introduction_ids"]
const MAX_INTRODUCTIONS: int = 64
var error_message: String = ""
var _seen: Array[String] = []

var seen_introduction_ids: Array[String]:
	get: return _seen.duplicate()

func load_data(raw: Variant) -> bool:
	if typeof(raw) != TYPE_DICTIONARY: return _reject("Hub state must be an object.")
	var state: Dictionary = raw
	if not StateValidation.has_exact_keys(state, EXPECTED_KEYS): return _reject("Hub state has missing or unexpected fields.")
	var seen: Array[String] = []
	var problem: String = StateValidation.read_id_list(state["seen_introduction_ids"], "seen_introduction_ids", MAX_INTRODUCTIONS, seen)
	if not problem.is_empty(): return _reject(problem)
	_seen = seen; error_message = ""; return true

func mark_seen(id: String) -> bool:
	if not StateValidation.is_id(id): return _reject("Introduction id must be snake_case.")
	if not _seen.has(id): _seen.append(id)
	error_message = ""; return true
func reset() -> void: _seen.clear(); error_message = ""
func to_data() -> Dictionary: return {"seen_introduction_ids": _seen.duplicate()}
func _reject(message: String) -> bool: error_message = message; return false
