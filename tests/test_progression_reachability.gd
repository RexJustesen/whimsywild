extends RefCounted

# Progression reachability (T112). Fixture models break a cost or prerequisite on purpose: errors
# (cycles, unknown references, content no path can unlock) must be reported separately from
# known-unreachable content (Marks costs the authored supply cannot pay).

const FIXTURES: Script = preload("res://tests/support/content_fixtures.gd")
# Upgrades and dimensions that the current placeholder economy cannot pay for (T112 report).
const KNOWN_UNREACHABLE_UPGRADES: Array[String] = ["grow_the_second_gate", "raise_the_conservatory", "bloom_the_wayroot"]
const KNOWN_UNREACHABLE_DIMENSIONS: Array[String] = ["luminara_deep", "emberwild", "shimmering_expanse", "starfall_gardens"]

var _failures: Array[String] = []
var _tests_run: int = 0


func run() -> Dictionary:
	_test_clean_model_reports_nothing()
	_test_cycle_is_an_error()
	_test_unknown_references_are_errors()
	_test_cost_exceeding_supply_is_known_unreachable()
	_test_marks_pool_is_shared_between_upgrades()
	_test_balance_threshold_beyond_supply_is_known_unreachable()
	_test_real_content_has_no_errors_and_reports_known_gaps()
	_test_breaking_real_content_is_caught()
	_test_fixture_registry_report()
	return {"tests_run": _tests_run, "failures": _failures}


func _expect(condition: bool, message: String) -> void:
	_tests_run += 1
	if not condition:
		_failures.append(message)


func _has_line(lines: Array, fragment: String) -> bool:
	for line: Variant in lines:
		if str(line).contains(fragment):
			return true
	return false


func _upgrade(prerequisites: Array, marks: Dictionary) -> Dictionary:
	return {"prerequisites": prerequisites, "marks": marks}


func _quest(prerequisites: Array, dimension_id: String, currency_id: String, amount: int) -> Dictionary:
	return {"prerequisites": prerequisites, "dimension_id": dimension_id, "currency_id": currency_id, "amount": amount}


# home -> first quest -> gate (3 bronze) -> tower (2 bronze, 1 silver) -> far; supply 6 bronze, 3 silver.
func _model() -> Dictionary:
	return {
		"start_dimension_id": "home",
		"dimensions": {
			"home": [],
			"far": [
				{"type": "installed_upgrade", "target_id": "tower"},
				{"type": "completed_scene", "target_id": "home_finale"}
			]
		},
		"upgrades": {
			"gate": _upgrade([{"type": "completed_quest", "target_id": "first"}], {"bronze_marks": 3}),
			"tower": _upgrade([{"type": "installed_upgrade", "target_id": "gate"}], {"bronze_marks": 2, "silver_marks": 1})
		},
		"quests": {
			"first": _quest([], "home", "bronze_marks", 4),
			"second": _quest([{"type": "completed_quest", "target_id": "first"}], "home", "silver_marks", 2),
			"far_quest": _quest([{"type": "unlocked_dimension", "target_id": "far"}], "far", "silver_marks", 1)
		},
		"chapters": {"home_chapter": []},
		"scenes": {"home_finale": "home_chapter"},
		"orders": [{"id": "order_one", "dimension_id": "home", "currency_id": "bronze_marks", "amount": 2}]
	}


func _test_clean_model_reports_nothing() -> void:
	var report: Dictionary = ProgressionReachability.analyze(_model())
	_expect(report["errors"].is_empty(), "a consistent model has no errors: %s" % str(report["errors"]))
	_expect(report["known_unreachable"].is_empty(), "a consistent model has nothing unreachable: %s" % str(report["known_unreachable"]))
	_expect(
		report["reachable_dimension_ids"] == ["home", "far"] and report["affordable_dimension_ids"] == ["home", "far"],
		"every dimension is reachable from the starting dimension."
	)
	_expect(
		report["supply"]["bronze_marks"] == 6 and report["supply"]["silver_marks"] == 3 and report["cost"]["bronze_marks"] == 5,
		"supply sums orders and quests and cost sums upgrades: %s / %s" % [str(report["supply"]), str(report["cost"])]
	)


func _test_cycle_is_an_error() -> void:
	var model: Dictionary = _model()
	model["upgrades"]["gate"]["prerequisites"] = [{"type": "installed_upgrade", "target_id": "tower"}]
	var report: Dictionary = ProgressionReachability.analyze(model)
	_expect(_has_line(report["errors"], "cycle:") and _has_line(report["errors"], "upgrade:gate"), "reports a nursery upgrade cycle as an error: %s" % str(report["errors"]))
	_expect(_has_line(report["errors"], "Dimension 'far' can never be reached"), "a dimension behind a cycle is an error: %s" % str(report["errors"]))
	_expect(not report["reachable_dimension_ids"].has("far"), "a dimension behind a cycle is not reachable.")

	var dimension_cycle: Dictionary = _model()
	(dimension_cycle["dimensions"]["far"] as Array).append({"type": "unlocked_dimension", "target_id": "home"})
	dimension_cycle["dimensions"]["home"] = [{"type": "unlocked_dimension", "target_id": "far"}]
	var reported: Dictionary = ProgressionReachability.analyze(dimension_cycle)
	_expect(_has_line(reported["errors"], "cycle:"), "reports a dimension prerequisite cycle as an error.")


