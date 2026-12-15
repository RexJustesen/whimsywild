extends RefCounted
class_name StoryState

const MAX_LINE_INDEX: int = 10000
const EXPECTED_KEYS: Array[String] = [
	"active_scene_id", "active_line_index", "completed_scene_ids", "completed_chapter_ids",
	"seen_character_ids", "pending_trigger_ids"
]

var error_message: String = ""
var _active_scene_id: String = ""
var _active_line_index: int = 0
var _completed_scene_ids: Array[String] = []
var _completed_chapter_ids: Array[String] = []
var _seen_character_ids: Array[String] = []
var _pending_trigger_ids: Array[String] = []

# Empty when no scene is active.
var active_scene_id: String:
	get:
		return _active_scene_id

var active_line_index: int:
	get:
		return _active_line_index

var completed_scene_ids: Array[String]:
	get:
		return _completed_scene_ids.duplicate()

var completed_chapter_ids: Array[String]:
	get:
		return _completed_chapter_ids.duplicate()

var seen_character_ids: Array[String]:
	get:
		return _seen_character_ids.duplicate()

var pending_trigger_ids: Array[String]:
	get:
		return _pending_trigger_ids.duplicate()


func _init() -> void:
	reset()


func reset() -> void:
	_active_scene_id = ""
	_active_line_index = 0
	_completed_scene_ids = []
	_completed_chapter_ids = []
	_seen_character_ids = []
	_pending_trigger_ids = []
	error_message = ""


func load_data(raw_state: Variant) -> bool:
	if typeof(raw_state) != TYPE_DICTIONARY:
		return _reject("Story state must be an object.")
	var state: Dictionary = raw_state
	if not StateValidation.has_exact_keys(state, EXPECTED_KEYS):
		return _reject("Story state has missing or unexpected fields.")
	var scene_value: Variant = state["active_scene_id"]
	if typeof(scene_value) != TYPE_STRING or (not str(scene_value).is_empty() and not StateValidation.is_id(scene_value)):
		return _reject("active_scene_id must be empty or a snake_case id.")
	if not StateValidation.integer_in_range(state["active_line_index"], 0, MAX_LINE_INDEX):
		return _reject("active_line_index must be an integer from 0 to %d." % MAX_LINE_INDEX)
	var line_index: int = int(state["active_line_index"])
	if str(scene_value).is_empty() and line_index != 0:
		return _reject("active_line_index must be 0 when no scene is active.")
	var completed_scenes: Array[String] = []
	var completed_chapters: Array[String] = []
	var seen_characters: Array[String] = []
	var pending_triggers: Array[String] = []
	for entry: Array in [
		["completed_scene_ids", completed_scenes],
		["completed_chapter_ids", completed_chapters],
		["seen_character_ids", seen_characters],
		["pending_trigger_ids", pending_triggers]
	]:
		var field: String = entry[0]
		var list_error: String = StateValidation.read_id_list(
			state[field], field, StateValidation.MAX_ID_COUNT, entry[1]
		)
		if not list_error.is_empty():
			return _reject(list_error)

	_active_scene_id = str(scene_value)
	_active_line_index = line_index
	_completed_scene_ids = completed_scenes
	_completed_chapter_ids = completed_chapters
	_seen_character_ids = seen_characters
	_pending_trigger_ids = pending_triggers
	error_message = ""
	return true


func is_scene_completed(scene_id: String) -> bool:
	return _completed_scene_ids.has(scene_id)


func to_data() -> Dictionary:
	return {
		"active_scene_id": _active_scene_id,
		"active_line_index": _active_line_index,
		"completed_scene_ids": _completed_scene_ids.duplicate(),
		"completed_chapter_ids": _completed_chapter_ids.duplicate(),
		"seen_character_ids": _seen_character_ids.duplicate(),
		"pending_trigger_ids": _pending_trigger_ids.duplicate()
	}


func _reject(message: String) -> bool:
	error_message = message
	return false
