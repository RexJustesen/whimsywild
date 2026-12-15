extends RefCounted

const FIXTURES: Script = preload("res://tests/support/content_fixtures.gd")

var _failures: Array[String] = []
var _tests_run: int = 0
var _registry: ContentRegistry = FIXTURES.loaded_registry()


func run() -> Dictionary:
	_test_accepts_valid_minimal_and_empty()
	_test_rarity_enum()
	_test_rejects_duplicates_and_bad_ids()
	_test_rejects_unknown_references()
	_test_native_dimension_rule()
	_test_merge_chain_rules()
	_test_species_rules()
	_test_getters_return_copies()
	return {"tests_run": _tests_run, "failures": _failures}


func _expect(condition: bool, message: String) -> void:
	_tests_run += 1
	if not condition:
		_failures.append(message)


func _load(families: Array, species_lists: Array) -> BotanicalCatalog:
	var catalog: BotanicalCatalog = BotanicalCatalog.new()
	catalog.load_definitions(families, species_lists, _registry.dimensions, _registry.items, _registry.generators)
	return catalog


func _expect_rejected(families: Array, species_lists: Array, fragment: String, test_name: String) -> void:
	var catalog: BotanicalCatalog = _load(families, species_lists)
	_expect(not catalog.error_message.is_empty() and catalog.error_message.contains(fragment), "%s: expected an error naming '%s' but got '%s'." % [
		test_name, fragment, catalog.error_message
	])
	_expect(catalog.family_ids().is_empty() and catalog.species_ids().is_empty(), "%s: a rejected load keeps no records." % test_name)


func _test_accepts_valid_minimal_and_empty() -> void:
	var catalog: BotanicalCatalog = _load(FIXTURES.botanical_families(), FIXTURES.botanical_species())
	_expect(catalog.error_message.is_empty() and catalog.has_species("moonflower"), "accepts valid botanical data: %s" % catalog.error_message)
	_expect(catalog.has_family("moonflower_family") and catalog.has_merge_chain("moonflower_chain"), "loads families and merge chains.")
	var minimal_family: Array = [FIXTURES.botanical_families()[0]]
	minimal_family[0]["merge_chain_ids"] = []
	minimal_family[0]["generator_ids"] = []
	_expect(_load(minimal_family, [[]]).error_message.is_empty(), "accepts a family without chains or species.")
	var empty: BotanicalCatalog = _load([], [[]])
	_expect(empty.error_message.is_empty() and empty.family_ids().is_empty(), "accepts empty families and species files.")
	_expect(_load([], []).error_message.is_empty(), "accepts no species files at the catalog level.")
	var real: ContentRegistry = ContentRegistry.new()
	var loaded: bool = real.load_from_file()
	_expect(loaded and real.botanicals.has_species("verdant_moonflower"), "loads the real botanical files through the registry: %s" % real.error_message)
	var from_files: BotanicalCatalog = BotanicalCatalog.new()
	_expect(not from_files.load_from_files(_registry.dimensions, _registry.items, _registry.generators, ["res://data/botanicals/nope.json"]), "rejects a missing species file.")


func _test_rarity_enum() -> void:
	_expect(BotanicalCatalog.rarity_from_name("common") == BotanicalCatalog.Rarity.COMMON, "maps common.")
	_expect(BotanicalCatalog.rarity_from_name("legendary") == BotanicalCatalog.Rarity.LEGENDARY, "maps legendary.")
	_expect(BotanicalCatalog.rarity_from_name("mythic") == -1 and BotanicalCatalog.rarity_from_name(3) == -1, "rejects unknown rarities.")
	var family_rarity: Array = FIXTURES.botanical_families()
	family_rarity[0]["rarity"] = "mythic"
	_expect_rejected(family_rarity, [[]], "mythic", "rejects an unknown family rarity")
	var species_rarity: Array = FIXTURES.botanical_species()
	species_rarity[0][0]["rarity"] = "Rare"
	_expect_rejected(FIXTURES.botanical_families(), species_rarity, "rarity", "rejects an unknown species rarity")


