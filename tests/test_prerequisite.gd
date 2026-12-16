extends RefCounted

var _failures: Array[String] = []
var _tests_run: int = 0


func run() -> Dictionary:
	_test_each_type_passes_and_fails()
	_test_validation_matches_the_schema()
	_test_evaluation_is_pure_and_defensive()
	_test_all_prerequisites_must_hold()
	_test_cycle_detection()
	_test_normalization_and_targets()
	return {"tests_run": _tests_run, "failures": _failures}


func _expect(condition: bool, message: String) -> void:
	_tests_run += 1
	if not condition:
		_failures.append(message)


func _state() -> Dictionary:
	return {
		"completed_quest_ids": ["first_bloom_quest"],
		"completed_scene_ids": ["verdant_arrival_one"],
		"completed_order_ids": ["nursery_first_request"],
		"installed_upgrade_ids": ["greenhouse_bench"],
		"unlocked_dimension_ids": ["verdant_hollow"],
		"balances": {"bronze_marks": 5, "silver_marks": 0, "gold_marks": 2},
		"milestone_completion": [true, false, false]
	}


func _test_each_type_passes_and_fails() -> void:
	var state: Dictionary = _state()
	var passing: Array[Dictionary] = [
		{"type": "completed_quest", "target_id": "first_bloom_quest"},
		{"type": "completed_scene", "target_id": "verdant_arrival_one"},
		{"type": "completed_order", "target_id": "nursery_first_request"},
		{"type": "installed_upgrade", "target_id": "greenhouse_bench"},
		{"type": "unlocked_dimension", "target_id": "verdant_hollow"},
		{"type": "balance_at_least", "currency_id": "bronze_marks", "amount": 5},
		{"type": "balance_at_least", "currency_id": "bronze_marks", "amount": 1},
		{"type": "milestone_complete", "index": 0}
	]
	for record: Dictionary in passing:
		_expect(Prerequisite.evaluate(record, state), "holds: %s" % str(record))
	var failing: Array[Dictionary] = [
		{"type": "completed_quest", "target_id": "other_quest"},
		{"type": "completed_scene", "target_id": "verdant_arrival_two"},
		{"type": "completed_order", "target_id": "unknown_order"},
		{"type": "installed_upgrade", "target_id": "other_upgrade"},
		{"type": "unlocked_dimension", "target_id": "cloudmere_isles"},
		{"type": "balance_at_least", "currency_id": "bronze_marks", "amount": 6},
		{"type": "balance_at_least", "currency_id": "silver_marks", "amount": 1},
		{"type": "milestone_complete", "index": 1},
		{"type": "milestone_complete", "index": 2}
	]
	for record: Dictionary in failing:
		_expect(not Prerequisite.evaluate(record, state), "does not hold: %s" % str(record))
	var fractional: Dictionary = {"type": "balance_at_least", "currency_id": "gold_marks", "amount": 2.0}
	_expect(Prerequisite.evaluate(fractional, state), "accepts whole-number floats from JSON.")


func _test_validation_matches_the_schema() -> void:
	var valid: Array[Dictionary] = [
		{"type": "completed_quest", "target_id": "q"},
		{"type": "completed_order", "target_id": "order_id"},
		{"type": "balance_at_least", "currency_id": "gold_marks", "amount": 1},
		{"type": "milestone_complete", "index": 2}
	]
	for record: Dictionary in valid:
		_expect(Prerequisite.validate(record).is_empty(), "valid: %s" % str(record))
	var invalid: Array[Dictionary] = [
		{},
		{"type": "time_spent", "target_id": "q"},
		{"type": "completed_quest"},
		{"type": "completed_quest", "target_id": "Bad Id"},
		{"type": "completed_scene", "target_id": ""},
		{"type": "installed_upgrade", "target_id": 4},
		{"type": "unlocked_dimension", "target_id": "q", "extra": true},
		{"type": "balance_at_least", "currency_id": "bronze_marks"},
		{"type": "balance_at_least", "amount": 3},
		{"type": "balance_at_least", "currency_id": "copper_marks", "amount": 3},
		{"type": "balance_at_least", "currency_id": "bronze_marks", "amount": 0},
		{"type": "balance_at_least", "currency_id": "bronze_marks", "amount": 1.5},
		{"type": "milestone_complete"},
		{"type": "milestone_complete", "index": 3},
		{"type": "milestone_complete", "index": -1}
	]
	for record: Dictionary in invalid:
		_expect(not Prerequisite.validate(record).is_empty(), "invalid: %s" % str(record))
	_expect(not Prerequisite.validate("completed_quest").is_empty(), "rejects a non-object prerequisite.")
	_expect(Prerequisite.validate_list([]).is_empty(), "accepts an empty prerequisite list.")
	_expect(Prerequisite.validate_list(valid).is_empty(), "accepts a list of valid prerequisites.")
	_expect(Prerequisite.validate_list([{"type": "completed_quest", "target_id": "q"}, 5]).contains("object"), "rejects a list with a non-object entry.")
	_expect(not Prerequisite.validate_list({}).is_empty(), "rejects a non-array list.")


