extends RefCounted
class_name StateValidation

# Shared checks for the small saved-state containers (story, quests, nursery, collections,
# tray, dimensions). Every container validates the whole value before it changes itself.

const MAX_ID_LENGTH: int = 64
const MAX_ID_COUNT: int = 512
const MAX_COUNTER: int = 1000000000


# Content ids are snake_case: lowercase letters, digits, and underscores, starting with a letter.
static func is_id(value: Variant) -> bool:
	if typeof(value) != TYPE_STRING:
		return false
	var text: String = value
	if text.is_empty() or text.length() > MAX_ID_LENGTH:
		return false
	for index: int in range(text.length()):
		var code: int = text.unicode_at(index)
		var is_lower: bool = code >= 97 and code <= 122
		var is_digit: bool = code >= 48 and code <= 57
		if index == 0 and not is_lower:
			return false
		if not is_lower and not is_digit and code != 95:
			return false
	return true


static func is_integer_value(value: Variant) -> bool:
	if typeof(value) == TYPE_INT:
		return true
	if typeof(value) != TYPE_FLOAT:
		return false
	var number: float = float(value)
	return is_finite(number) and number == floor(number)


static func integer_in_range(value: Variant, minimum: int, maximum: int) -> bool:
	if not is_integer_value(value):
		return false
	var number: float = float(value)
	return number >= float(minimum) and number <= float(maximum)


static func has_exact_keys(value: Dictionary, expected_keys: Array[String]) -> bool:
	if value.size() != expected_keys.size():
		return false
	for key: String in expected_keys:
		if not value.has(key):
			return false
	return true


# Appends the ids of a unique, bounded array to result. Returns an error message, or "".
static func read_id_list(
	value: Variant, field: String, max_count: int, result: Array[String]
) -> String:
	if typeof(value) != TYPE_ARRAY:
		return "%s must be an array." % field
	var entries: Array = value
	if entries.size() > max_count:
		return "%s has more than %d entries." % [field, max_count]
	var seen: Dictionary = {}
	for entry: Variant in entries:
		if not is_id(entry):
			return "%s must contain only snake_case ids." % field
		var id: String = entry
		if seen.has(id):
			return "%s contains '%s' more than once." % [field, id]
		seen[id] = true
		result.append(id)
	return ""
