extends RefCounted
class_name QuestState

const MAX_OBJECTIVES: int = 16
const EXPECTED_KEYS: Array[String] = [
	"active_quest_ids", "completed_quest_ids", "progress_by_quest_id"
]

var error_message: String = ""
var _active_quest_ids: Array[String] = []
var _completed_quest_ids: Array[String] = []
var _progress_by_quest_id: Dictionary = {}

var active_quest_ids: Array[String]:
	get:
		return _active_quest_ids.duplicate()

var completed_quest_ids: Array[String]:
	get:
		return _completed_quest_ids.duplicate()

var progress_by_quest_id: Dictionary:
	get:
		return _progress_by_quest_id.duplicate(true)


func _init() -> void:
	reset()


func reset() -> void:
	_active_quest_ids = []
	_completed_quest_ids = []
	_progress_by_quest_id = {}
	error_message = ""


func load_data(raw_state: Variant) -> bool:
	if typeof(raw_state) != TYPE_DICTIONARY:
		return _reject("Quest state must be an object.")
	var state: Dictionary = raw_state
	if not StateValidation.has_exact_keys(state, EXPECTED_KEYS):
		return _reject("Quest state has missing or unexpected fields.")
	var active: Array[String] = []
	var list_error: String = StateValidation.read_id_list(
		state["active_quest_ids"], "active_quest_ids", StateValidation.MAX_ID_COUNT, active
	)
	if not list_error.is_empty():
		return _reject(list_error)
	var completed: Array[String] = []
	list_error = StateValidation.read_id_list(
		state["completed_quest_ids"], "completed_quest_ids", StateValidation.MAX_ID_COUNT, completed
	)
	if not list_error.is_empty():
		return _reject(list_error)
	for quest_id: String in active:
		if completed.has(quest_id):
			return _reject("Quest '%s' cannot be both active and completed." % quest_id)
	if typeof(state["progress_by_quest_id"]) != TYPE_DICTIONARY:
		return _reject("progress_by_quest_id must be an object.")
	var raw_progress: Dictionary = state["progress_by_quest_id"]
	var progress: Dictionary = {}
	for quest_key: Variant in raw_progress.keys():
		if not StateValidation.is_id(quest_key) or not active.has(str(quest_key)):
			return _reject("progress_by_quest_id may only describe active quests.")
		var counts_value: Variant = raw_progress[quest_key]
		if typeof(counts_value) != TYPE_ARRAY or (counts_value as Array).size() > MAX_OBJECTIVES:
			return _reject("Progress for '%s' must be an array of at most %d counts." % [quest_key, MAX_OBJECTIVES])
		var counts: Array[int] = []
		for count: Variant in counts_value:
			if not StateValidation.integer_in_range(count, 0, StateValidation.MAX_COUNTER):
				return _reject("Progress for '%s' must contain only nonnegative integers." % quest_key)
			counts.append(int(count))
		progress[str(quest_key)] = counts

	_active_quest_ids = active
	_completed_quest_ids = completed
	_progress_by_quest_id = progress
	error_message = ""
	return true


func is_completed(quest_id: String) -> bool:
	return _completed_quest_ids.has(quest_id)


func to_data() -> Dictionary:
	return {
		"active_quest_ids": _active_quest_ids.duplicate(),
		"completed_quest_ids": _completed_quest_ids.duplicate(),
		"progress_by_quest_id": _progress_by_quest_id.duplicate(true)
	}


func _reject(message: String) -> bool:
	error_message = message
	return false
