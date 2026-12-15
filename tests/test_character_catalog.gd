extends RefCounted

const FIXTURES: Script = preload("res://tests/support/content_fixtures.gd")

var _failures: Array[String] = []
var _tests_run: int = 0
var _dimensions: DimensionCatalog = DimensionCatalog.new()


func run() -> Dictionary:
	_dimensions.load_definitions(FIXTURES.dimensions())
	_test_accepts_valid_minimal_and_empty()
	_test_rejects_duplicates_and_bad_ids()
	_test_rejects_unknown_references()
	_test_rejects_malformed_fields()
	_test_expression_lookup_and_copies()
	return {"tests_run": _tests_run, "failures": _failures}


func _expect(condition: bool, message: String) -> void:
	_tests_run += 1
	if not condition:
		_failures.append(message)


func _expect_rejected(raw: Array, fragment: String, test_name: String) -> void:
	var catalog: CharacterCatalog = CharacterCatalog.new()
	var loaded: bool = catalog.load_definitions(raw, _dimensions)
	_expect(not loaded and catalog.error_message.contains(fragment), "%s: expected an error naming '%s' but got '%s'." % [
		test_name, fragment, catalog.error_message
	])


func _minimal(character_id: String = "wren_gardener") -> Dictionary:
	return {"id": character_id, "full_name": "Wren Thistledown", "home_dimension_id": "verdant_hollow"}


func _test_accepts_valid_minimal_and_empty() -> void:
	var catalog: CharacterCatalog = CharacterCatalog.new()
	_expect(catalog.load_definitions([_minimal()], _dimensions), "accepts a minimal character: %s" % catalog.error_message)
	_expect(catalog.get_definition("wren_gardener")["expression_ids"] == [], "fills optional ID lists with empty arrays.")
	var nursery_character: Dictionary = _minimal("greeter")
	nursery_character["home_dimension_id"] = "nursery"
	_expect(catalog.load_definitions([nursery_character], _dimensions), "accepts the nursery as a home dimension.")
	_expect(catalog.load_definitions([], _dimensions) and catalog.character_ids().is_empty(), "accepts an empty character list.")
	_expect(catalog.load_definitions(FIXTURES.characters(), _dimensions), "accepts fixture characters: %s" % catalog.error_message)
	_expect(not catalog.load_definitions([_minimal()], null), "requires a dimension catalog.")
	var real: ContentRegistry = ContentRegistry.new()
	_expect(real.load_from_file() and real.characters.has_character("wick_candlewhisk"), "loads the real data/characters.json through the registry: %s" % real.error_message)


func _test_rejects_duplicates_and_bad_ids() -> void:
	_expect_rejected([_minimal(), _minimal()], "wren_gardener", "rejects duplicate IDs")
	for bad_id: Variant in ["Wren Gardener", "wren-gardener", "", "7wren", null]:
		var character: Dictionary = _minimal()
		character["id"] = bad_id
		_expect_rejected([character], "snake_case", "rejects the ID %s" % str(bad_id))
	var bad_list: Dictionary = _minimal()
	bad_list["expression_ids"] = ["Happy Face"]
	_expect_rejected([bad_list], "expression_ids", "rejects a malformed expression ID")
	var repeated: Dictionary = _minimal()
	repeated["quest_ids"] = ["first_bloom_quest", "first_bloom_quest"]
	_expect_rejected([repeated], "quest_ids", "rejects repeated IDs in a list")
	var bad_reference: Dictionary = _minimal()
	bad_reference["portrait_asset_id"] = "Portrait"
	_expect_rejected([bad_reference], "portrait_asset_id", "rejects a malformed portrait asset ID")


func _test_rejects_unknown_references() -> void:
	var home: Dictionary = _minimal()
	home["home_dimension_id"] = "ghost_dimension"
	_expect_rejected([home], "ghost_dimension", "rejects an unknown home dimension")
	var relationship: Dictionary = _minimal()
	relationship["relationship_ids"] = ["ghost_friend"]
	_expect_rejected([relationship], "ghost_friend", "rejects an unknown relationship")
	var self_relationship: Dictionary = _minimal()
	self_relationship["relationship_ids"] = ["wren_gardener"]
	_expect_rejected([self_relationship], "own relationship", "rejects a self relationship")
	var friend: Dictionary = _minimal("moss_keeper")
	friend["relationship_ids"] = ["wren_gardener"]
	var catalog: CharacterCatalog = CharacterCatalog.new()
	_expect(catalog.load_definitions([_minimal(), friend], _dimensions), "accepts relationships between known characters: %s" % catalog.error_message)


func _test_rejects_malformed_fields() -> void:
	var cases: Array[Dictionary] = [
		{"key": "full_name", "value": "  ", "fragment": "full_name"},
		{"key": "nickname", "value": 3, "fragment": "nickname"},
		{"key": "personality", "value": [1], "fragment": "personality"},
		{"key": "introduction_scene_id", "value": "Intro Scene", "fragment": "introduction_scene_id"},
		{"key": "home_dimension_id", "value": 9, "fragment": "home_dimension_id"}
	]
	for case: Dictionary in cases:
		var character: Dictionary = _minimal()
		character[case["key"]] = case["value"]
		_expect_rejected([character], str(case["fragment"]), "rejects invalid %s" % case["key"])
	var missing: Dictionary = _minimal()
	missing.erase("full_name")
	_expect_rejected([missing], "full_name", "rejects a missing required field")
	var listed: Dictionary = _minimal()
	listed["strengths"] = ["kind", "patient"]
	var catalog: CharacterCatalog = CharacterCatalog.new()
	_expect(catalog.load_definitions([listed], _dimensions), "accepts descriptive text given as a list.")


func _test_expression_lookup_and_copies() -> void:
	var catalog: CharacterCatalog = CharacterCatalog.new()
	catalog.load_definitions(FIXTURES.characters(), _dimensions)
	_expect(catalog.has_expression("wren_gardener", "happy") and not catalog.has_expression("wren_gardener", "angry"), "reports declared expressions only.")
	var copy: Dictionary = catalog.get_definition("wren_gardener")
	copy["full_name"] = "Changed"
	_expect(catalog.get_definition("wren_gardener")["full_name"] == "Wren Thistledown", "getters return duplicates.")
