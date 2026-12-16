extends RefCounted

func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_goal_progression_and_progress_text(failures)
	tests_run += 1
	_test_goal_validation(failures)
	return {"tests_run": tests_run, "failures": failures}


func _goal(id: String, order: int, completion: Dictionary) -> Dictionary:
	return {
		"id": id, "hub_id": "nursery", "order": order,
		"title": "Goal %d" % order, "description": "Complete goal %d." % order,
		"completed_when": completion, "reward_text": "A restored Nursery."
	}


func _test_goal_progression_and_progress_text(failures: Array[String]) -> void:
	var first: Dictionary = _goal("earn_marks", 1, {
		"type": "balance_at_least", "currency_id": "bronze_marks", "amount": 4
	})
	first["highlight_area_id"] = "courtyard"
	var second: Dictionary = _goal("complete_order", 2, {
		"type": "completed_order", "target_id": "nursery_first_request"
	})
	second["reveal_when"] = [{
		"type": "balance_at_least", "currency_id": "bronze_marks", "amount": 4
	}]
	var catalog: GoalCatalog = GoalCatalog.new()
	if not catalog.load_definitions([second, first]):
		failures.append("goals: valid ordered goals rejected: " + catalog.error_message)
		return
	var state: Dictionary = _world_progress_state(2, [])
	var current: Dictionary = catalog.current_goal("nursery", state)
	if current.get("id") != "earn_marks" \
			or catalog.progress_text(current, state) != "2 / 4 Bronze Marks":
		failures.append("goals: current goal or balance progress text is incorrect.")
	state["balances"]["bronze_marks"] = 4
	current = catalog.current_goal("nursery", state)
	if current.get("id") != "complete_order" \
			or catalog.progress_text(current, state) != "Complete the requested order":
		failures.append("goals: reveal order or completed-order progress text is incorrect.")
	state["orders_by_hub"]["nursery"]["completed_order_ids"] = ["nursery_first_request"]
	if not catalog.current_goal("nursery", state).is_empty():
		failures.append("goals: completed goal list should have no current goal.")


func _test_goal_validation(failures: Array[String]) -> void:
	var valid: Dictionary = _goal("earn_marks", 1, {"type": "installed_upgrade", "target_id": "courtyard_upgrade"})
	var cases: Array[Dictionary] = [
		{"field": "id", "value": "Bad-ID"},
		{"field": "hub_id", "value": ""},
		{"field": "order", "value": 0},
		{"field": "order", "value": 1.5},
		{"field": "title", "value": ""},
		{"field": "title", "value": "x".repeat(61)},
		{"field": "description", "value": ""},
		{"field": "description", "value": "x".repeat(141)},
		{"field": "reward_text", "value": ""},
		{"field": "reward_text", "value": "x".repeat(101)},
		{"field": "reveal_when", "value": [{"type": "unknown"}]},
		{"field": "completed_when", "value": {"type": "unknown"}},
		{"field": "highlight_area_id", "value": "Bad-ID"},
		{"field": "offer_scene_id", "value": "Bad-ID"}
	]
	for test_case: Dictionary in cases:
		var definition: Dictionary = valid.duplicate(true)
		definition[str(test_case["field"])] = test_case["value"]
		_expect_rejected([definition], "goals: invalid '%s' was accepted." % test_case["field"], failures)
	var duplicate_order: Dictionary = valid.duplicate(true)
	duplicate_order["id"] = "second_goal"
	_expect_rejected(
		[valid, duplicate_order], "goals: duplicate order in one hub was accepted.", failures
	)
	var unsupported: Dictionary = valid.duplicate(true)
	unsupported["unexpected"] = true
	_expect_rejected([unsupported], "goals: unsupported field was accepted.", failures)


func _world_progress_state(bronze_marks: int, completed_orders: Array) -> Dictionary:
	return {
		"story": {"completed_scene_ids": []},
		"quests": {"completed_quest_ids": []},
		"nursery": {"installed_upgrade_ids": []},
		"collections": {},
		"balances": {"bronze_marks": bronze_marks},
		"milestone_completion": [],
		"unlocked_dimension_ids": [],
		"orders_by_hub": {"nursery": {"completed_order_ids": completed_orders}}
	}


func _expect_rejected(definitions: Array, message: String, failures: Array[String]) -> void:
	var catalog: GoalCatalog = GoalCatalog.new()
	if catalog.load_definitions(definitions) or catalog.error_message.is_empty():
		failures.append(message)
