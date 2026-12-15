extends RefCounted

const FIXTURES: Script = preload("res://tests/support/content_fixtures.gd")

var _failures: Array[String] = []
var _tests_run: int = 0


func run() -> Dictionary:
	_test_smoke_fixture_dimensions_load()
	_test_accepts_valid_and_empty()
	_test_rejects_duplicates_bad_ids_and_unknown_references()
	_test_rejects_invalid_fields()
	_test_unlock_graph_rules()
	_test_unlock_prerequisites_are_validated()
	_test_getters_return_copies()
	return {"tests_run": _tests_run, "failures": _failures}


func _expect(condition: bool, message: String) -> void:
	_tests_run += 1
	if not condition:
		_failures.append(message)


func _expect_rejected(raw: Array, fragment: String, test_name: String) -> void:
	var catalog: DimensionCatalog = DimensionCatalog.new()
	var loaded: bool = catalog.load_definitions(raw)
	_expect(not loaded and catalog.error_message.contains(fragment), "%s: expected an error naming '%s' but got '%s'." % [
		test_name, fragment, catalog.error_message
	])


func _test_smoke_fixture_dimensions_load() -> void:
	var catalog: DimensionCatalog = DimensionCatalog.new()
	_expect(catalog.load_definitions(FIXTURES.dimensions()), "loads fixture dimensions: %s" % catalog.error_message)
	_expect(catalog.starting_dimension_id() == "verdant_hollow", "the dimension without prerequisites is the starting dimension.")


func _test_accepts_valid_and_empty() -> void:
	var catalog: DimensionCatalog = DimensionCatalog.new()
	_expect(catalog.load_definitions([FIXTURES.dimensions()[0]]), "accepts one minimal dimension: %s" % catalog.error_message)
	_expect(catalog.get_definition("verdant_hollow")["board_width"] == 5, "stores board_width as an integer.")
	_expect(catalog.load_definitions([]) and catalog.dimension_ids().is_empty(), "accepts an empty dimension list.")
	_expect(catalog.starting_dimension_id().is_empty(), "an empty catalog has no starting dimension.")
	_expect(not catalog.load_definitions({}), "rejects a non-array root.")
	_expect(not catalog.load_from_file("res://data/missing_dimensions.json"), "rejects a missing file.")
	_expect(catalog.load_from_file(), "loads the scaffold data/dimensions.json: %s" % catalog.error_message)


func _test_rejects_duplicates_bad_ids_and_unknown_references() -> void:
	var duplicate: Array = FIXTURES.dimensions()
	duplicate.append(duplicate[0].duplicate(true))
	_expect_rejected(duplicate, "verdant_hollow", "rejects duplicate IDs")
	for bad_id: Variant in ["Verdant Hollow", "verdant-hollow", "", "9lives", 3, null]:
		var bad: Array = FIXTURES.dimensions()
		bad[0]["id"] = bad_id
		_expect_rejected(bad, "snake_case", "rejects the ID %s" % str(bad_id))
	var unknown: Array = FIXTURES.dimensions()
	unknown[1]["unlock"]["prerequisites"] = [{"type": "unlocked_dimension", "target_id": "ghost_dimension"}]
	_expect_rejected(unknown, "ghost_dimension", "rejects an unknown dimension reference")
	var bad_list: Array = FIXTURES.dimensions()
	bad_list[0]["character_ids"] = ["Wren"]
	_expect_rejected(bad_list, "character_ids", "rejects a malformed ID list")


func _test_rejects_invalid_fields() -> void:
	var cases: Array[Dictionary] = [
		{"key": "status", "value": "retired", "fragment": "status"},
		{"key": "board_width", "value": 2, "fragment": "board_width"},
		{"key": "board_width", "value": 7, "fragment": "board_width"},
		{"key": "board_height", "value": 8, "fragment": "board_height"},
		{"key": "board_height", "value": 4.5, "fragment": "board_height"},
		{"key": "display_name", "value": " ", "fragment": "display_name"},
		{"key": "environment_asset_id", "value": "Bad Asset", "fragment": "environment_asset_id"},
		{"key": "palette", "value": [1], "fragment": "palette"},
		{"key": "subtitle", "value": 4, "fragment": "subtitle"},
		{"key": "unlock", "value": {"prerequisites": [], "extra": 1}, "fragment": "unlock"}
	]
	for case: Dictionary in cases:
		var raw: Array = FIXTURES.dimensions()
		raw[0][case["key"]] = case["value"]
		_expect_rejected(raw, str(case["fragment"]), "rejects invalid %s" % case["key"])
	var missing: Array = FIXTURES.dimensions()
	missing[0].erase("board_height")
	_expect_rejected(missing, "board_height", "rejects a missing required field")
	_expect_rejected([7], "must be an object", "rejects a non-object entry")


func _test_unlock_graph_rules() -> void:
	var cycle: Array = FIXTURES.dimensions()
	cycle[0]["unlock"]["prerequisites"] = [{"type": "unlocked_dimension", "target_id": "cloudmere_isles"}]
	cycle[1]["unlock"]["prerequisites"] = [{"type": "unlocked_dimension", "target_id": "verdant_hollow"}]
	_expect_rejected(cycle, "cycle", "rejects a cyclic unlock graph")
	var self_unlock: Array = FIXTURES.dimensions()
	self_unlock[1]["unlock"]["prerequisites"] = [{"type": "unlocked_dimension", "target_id": "cloudmere_isles"}]
	_expect_rejected(self_unlock, "cycle", "rejects a dimension that unlocks itself")
	var no_start: Array = FIXTURES.dimensions()
	no_start.remove_at(0)
	no_start[0]["unlock"]["prerequisites"] = [{"type": "balance_at_least", "currency_id": "gold_marks", "amount": 1}]
	_expect_rejected(no_start, "no unlock prerequisites", "requires a starting dimension")
	var chain: Array = FIXTURES.dimensions()
	chain[1]["unlock"]["prerequisites"] = [{"type": "unlocked_dimension", "target_id": "verdant_hollow"}]
	var catalog: DimensionCatalog = DimensionCatalog.new()
	_expect(catalog.load_definitions(chain), "accepts a dimension unlocked by another: %s" % catalog.error_message)


func _test_unlock_prerequisites_are_validated() -> void:
	var bad_type: Array = FIXTURES.dimensions()
	bad_type[1]["unlock"]["prerequisites"] = [{"type": "time_spent", "target_id": "verdant_hollow"}]
	_expect_rejected(bad_type, "time_spent", "rejects an unsupported prerequisite type")
	var bad_amount: Array = FIXTURES.dimensions()
	bad_amount[1]["unlock"]["prerequisites"] = [{"type": "balance_at_least", "currency_id": "bronze_marks", "amount": 0}]
	_expect_rejected(bad_amount, "amount", "rejects a non-positive balance prerequisite")


func _test_getters_return_copies() -> void:
	var catalog: DimensionCatalog = DimensionCatalog.new()
	catalog.load_definitions(FIXTURES.dimensions())
	var copy: Dictionary = catalog.get_definition("verdant_hollow")
	copy["display_name"] = "Changed"
	_expect(catalog.get_definition("verdant_hollow")["display_name"] == "Verdant Hollow", "getters return duplicates.")
	_expect(catalog.get_definition("ghost").is_empty(), "unknown dimensions return an empty definition.")