func _test_evaluation_is_pure_and_defensive() -> void:
	var state: Dictionary = _state()
	var before: Dictionary = state.duplicate(true)
	Prerequisite.evaluate({"type": "completed_quest", "target_id": "first_bloom_quest"}, state)
	_expect(state == before, "evaluation does not modify the snapshot.")
	_expect(not Prerequisite.evaluate({"type": "completed_quest", "target_id": "first_bloom_quest"}, {}), "an empty snapshot satisfies nothing.")
	_expect(not Prerequisite.evaluate({"type": "unknown"}, state), "an invalid record never holds.")
	var damaged: Dictionary = {"completed_quest_ids": "first_bloom_quest", "balances": [], "milestone_completion": "yes"}
	_expect(not Prerequisite.evaluate({"type": "completed_quest", "target_id": "first_bloom_quest"}, damaged), "ignores a malformed ID list.")
	_expect(not Prerequisite.evaluate({"type": "balance_at_least", "currency_id": "bronze_marks", "amount": 1}, damaged), "ignores malformed balances.")
	_expect(not Prerequisite.evaluate({"type": "milestone_complete", "index": 0}, damaged), "ignores malformed milestones.")


func _test_all_prerequisites_must_hold() -> void:
	var state: Dictionary = _state()
	_expect(Prerequisite.evaluate_all([], state), "an empty list always holds.")
	_expect(Prerequisite.evaluate_all([
		{"type": "completed_quest", "target_id": "first_bloom_quest"},
		{"type": "milestone_complete", "index": 0}
	], state), "holds when every prerequisite holds.")
	_expect(not Prerequisite.evaluate_all([
		{"type": "completed_quest", "target_id": "first_bloom_quest"},
		{"type": "milestone_complete", "index": 1}
	], state), "fails when any prerequisite fails.")
	_expect(not Prerequisite.evaluate_all("nope", state), "a non-array list does not hold.")


func _test_cycle_detection() -> void:
	_expect(Prerequisite.find_cycle({}).is_empty(), "an empty graph is acyclic.")
	var chain: Dictionary = {"a": ["b"], "b": ["c"], "c": []}
	_expect(Prerequisite.find_cycle(chain).is_empty(), "a chain is acyclic.")
	var diamond: Dictionary = {"a": ["b", "c"], "b": ["d"], "c": ["d"], "d": []}
	_expect(Prerequisite.find_cycle(diamond).is_empty(), "a diamond is acyclic.")
	var dangling: Dictionary = {"a": ["not_a_node"]}
	_expect(Prerequisite.find_cycle(dangling).is_empty(), "edges to unlisted nodes are not cycles.")
	var loop: Dictionary = {"a": ["b"], "b": ["c"], "c": ["a"]}
	_expect(Prerequisite.find_cycle(loop) == ["a", "b", "c", "a"], "reports the cycle path: %s" % str(Prerequisite.find_cycle(loop)))
	var self_loop: Dictionary = {"a": ["a"]}
	_expect(Prerequisite.find_cycle(self_loop) == ["a", "a"], "rejects a node that depends on itself.")
	var tail: Dictionary = {"start": ["x"], "x": ["y"], "y": ["x"]}
	_expect(Prerequisite.find_cycle(tail) == ["x", "y", "x"], "reports only the looping nodes.")


func _test_normalization_and_targets() -> void:
	var normalized: Dictionary = Prerequisite.normalized({"type": "balance_at_least", "currency_id": "bronze_marks", "amount": 3.0})
	_expect(typeof(normalized["amount"]) == TYPE_INT, "normalizes amount to an integer.")
	_expect(typeof(Prerequisite.normalized({"type": "milestone_complete", "index": 1.0})["index"]) == TYPE_INT, "normalizes index to an integer.")
	_expect(Prerequisite.target_of({"type": "completed_quest", "target_id": "q"}) == {"type": "completed_quest", "id": "q"}, "reports the referenced target.")
	_expect(Prerequisite.target_of({"type": "milestone_complete", "index": 0}).is_empty(), "types without a target report none.")
