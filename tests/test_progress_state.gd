extends RefCounted

const PROGRESS_SCRIPT_PATH: String = "res://scripts/game/progress_state.gd"


func run() -> Dictionary:
	var failures: Array[String] = []
	var progress_script: Script = null
	if ResourceLoader.exists(PROGRESS_SCRIPT_PATH):
		progress_script = load(PROGRESS_SCRIPT_PATH) as Script

	_test_initial_state(progress_script, failures)
	_test_accepts_valid_ordered_state(progress_script, failures)
	_test_rejects_malformed_states(progress_script, failures)

	return {
		"tests_run": 3,
		"failures": failures
	}


func _test_initial_state(progress_script: Script, failures: Array[String]) -> void:
	var progress: Variant = _new_progress(progress_script, failures, "initial progress")
	if progress == null:
		return
	var serialized: Variant = progress.call("to_data")
	if typeof(serialized) != TYPE_DICTIONARY:
		failures.append("initial progress: expected a serializable state.")
		return
	if serialized.get("milestone_completion") != [false, false, false]:
		failures.append("initial progress: all three milestones must start incomplete.")
	if serialized.get("badge_awarded") != false:
		failures.append("initial progress: the badge must start unawarded.")


func _test_accepts_valid_ordered_state(progress_script: Script, failures: Array[String]) -> void:
	var progress: Variant = _new_progress(progress_script, failures, "valid progress")
	if progress == null:
		return
	var valid_state: Dictionary = {
		"milestone_completion": [true, true, false],
		"badge_awarded": false
	}
	if not bool(progress.call("load_data", valid_state)):
		failures.append("valid progress: rejected an ordered milestone state: %s" % str(progress.get("error_message")))
		return
	var serialized: Dictionary = progress.call("to_data")
	if serialized.get("milestone_completion") != [true, true, false]:
		failures.append("valid progress: milestone flags did not round-trip.")


func _test_rejects_malformed_states(progress_script: Script, failures: Array[String]) -> void:
	var progress: Variant = _new_progress(progress_script, failures, "malformed progress")
	if progress == null:
		return
	var invalid_states: Array[Dictionary] = [
		{
			"milestone_completion": [false, true, false],
			"badge_awarded": false
		},
		{
			"milestone_completion": [false, false],
			"badge_awarded": false
		},
		{
			"milestone_completion": [true, true, true],
			"badge_awarded": false
		},
		{
			"milestone_completion": [true, false, false],
			"badge_awarded": "false"
		}
	]
	for invalid_state: Dictionary in invalid_states:
		if bool(progress.call("load_data", invalid_state)):
			failures.append("malformed progress: accepted invalid milestones or badge data.")
			return
		var error_message: Variant = progress.get("error_message")
		if typeof(error_message) != TYPE_STRING or str(error_message).is_empty():
			failures.append("malformed progress: rejected data without an explicit error.")
			return
		var current_state: Dictionary = progress.call("to_data")
		if current_state.get("milestone_completion") != [false, false, false]:
			failures.append("malformed progress: invalid load partially changed milestone state.")
			return


func _new_progress(progress_script: Script, failures: Array[String], test_name: String) -> Variant:
	if progress_script == null:
		failures.append("%s: ProgressState implementation is not present yet." % test_name)
		return null
	var progress: Variant = progress_script.new()
	if typeof(progress) != TYPE_OBJECT or not progress.has_method("to_data"):
		failures.append("%s: ProgressState must expose to_data()." % test_name)
		return null
	return progress
