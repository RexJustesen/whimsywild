extends RefCounted

const CATALOG_SCRIPT_PATH: String = "res://scripts/game/item_catalog.gd"
const TestFixturesScript: Script = preload("res://tests/support/test_fixtures.gd")


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	var catalog_script: Script = null
	if ResourceLoader.exists(CATALOG_SCRIPT_PATH):
		catalog_script = load(CATALOG_SCRIPT_PATH) as Script

	var valid_definitions: Array[Dictionary] = TestFixturesScript.moonflower_definitions()
	tests_run += 1
	_record_result(failures, catalog_script, valid_definitions, true, "accepts the complete Moonflower chain")

	tests_run += 1
	_record_file_loading_result(failures, catalog_script)

	var missing_tier: Array[Dictionary] = TestFixturesScript.moonflower_definitions()
	missing_tier.remove_at(2)
	tests_run += 1
	_record_result(failures, catalog_script, missing_tier, false, "rejects a missing tier")

	var duplicate_id: Array[Dictionary] = TestFixturesScript.moonflower_definitions()
	duplicate_id.append(duplicate_id[0].duplicate(true))
	tests_run += 1
	_record_result(failures, catalog_script, duplicate_id, false, "rejects duplicate IDs")

	var cyclic_chain: Array[Dictionary] = TestFixturesScript.moonflower_definitions()
	cyclic_chain[0]["next_id"] = "moonflower_seed"
	tests_run += 1
	_record_result(failures, catalog_script, cyclic_chain, false, "rejects a cyclic chain")

	var unknown_next_id: Array[Dictionary] = TestFixturesScript.moonflower_definitions()
	unknown_next_id[0]["next_id"] = "moonflower_unknown"
	tests_run += 1
	_record_result(failures, catalog_script, unknown_next_id, false, "rejects an unknown next ID")

	var nonterminal_bloom: Array[Dictionary] = TestFixturesScript.moonflower_definitions()
	nonterminal_bloom[2]["next_id"] = "moonflower_seed"
	tests_run += 1
	_record_result(failures, catalog_script, nonterminal_bloom, false, "rejects a terminal tier with a next ID")

	var unexpected_final_tier: Array[Dictionary] = TestFixturesScript.moonflower_definitions()
	unexpected_final_tier[2]["tier"] = 4
	tests_run += 1
	_record_result(failures, catalog_script, unexpected_final_tier, false, "rejects an unexpected final tier")

	var oversized_tier: Array[Dictionary] = TestFixturesScript.moonflower_definitions()
	oversized_tier[2]["tier"] = 1.0e100
	tests_run += 1
	_record_result(failures, catalog_script, oversized_tier, false, "rejects an out-of-range numeric tier")

	return {
		"tests_run": tests_run,
		"failures": failures
	}


func _record_file_loading_result(failures: Array[String], catalog_script: Script) -> void:
	const DATA_PATH: String = "res://data/moonflower_items.json"
	if catalog_script == null:
		failures.append("loads editable definitions: catalog implementation is not present yet.")
		return

	var catalog: Variant = catalog_script.new()
	if not catalog.has_method("load_from_file") or not catalog.has_method("get_definition"):
		failures.append("loads editable definitions: ItemCatalog must expose load_from_file() and get_definition().")
		return
	if not bool(catalog.call("load_from_file", DATA_PATH)):
		failures.append("loads editable definitions: %s" % str(catalog.get("error_message")))
		return

	var bloom: Variant = catalog.call("get_definition", "moonflower_bloom")
	if typeof(bloom) != TYPE_DICTIONARY or bloom.get("tier") != 3 or bloom.get("next_id") != null:
		failures.append("loads editable definitions: the final bloom definition was not loaded correctly.")


func _record_result(
	failures: Array[String],
	catalog_script: Script,
	definitions: Array[Dictionary],
	expected_valid: bool,
	test_name: String
) -> void:
	if catalog_script == null:
		failures.append("%s: catalog implementation is not present yet." % test_name)
		return

	var catalog: Variant = catalog_script.new()
	if typeof(catalog) != TYPE_OBJECT or not catalog.has_method("load_definitions"):
		failures.append("%s: ItemCatalog must expose load_definitions()." % test_name)
		return

	var is_valid: bool = bool(catalog.call("load_definitions", definitions))
	if is_valid != expected_valid:
		failures.append(
			"%s: expected load_definitions() to return %s." % [test_name, str(expected_valid)]
		)
		return

	if not expected_valid:
		var error_message: Variant = catalog.get("error_message")
		if typeof(error_message) != TYPE_STRING or str(error_message).is_empty():
			failures.append("%s: invalid definitions must provide an explicit error_message." % test_name)
