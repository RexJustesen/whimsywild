extends RefCounted
class_name ProgressState

const MILESTONE_COUNT: int = 3

var error_message: String = ""
var _milestone_completion: Array[bool] = [false, false, false]
var _badge_awarded: bool = false

var milestone_completion: Array[bool]:
	get:
		return _milestone_completion.duplicate()

var badge_awarded: bool:
	get:
		return _badge_awarded


func load_data(progress_data: Variant) -> bool:
	if typeof(progress_data) != TYPE_DICTIONARY:
		return _reject("Progress state must be an object.")
	var state: Dictionary = progress_data
	if not state.has("milestone_completion") or not state.has("badge_awarded"):
		return _reject("Progress state requires milestone_completion and badge_awarded.")

	var milestones_value: Variant = state["milestone_completion"]
	if typeof(milestones_value) != TYPE_ARRAY:
		return _reject("milestone_completion must be an array of three booleans.")
	var milestones: Array = milestones_value
	if milestones.size() != MILESTONE_COUNT:
		return _reject("milestone_completion must contain exactly three flags.")

	var candidate_milestones: Array[bool] = []
	for index: int in range(MILESTONE_COUNT):
		var milestone_value: Variant = milestones[index]
		if typeof(milestone_value) != TYPE_BOOL:
			return _reject("Milestone flag %d must be a boolean." % index)
		candidate_milestones.append(bool(milestone_value))
		if index > 0 and candidate_milestones[index] and not candidate_milestones[index - 1]:
			return _reject("Milestones must be completed in order.")

	var badge_value: Variant = state["badge_awarded"]
	if typeof(badge_value) != TYPE_BOOL:
		return _reject("badge_awarded must be a boolean.")
	var badge: bool = bool(badge_value)
	if badge != candidate_milestones[MILESTONE_COUNT - 1]:
		return _reject("The completion badge must match the final milestone.")

	_milestone_completion = candidate_milestones
	_badge_awarded = badge
	error_message = ""
	return true


func is_milestone_complete(index: int) -> bool:
	if index < 0 or index >= MILESTONE_COUNT:
		return false
	return _milestone_completion[index]


func to_data() -> Dictionary:
	return {
		"milestone_completion": _milestone_completion.duplicate(),
		"badge_awarded": _badge_awarded
	}


func _reject(message: String) -> bool:
	error_message = message
	return false
