extends RefCounted
class_name DimensionState

# The dimension bookkeeping of a world: which dimension is active, which are unlocked and
# visited, and the current story chapter. Boards, generators, and orders live in WorldState.

const MAX_DIMENSIONS: int = 32
const EXPECTED_KEYS: Array[String] = [
	"active_dimension_id", "unlocked_dimension_ids", "visited_dimension_ids",
	"current_story_chapter_id"
]

var error_message: String = ""
var _active_dimension_id: String = ""
var _unlocked_dimension_ids: Array[String] = []
var _visited_dimension_ids: Array[String] = []
var _current_story_chapter_id: String = ""

var active_dimension_id: String:
	get:
		return _active_dimension_id

var unlocked_dimension_ids: Array[String]:
	get:
		return _unlocked_dimension_ids.duplicate()

var visited_dimension_ids: Array[String]:
	get:
		return _visited_dimension_ids.duplicate()

# Empty when no chapter is current.
var current_story_chapter_id: String:
	get:
		return _current_story_chapter_id


# Starts with a single unlocked, visited, active dimension.
func initialize(dimension_id: String) -> bool:
	if not StateValidation.is_id(dimension_id):
		return _reject("Dimension id must be a snake_case id.")
	_active_dimension_id = dimension_id
	_unlocked_dimension_ids = [dimension_id]
	_visited_dimension_ids = [dimension_id]
	_current_story_chapter_id = ""
	error_message = ""
	return true


func load_data(raw_state: Variant) -> bool:
	if typeof(raw_state) != TYPE_DICTIONARY:
		return _reject("Dimension state must be an object.")
	var state: Dictionary = raw_state
	if not StateValidation.has_exact_keys(state, EXPECTED_KEYS):
		return _reject("Dimension state has missing or unexpected fields.")
	if not StateValidation.is_id(state["active_dimension_id"]):
		return _reject("active_dimension_id must be a snake_case id.")
	var active_id: String = state["active_dimension_id"]
	var unlocked: Array[String] = []
	var list_error: String = StateValidation.read_id_list(
		state["unlocked_dimension_ids"], "unlocked_dimension_ids", MAX_DIMENSIONS, unlocked
	)
	if not list_error.is_empty():
		return _reject(list_error)
	var visited: Array[String] = []
	list_error = StateValidation.read_id_list(
		state["visited_dimension_ids"], "visited_dimension_ids", MAX_DIMENSIONS, visited
	)
	if not list_error.is_empty():
		return _reject(list_error)
	if not unlocked.has(active_id):
		return _reject("The active dimension '%s' must be unlocked." % active_id)
	for dimension_id: String in visited:
		if not unlocked.has(dimension_id):
			return _reject("Visited dimension '%s' must be unlocked." % dimension_id)
	var chapter_value: Variant = state["current_story_chapter_id"]
	if typeof(chapter_value) != TYPE_STRING or (not str(chapter_value).is_empty() and not StateValidation.is_id(chapter_value)):
		return _reject("current_story_chapter_id must be empty or a snake_case id.")

	_active_dimension_id = active_id
	_unlocked_dimension_ids = unlocked
	_visited_dimension_ids = visited
	_current_story_chapter_id = str(chapter_value)
	error_message = ""
	return true


func is_unlocked(dimension_id: String) -> bool:
	return _unlocked_dimension_ids.has(dimension_id)


func is_visited(dimension_id: String) -> bool:
	return _visited_dimension_ids.has(dimension_id)


# Unlocking is permanent and idempotent.
func unlock(dimension_id: String) -> bool:
	if not StateValidation.is_id(dimension_id):
		return _reject("Dimension id must be a snake_case id.")
	if _unlocked_dimension_ids.has(dimension_id):
		return true
	if _unlocked_dimension_ids.size() >= MAX_DIMENSIONS:
		return _reject("World has more than %d dimensions." % MAX_DIMENSIONS)
	_unlocked_dimension_ids.append(dimension_id)
	error_message = ""
	return true


func mark_visited(dimension_id: String) -> bool:
	if not _unlocked_dimension_ids.has(dimension_id):
		return _reject("Dimension '%s' is locked." % dimension_id)
	if not _visited_dimension_ids.has(dimension_id):
		_visited_dimension_ids.append(dimension_id)
	error_message = ""
	return true


func activate(dimension_id: String) -> bool:
	if not _unlocked_dimension_ids.has(dimension_id):
		return _reject("Dimension '%s' is locked." % dimension_id)
	if not _visited_dimension_ids.has(dimension_id):
		return _reject("Dimension '%s' has not been visited." % dimension_id)
	_active_dimension_id = dimension_id
	error_message = ""
	return true


func set_current_story_chapter(chapter_id: String) -> bool:
	if not chapter_id.is_empty() and not StateValidation.is_id(chapter_id):
		return _reject("current_story_chapter_id must be empty or a snake_case id.")
	_current_story_chapter_id = chapter_id
	error_message = ""
	return true


func to_data() -> Dictionary:
	return {
		"active_dimension_id": _active_dimension_id,
		"unlocked_dimension_ids": _unlocked_dimension_ids.duplicate(),
		"visited_dimension_ids": _visited_dimension_ids.duplicate(),
		"current_story_chapter_id": _current_story_chapter_id
	}


func _reject(message: String) -> bool:
	error_message = message
	return false
