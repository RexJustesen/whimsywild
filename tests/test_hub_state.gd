extends RefCounted

func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_round_trip_and_idempotent_seen_state(failures)
	tests_run += 1
	_test_invalid_state_is_rejected(failures)
	tests_run += 1
	_test_seen_limit_is_atomic(failures)
	tests_run += 1
	_test_pending_queue_and_acknowledgement(failures)
	return {"tests_run": tests_run, "failures": failures}


func _test_round_trip_and_idempotent_seen_state(failures: Array[String]) -> void:
	var state: HubState = HubState.new()
	if not state.load_data({"seen_introduction_ids": ["first_launch_hub"], "pending_introduction_ids": []}):
		failures.append("hub state: valid introduction list rejected: " + state.error_message)
		return
	state.mark_seen("first_marks_earned")
	state.mark_seen("first_launch_hub")
	if state.to_data() != {
		"seen_introduction_ids": ["first_launch_hub", "first_marks_earned"], "pending_introduction_ids": []
	}:
		failures.append("hub state: seen introductions must retain first-seen order and stay unique.")


func _test_invalid_state_is_rejected(failures: Array[String]) -> void:
	var invalid: Array[Dictionary] = [
		{},
		{"seen_introduction_ids": ["Bad-ID"], "pending_introduction_ids": []},
		{"seen_introduction_ids": ["first_launch_hub", "first_launch_hub"], "pending_introduction_ids": []},
		{"seen_introduction_ids": [], "pending_introduction_ids": [], "unexpected": true},
		{"seen_introduction_ids": ["welcome"], "pending_introduction_ids": ["welcome"]},
		{"seen_introduction_ids": [], "pending_introduction_ids": ["welcome", "welcome"]}
	]
	for data: Dictionary in invalid:
		var state: HubState = HubState.new()
		if state.load_data(data) or state.error_message.is_empty():
			failures.append("hub state: invalid exact-key or ID-list payload was accepted.")
	var too_many: Array[String] = []
	for index: int in range(HubState.MAX_INTRODUCTIONS + 1):
		too_many.append("introduction_%d" % index)
	var state: HubState = HubState.new()
	if state.load_data({"seen_introduction_ids": too_many, "pending_introduction_ids": []}):
		failures.append("hub state: more than 64 seen introductions were accepted.")


func _test_seen_limit_is_atomic(failures: Array[String]) -> void:
	var seen: Array[String] = []
	for index: int in range(HubState.MAX_INTRODUCTIONS):
		seen.append("introduction_%d" % index)
	var state: HubState = HubState.new()
	if not state.load_data({"seen_introduction_ids": seen, "pending_introduction_ids": []}):
		failures.append("hub state: a full seen-introduction list was rejected.")
		return
	if not state.mark_seen(seen[0]) or state.mark_seen("one_more") \
			or state.error_message.is_empty() or state.seen_introduction_ids != seen:
		failures.append("hub state: exceeding the seen-introduction limit must fail without mutation.")


func _test_pending_queue_and_acknowledgement(failures: Array[String]) -> void:
	var state: HubState = HubState.new()
	if not state.queue_introduction("first") or not state.queue_introduction("second") \
			or not state.queue_introduction("first") or not state.mark_seen("first"):
		failures.append("hub state: valid pending or acknowledgement operation failed")
		return
	var expected: Dictionary = {
		"seen_introduction_ids": ["first"], "pending_introduction_ids": ["second"]
	}
	var restored: HubState = HubState.new()
	if state.to_data() != expected or not restored.load_data(expected) or restored.to_data() != expected:
		failures.append("hub state: pending order and acknowledgement must survive a round trip")
	var full: Array[String] = []
	for index: int in range(HubState.MAX_INTRODUCTIONS - 1):
		full.append("introduction_%d" % index)
	if not state.load_data({"seen_introduction_ids": full, "pending_introduction_ids": ["second"]}):
		failures.append("hub state: a full combined queue was rejected")
		return
	var before: Dictionary = state.to_data()
	if state.queue_introduction("overflow") or state.to_data() != before \
			or not state.mark_seen("second") or not state.pending_introduction_ids.is_empty():
		failures.append("hub state: combined limit or full-queue acknowledgement is not atomic")