func _test_unknown_references_are_errors() -> void:
	var cases: Array[Dictionary] = [
		{"owner": "dimension", "id": "far", "record": {"type": "installed_upgrade", "target_id": "ghost"}, "fragment": "unknown upgrade 'ghost'"},
		{"owner": "dimension", "id": "far", "record": {"type": "completed_quest", "target_id": "ghost"}, "fragment": "unknown quest 'ghost'"},
		{"owner": "dimension", "id": "far", "record": {"type": "completed_scene", "target_id": "ghost"}, "fragment": "unknown scene 'ghost'"},
		{"owner": "dimension", "id": "far", "record": {"type": "unlocked_dimension", "target_id": "ghost"}, "fragment": "unknown dimension 'ghost'"},
		{"owner": "upgrade", "id": "gate", "record": {"type": "completed_quest", "target_id": "ghost"}, "fragment": "Nursery upgrade 'gate' prerequisite references unknown quest 'ghost'"},
		{"owner": "quest", "id": "second", "record": {"type": "completed_quest", "target_id": "ghost"}, "fragment": "Quest 'second' prerequisite references unknown quest 'ghost'"}
	]
	for test_case: Dictionary in cases:
		var model: Dictionary = _model()
		var owner_key: String = "%ss" % str(test_case["owner"])
		var owner: Variant = model[owner_key][test_case["id"]]
		if typeof(owner) == TYPE_DICTIONARY:
			(owner as Dictionary)["prerequisites"] = [test_case["record"]]
		else:
			model[owner_key][test_case["id"]] = [test_case["record"]]
		var report: Dictionary = ProgressionReachability.analyze(model)
		_expect(_has_line(report["errors"], str(test_case["fragment"])), "reports '%s' as an error: %s" % [test_case["fragment"], str(report["errors"])])
		_expect(_has_line(report["errors"], "can never be reached"), "content behind a missing target is unreachable: %s" % str(test_case["fragment"]))
		_expect(report["known_unreachable"].is_empty() or not _has_line(report["known_unreachable"], "ghost"), "a missing target is never downgraded to a note.")

	var missing_start: Dictionary = _model()
	missing_start["start_dimension_id"] = "nowhere"
	_expect(_has_line(ProgressionReachability.analyze(missing_start)["errors"], "Starting dimension 'nowhere'"), "reports an undefined starting dimension.")

	var invalid: Dictionary = _model()
	invalid["dimensions"]["far"] = [{"type": "installed_upgrade"}]
	_expect(_has_line(ProgressionReachability.analyze(invalid)["errors"], "invalid prerequisite"), "reports a malformed prerequisite as an error.")


func _test_cost_exceeding_supply_is_known_unreachable() -> void:
	var model: Dictionary = _model()
	model["upgrades"]["gate"]["marks"] = {"bronze_marks": 99}
	var report: Dictionary = ProgressionReachability.analyze(model)
	_expect(report["errors"].is_empty(), "an unaffordable cost is not an authoring error: %s" % str(report["errors"]))
	_expect(_has_line(report["known_unreachable"], "bronze_marks is 6 but nursery upgrades cost 101 in total (short by 95)"), "reports the Marks shortfall: %s" % str(report["known_unreachable"]))
	_expect(_has_line(report["known_unreachable"], "Nursery upgrade 'gate' cannot be reached") and _has_line(report["known_unreachable"], "needs 99 bronze_marks, 6 left"), "names the unaffordable upgrade and its shortage.")
	_expect(_has_line(report["known_unreachable"], "Nursery upgrade 'tower' cannot be reached") and _has_line(report["known_unreachable"], "Dimension 'far' cannot be reached"), "reports upgrades and dimensions behind the unaffordable upgrade.")
	_expect(report["reachable_dimension_ids"].has("far") and not report["affordable_dimension_ids"].has("far"), "the dimension stays structurally reachable but is not affordable.")


func _test_marks_pool_is_shared_between_upgrades() -> void:
	var model: Dictionary = _model()
	model["upgrades"]["gate"]["marks"] = {"bronze_marks": 4}
	model["upgrades"]["tower"]["marks"] = {"bronze_marks": 4}
	var report: Dictionary = ProgressionReachability.analyze(model)
	_expect(report["errors"].is_empty(), "a shared-pool shortfall is not an error.")
	_expect(
		_has_line(report["known_unreachable"], "Nursery upgrade 'tower' cannot be reached") and _has_line(report["known_unreachable"], "needs 4 bronze_marks, 2 left"),
		"two upgrades that are each affordable but not together are reported: %s" % str(report["known_unreachable"])
	)
	_expect(not _has_line(report["known_unreachable"], "Nursery upgrade 'gate'"), "the first upgrade stays reachable.")