func _test_rejects_duplicates_and_bad_ids() -> void:
	var duplicate_family: Array = FIXTURES.botanical_families()
	duplicate_family.append(duplicate_family[0].duplicate(true))
	_expect_rejected(duplicate_family, [[]], "moonflower_family", "rejects duplicate family IDs")
	var duplicate_species: Array = FIXTURES.botanical_species()
	duplicate_species.append(duplicate_species[0].duplicate(true))
	_expect_rejected(FIXTURES.botanical_families(), duplicate_species, "moonflower", "rejects species IDs repeated across files")
	var duplicate_chain: Array = FIXTURES.botanical_families()
	duplicate_chain.append(duplicate_chain[1].duplicate(true))
	_expect_rejected(duplicate_chain, [[]], "moonflower_chain", "rejects duplicate merge chain IDs")
	var bad_family: Array = FIXTURES.botanical_families()
	bad_family[0]["id"] = "Moonflower Family"
	_expect_rejected(bad_family, [[]], "snake_case", "rejects a bad family ID pattern")
	var bad_species: Array = FIXTURES.botanical_species()
	bad_species[0][0]["id"] = "Moon-flower"
	_expect_rejected(FIXTURES.botanical_families(), bad_species, "snake_case", "rejects a bad species ID pattern")
	var bad_kind: Array = FIXTURES.botanical_families()
	bad_kind[0]["kind"] = "plant"
	_expect_rejected(bad_kind, [[]], "kind", "rejects an unsupported record kind")
	var bad_chain_id: Array = FIXTURES.botanical_families()
	bad_chain_id[1]["item_ids"] = ["Moonflower Seed"]
	_expect_rejected(bad_chain_id, [[]], "item_ids", "rejects a bad item ID pattern in a chain")


func _test_rejects_unknown_references() -> void:
	var dimension: Array = FIXTURES.botanical_families()
	dimension[0]["native_dimension_id"] = "ghost_dimension"
	_expect_rejected(dimension, [[]], "ghost_dimension", "rejects an unknown native dimension")
	var chain_family: Array = FIXTURES.botanical_families()
	chain_family[1]["family_id"] = "ghost_family"
	_expect_rejected(chain_family, [[]], "ghost_family", "rejects a chain for an unknown family")
	var family_chain: Array = FIXTURES.botanical_families()
	family_chain[0]["merge_chain_ids"] = ["ghost_chain"]
	_expect_rejected(family_chain, [[]], "ghost_chain", "rejects a family with an unknown chain")
	var family_generator: Array = FIXTURES.botanical_families()
	family_generator[0]["generator_ids"] = ["ghost_generator"]
	_expect_rejected(family_generator, [[]], "ghost_generator", "rejects a family with an unknown generator")
	var species_family: Array = FIXTURES.botanical_species()
	species_family[0][0]["family_id"] = "ghost_family"
	_expect_rejected(FIXTURES.botanical_families(), species_family, "ghost_family", "rejects a species with an unknown family")
	var species_chain: Array = FIXTURES.botanical_species()
	species_chain[0][0]["merge_chain_id"] = "ghost_chain"
	_expect_rejected(FIXTURES.botanical_families(), species_chain, "ghost_chain", "rejects a species with an unknown chain")
	var species_generator: Array = FIXTURES.botanical_species()
	species_generator[0][0]["generator_id"] = "ghost_generator"
	_expect_rejected(FIXTURES.botanical_families(), species_generator, "ghost_generator", "rejects a species with an unknown generator")


func _test_native_dimension_rule() -> void:
	var foreign: Array = FIXTURES.botanical_species()
	foreign[0][0]["native_dimension_id"] = "cloudmere_isles"
	_expect_rejected(FIXTURES.botanical_families(), foreign, "cross_dimension_allowed", "rejects a species outside its family's dimension")
	var allowed: Array = FIXTURES.botanical_families()
	allowed[0]["cross_dimension_allowed"] = true
	_expect(_load(allowed, foreign).error_message.is_empty(), "accepts a cross-dimension species when the family allows it.")
	var flag: Array = FIXTURES.botanical_families()
	flag[0]["cross_dimension_allowed"] = "yes"
	_expect_rejected(flag, [[]], "cross_dimension_allowed", "rejects a non-boolean cross_dimension_allowed")


