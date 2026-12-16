extends RefCounted

func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_round_trip_and_idempotent_seen_state(failures)
	tests_run += 1
	_test_invalid_state_is_rejected(failures)
	return {"tests_run": tests_run, "failures": failures}


func _test_round_trip_and_idempotent_seen_state(failures: Array[String]) -> void:
	var state: HubState = HubState.new()
	if not state.load_data({"seen_introduction_ids": ["first_launch_hub"]}):
		failures.append("hub state: valid introduction list rejected: " + state.error_message)
		return
	state.mark_seen("first_marks_earned")
	state.mark_seen("first_launch_hub")
	if state.to_data() != {
		"seen_introduction_ids": ["first_launch_hub", "first_marks_earned"]
	}:
		failures.append("hub state: seen introductions must retain first-seen order and stay unique.")


func _test_invalid_state_is_rejected(failures: Array[String]) -> void:
	var invalid: Array[Dictionary] = [
		{},
		{"seen_introduction_ids": ["Bad-ID"]},
		{"seen_introduction_ids": ["first_launch_hub", "first_launch_hub"]},
		{"seen_introduction_ids": [] , "unexpected": true}
	]
	for data: Dictionary in invalid:
		var state: HubState = HubState.new()
		if state.load_data(data) or state.error_message.is_empty():
			failures.append("hub state: invalid exact-key or ID-list payload was accepted.")
	var too_many: Array[String] = []
	for index: int in range(HubState.MAX_INTRODUCTIONS + 1):
		too_many.append("introduction_%d" % index)
	var state: HubState = HubState.new()
	if state.load_data({"seen_introduction_ids": too_many}):
		failures.append("hub state: more than 64 seen introductions were accepted.")