func _test_balance_threshold_beyond_supply_is_known_unreachable() -> void:
	var model: Dictionary = _model()
	(model["dimensions"]["far"] as Array).append({"type": "balance_at_least", "currency_id": "gold_marks", "amount": 5})
	var report: Dictionary = ProgressionReachability.analyze(model)
	_expect(report["errors"].is_empty(), "a Marks threshold is never a structural error: %s" % str(report["errors"]))
	_expect(_has_line(report["known_unreachable"], "Dimension 'far' needs a balance of 5 gold_marks but only 0 are authored"), "reports a threshold above the authored supply.")
	_expect(not report["affordable_dimension_ids"].has("far") and report["reachable_dimension_ids"].has("far"), "the threshold blocks only the affordable path.")


func _test_real_content_has_no_errors_and_reports_known_gaps() -> void:
	var registry: ContentRegistry = ContentRegistry.new()
	_expect(registry.load_from_file(), "loads the real content: %s" % registry.error_message)
	var report: Dictionary = registry.reachability_report()
	_expect(report["errors"].is_empty(), "the real content has no progression errors: %s" % str(report["errors"]))
	_expect(report["reachable_dimension_ids"].size() == 6, "every dimension is reachable from verdant_hollow counting all authored content.")
	_expect(
		int(report["supply"]["bronze_marks"]) >= int(report["cost"]["bronze_marks"])
		and not _has_line(report["known_unreachable"], "bronze_marks"),
		"bronze Marks cost is satisfiable from authored orders and quests: %s / %s" % [str(report["supply"]), str(report["cost"])]
	)
	_expect(
		not _has_line(report["known_unreachable"], "silver_marks") and _has_line(report["known_unreachable"], "gold_marks"),
		"the Nursery order chain resolves the silver shortfall while the gold shortfall remains: %s" % str(report["known_unreachable"])
	)
	for upgrade_id: String in registry.nursery.upgrade_ids():
		var reported: bool = _has_line(report["known_unreachable"], "Nursery upgrade '%s' cannot be reached" % upgrade_id)
		_expect(not reported or KNOWN_UNREACHABLE_UPGRADES.has(upgrade_id), "upgrade '%s' is unreachable beyond the known gap." % upgrade_id)
	for dimension_id: String in registry.dimensions.dimension_ids():
		var reported: bool = _has_line(report["known_unreachable"], "Dimension '%s' cannot be reached" % dimension_id)
		_expect(not reported or KNOWN_UNREACHABLE_DIMENSIONS.has(dimension_id), "dimension '%s' is unreachable beyond the known gap." % dimension_id)
	_expect(report["affordable_dimension_ids"].has("cloudmere_isles"), "cloudmere_isles is affordable with the authored Marks.")


func _test_breaking_real_content_is_caught() -> void:
	var registry: ContentRegistry = ContentRegistry.new()
	registry.load_from_file()

	var costly: Dictionary = ProgressionReachability.model_from_registry(registry)
	costly["upgrades"]["wake_the_wayroot_heart"]["marks"] = {"silver_marks": 999}
	var costly_report: Dictionary = ProgressionReachability.analyze(costly)
	_expect(
		_has_line(costly_report["known_unreachable"], "silver_marks") and _has_line(costly_report["known_unreachable"], "Nursery upgrade 'wake_the_wayroot_heart' cannot be reached")
		and not costly_report["affordable_dimension_ids"].has("cloudmere_isles"),
		"a deliberately broken cost makes the first upgrade and every dimension behind it unreachable."
	)

	var cyclic: Dictionary = ProgressionReachability.model_from_registry(registry)
	cyclic["upgrades"]["mend_the_gateway"]["prerequisites"] = [{"type": "installed_upgrade", "target_id": "wake_the_wayroot_heart"}]
	_expect(_has_line(ProgressionReachability.analyze(cyclic)["errors"], "cycle:"), "a deliberately introduced prerequisite cycle is an error.")

	var dangling: Dictionary = ProgressionReachability.model_from_registry(registry)
	dangling["dimensions"]["cloudmere_isles"] = [{"type": "installed_upgrade", "target_id": "no_such_upgrade"}]
	var dangling_report: Dictionary = ProgressionReachability.analyze(dangling)
	_expect(
		_has_line(dangling_report["errors"], "unknown upgrade 'no_such_upgrade'") and not dangling_report["reachable_dimension_ids"].has("cloudmere_isles")
		and not dangling_report["reachable_dimension_ids"].has("luminara_deep"),
		"a deliberately broken prerequisite target is an error and strands the dimensions behind it."
	)


func _test_fixture_registry_report() -> void:
	var registry: ContentRegistry = FIXTURES.loaded_registry()
	var report: Dictionary = registry.reachability_report()
	_expect(report["errors"].is_empty(), "the inline fixture content has no progression errors: %s" % str(report["errors"]))
	_expect(
		_has_line(report["known_unreachable"], "Dimension 'cloudmere_isles' has no authored orders or quests"),
		"a dimension with no orders or quests is reported: %s" % str(report["known_unreachable"])
	)