func _test_merge_chain_rules() -> void:
	var unknown_item: Array = FIXTURES.botanical_families()
	unknown_item[1]["item_ids"] = ["moonflower_seed", "moonflower_sprout", "ghost_bloom"]
	unknown_item[1]["tier_to_item_map"]["3"] = "ghost_bloom"
	_expect_rejected(unknown_item, [[]], "ghost_bloom", "rejects an unknown chain item")
	var generator_item: Array = FIXTURES.botanical_families()
	generator_item[1]["item_ids"] = ["moonflower_seed", "moonflower_generator"]
	generator_item[1]["tier_to_item_map"] = {"1": "moonflower_seed", "2": "moonflower_generator"}
	_expect_rejected(generator_item, [[]], "moonflower_generator", "rejects a generator inside a merge chain")
	var wrong_order: Array = FIXTURES.botanical_families()
	wrong_order[1]["item_ids"] = ["moonflower_sprout", "moonflower_seed", "moonflower_bloom"]
	wrong_order[1]["tier_to_item_map"] = {"1": "moonflower_sprout", "2": "moonflower_seed", "3": "moonflower_bloom"}
	_expect_rejected(wrong_order, [[]], "tier", "rejects chain items out of tier order")
	var truncated: Array = FIXTURES.botanical_families()
	truncated[1]["item_ids"] = ["moonflower_seed", "moonflower_sprout"]
	truncated[1]["tier_to_item_map"] = {"1": "moonflower_seed", "2": "moonflower_sprout"}
	_expect_rejected(truncated, [[]], "moonflower_sprout", "rejects a chain whose last item can still merge")
	var bad_map: Array = FIXTURES.botanical_families()
	bad_map[1]["tier_to_item_map"] = {"1": "moonflower_seed"}
	_expect_rejected(bad_map, [[]], "tier_to_item_map", "rejects an incomplete tier map")
	var swapped_map: Array = FIXTURES.botanical_families()
	swapped_map[1]["tier_to_item_map"]["2"] = "moonflower_bloom"
	_expect_rejected(swapped_map, [[]], "tier 2", "rejects a tier map that disagrees with item_ids")
	var empty_items: Array = FIXTURES.botanical_families()
	empty_items[1]["item_ids"] = []
	_expect_rejected(empty_items, [[]], "item_ids", "rejects a chain without items")
	var shared: Array = FIXTURES.botanical_families()
	var second_chain: Dictionary = shared[1].duplicate(true)
	second_chain["id"] = "moonflower_chain_two"
	shared.append(second_chain)
	_expect_rejected(shared, [[]], "share item", "rejects two chains sharing an item")
	var foreign_generator: Array = FIXTURES.botanical_families()
	foreign_generator[1]["generator_id"] = "ghost_generator"
	_expect_rejected(foreign_generator, [[]], "ghost_generator", "rejects a chain with an unknown generator")


func _test_species_rules() -> void:
	var foreign_chain: Array = FIXTURES.botanical_families()
	var other_family: Dictionary = foreign_chain[0].duplicate(true)
	other_family["id"] = "other_family"
	other_family["merge_chain_ids"] = []
	foreign_chain.append(other_family)
	var species: Array = FIXTURES.botanical_species()
	species[0][0]["family_id"] = "other_family"
	_expect_rejected(foreign_chain, species, "foreign merge chain", "rejects a species using another family's chain")
	var missing: Array = FIXTURES.botanical_species()
	missing[0][0].erase("display_name")
	_expect_rejected(FIXTURES.botanical_families(), missing, "display_name", "rejects a species missing a required field")
	var bad_species_file: Array = [{}]
	_expect_rejected(FIXTURES.botanical_families(), bad_species_file, "must be a JSON array", "rejects a species file that is not an array")


func _test_getters_return_copies() -> void:
	var catalog: BotanicalCatalog = _load(FIXTURES.botanical_families(), FIXTURES.botanical_species())
	var copy: Dictionary = catalog.get_species("moonflower")
	copy["display_name"] = "Changed"
	_expect(catalog.get_species("moonflower")["display_name"] == "Moonflower", "getters return duplicates.")
	_expect(catalog.get_merge_chain("ghost").is_empty() and catalog.get_family("ghost").is_empty(), "unknown records return empty definitions.")
