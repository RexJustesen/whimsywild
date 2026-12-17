extends RefCounted

func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_valid_introductions_preserve_trigger_order(failures)
	tests_run += 1
	_test_invalid_introductions_are_rejected(failures)
	return {"tests_run": tests_run, "failures": failures}


func _test_valid_introductions_preserve_trigger_order(failures: Array[String]) -> void:
	var catalog: IntroductionCatalog = IntroductionCatalog.new()
	if not catalog.load_definitions([
		{"id": "first_marks_earned", "trigger": "first_marks_earned", "title": "Marks", "text": "Orders and quests earn Marks."},
		{"id": "first_launch_hub", "trigger": "first_launch_hub", "title": "Welcome", "text": "This Nursery is yours."}
	]):
		failures.append("introductions: valid entries rejected: " + catalog.error_message)
		return
	var by_trigger: Array[Dictionary] = catalog.by_trigger("first_launch_hub")
	if by_trigger.size() != 1 or by_trigger[0].get("id") != "first_launch_hub":
		failures.append("introductions: trigger lookup returned the wrong entries.")


func _test_invalid_introductions_are_rejected(failures: Array[String]) -> void:
	var valid: Dictionary = {
		"id": "first_launch_hub", "trigger": "first_launch_hub",
		"title": "Welcome", "text": "This Nursery is yours."
	}
	var cases: Array[Dictionary] = [
		{"field": "id", "value": "Bad-ID"},
		{"field": "trigger", "value": "unknown_trigger"},
		{"field": "title", "value": ""},
		{"field": "title", "value": "x".repeat(41)},
		{"field": "text", "value": ""},
		{"field": "text", "value": "x".repeat(161)}
	]
	for test_case: Dictionary in cases:
		var definition: Dictionary = valid.duplicate(true)
		definition[str(test_case["field"])] = test_case["value"]
		_expect_rejected([definition], "introductions: invalid '%s' was accepted." % test_case["field"], failures)
	var duplicate: Dictionary = valid.duplicate(true)
	_expect_rejected([valid, duplicate], "introductions: duplicate ID was accepted.", failures)
	var extra_field: Dictionary = valid.duplicate(true)
	extra_field["unexpected"] = true
	_expect_rejected([extra_field], "introductions: unsupported field was accepted.", failures)
	var too_many: Array[Dictionary] = []
	for index: int in range(HubState.MAX_INTRODUCTIONS + 1):
		var definition: Dictionary = valid.duplicate(true)
		definition["id"] = "tip_%d" % index
		too_many.append(definition)
	_expect_rejected(too_many, "introductions: more than 64 definitions were accepted.", failures)


func _expect_rejected(definitions: Array, message: String, failures: Array[String]) -> void:
	var catalog: IntroductionCatalog = IntroductionCatalog.new()
	if catalog.load_definitions(definitions) or catalog.error_message.is_empty():
		failures.append(message)
