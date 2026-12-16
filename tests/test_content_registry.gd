extends RefCounted

const FIXTURES: Script = preload("res://tests/support/content_fixtures.gd")
const MANIFEST_PATH: String = "res://data/content_manifest.json"

var _failures: Array[String] = []
var _tests_run: int = 0


func run() -> Dictionary:
	_test_real_manifest_loads_scaffold_and_existing_catalogs()
	_test_inline_content_loads()
	_test_empty_new_catalogs_load()
	_test_stable_id_validation()
	_test_manifest_validation()
	_test_manifest_file_checks()
	_test_unknown_references_are_rejected_by_name()
	_test_hub_goal_and_order_gating_references()
	_test_legacy_catalog_ids_must_be_stable()
	_test_unlock_cycles_across_content_are_rejected()
	_test_integrated_assets_need_production_files()
	_test_failed_load_clears_catalogs()
	return {"tests_run": _tests_run, "failures": _failures}


func _expect(condition: bool, message: String) -> void:
	_tests_run += 1
	if not condition:
		_failures.append(message)


func _manifest() -> Dictionary:
	var parser: JSON = JSON.new()
	parser.parse(FileAccess.get_file_as_string(MANIFEST_PATH))
	return parser.data


func _load(raw: Dictionary) -> ContentRegistry:
	var registry: ContentRegistry = ContentRegistry.new()
	registry.load_content(raw)
	return registry


func _expect_rejected(raw: Dictionary, fragment: String, test_name: String) -> void:
	var registry: ContentRegistry = ContentRegistry.new()
	var loaded: bool = registry.load_content(raw)
	_expect(not loaded and registry.error_message.contains(fragment), "%s: expected an error naming '%s' but got '%s'." % [
		test_name, fragment, registry.error_message
	])


func _test_real_manifest_loads_scaffold_and_existing_catalogs() -> void:
	var registry: ContentRegistry = ContentRegistry.new()
	var loaded: bool = registry.load_from_file()
	_expect(loaded, "loads the real content manifest: %s" % registry.error_message)
	_expect(registry.manifest_version == 1, "reads manifest_version from the real manifest.")
	_expect(
		registry.items.has_item("moonflower_bloom") and registry.generators.has_generator("moonflower_generator")
		and registry.orders.has_order("moonflower_third_request")
		and registry.orders.has_order("nursery_first_request")
		and registry.orders.initial_order_id("nursery") == "nursery_first_request",
		"existing item, generator, and order catalogs still load through the registry."
	)
	_expect(
		registry.dimensions.dimension_ids().size() == 6 and registry.dimensions.starting_dimension_id() == "verdant_hollow",
		"the real manifest holds six dimensions and starts in verdant_hollow."
	)
	var missing: ContentRegistry = ContentRegistry.new()
	_expect(not missing.load_from_file("res://data/does_not_exist.json") and not missing.error_message.is_empty(), "rejects a missing manifest file.")


func _test_inline_content_loads() -> void:
	var registry: ContentRegistry = ContentRegistry.new()
	_expect(registry.load_content(FIXTURES.content()), "accepts valid minimal content: %s" % registry.error_message)
	_expect(
		registry.dialogue.has_scene("verdant_arrival_two") and registry.botanicals.has_species("moonflower")
		and registry.assets.has_asset("wren_portrait") and registry.nursery.has_upgrade("greenhouse_bench"),
		"exposes every loaded catalog."
	)


func _test_empty_new_catalogs_load() -> void:
	var registry: ContentRegistry = ContentRegistry.new()
	_expect(registry.load_content(FIXTURES.empty_new_content()), "accepts empty new catalogs: %s" % registry.error_message)
	var incomplete: Dictionary = FIXTURES.content()
	incomplete.erase("quests")
	_expect_rejected(incomplete, "quests", "rejects content missing a catalog")


func _test_stable_id_validation() -> void:
	for valid_id: String in ["moonflower_seed", "a", "tier_2", "x9_y"]:
		_expect(ContentRegistry.is_valid_id(valid_id), "accepts stable ID '%s'." % valid_id)
	for invalid_id: Variant in ["", "Moonflower", "1st", "_lead", "has space", "kebab-case", "Display Name", "ünï", 7, null]:
		_expect(not ContentRegistry.is_valid_id(invalid_id), "rejects invalid ID '%s'." % str(invalid_id))


func _test_manifest_validation() -> void:
	var registry: ContentRegistry = ContentRegistry.new()
	_expect(registry.validate_manifest(_manifest()).is_empty(), "accepts the real manifest structure.")
	_expect(not registry.validate_manifest([]).is_empty(), "rejects a non-object manifest.")
	for field: String in ["manifest_version", "dimensions", "botanical_species", "assets"]:
		var missing: Dictionary = _manifest()
		missing.erase(field)
		_expect(registry.validate_manifest(missing).contains(field), "rejects a manifest missing '%s'." % field)
	var extra: Dictionary = _manifest()
	extra["scan_directory"] = "res://data/"
	_expect(registry.validate_manifest(extra).contains("scan_directory"), "rejects unsupported manifest fields.")
	for bad_version: Variant in [0, -1, 1.5, "1", null]:
		var versioned: Dictionary = _manifest()
		versioned["manifest_version"] = bad_version
		_expect(not registry.validate_manifest(versioned).is_empty(), "rejects manifest_version %s." % str(bad_version))
	for bad_path: String in [
		"user://data/dimensions.json", "res://scripts/dimensions.json", "res://data/dimensions.txt",
		"res://data/.json", "res://data/../dimensions.json", "res://data//dimensions.json", "res://data/"
	]:
		var pathed: Dictionary = _manifest()
		pathed["dimensions"] = bad_path
		_expect(registry.validate_manifest(pathed).contains("dimensions"), "rejects manifest path '%s'." % bad_path)
	var duplicate: Dictionary = _manifest()
	duplicate["characters"] = duplicate["dimensions"]
	_expect(registry.validate_manifest(duplicate).contains("more than once"), "rejects duplicate manifest paths.")
	var repeated_species: Dictionary = _manifest()
	repeated_species["botanical_species"] = ["res://data/botanicals/a.json", "res://data/botanicals/a.json"]
	_expect(registry.validate_manifest(repeated_species).contains("more than once"), "rejects duplicate species paths.")
	var wrong_folder: Dictionary = _manifest()
	wrong_folder["botanical_species"] = ["res://data/verdant_hollow.json"]
	_expect(not registry.validate_manifest(wrong_folder).is_empty(), "rejects species files outside data/botanicals.")
	var no_species: Dictionary = _manifest()
	no_species["botanical_species"] = []
	_expect(not registry.validate_manifest(no_species).is_empty(), "rejects an empty species list.")


func _test_manifest_file_checks() -> void:
	var registry: ContentRegistry = ContentRegistry.new()
	var absent: Dictionary = _manifest()
	absent["quests"] = "res://data/not_a_real_file.json"
	_expect(registry.validate_manifest(absent).is_empty(), "path existence is only checked on request.")
	_expect(registry.validate_manifest(absent, true).contains("not_a_real_file"), "rejects a listed path that does not exist.")
	_expect(registry.validate_manifest(_manifest(), true).is_empty(), "every path in the real manifest exists.")


func _test_unknown_references_are_rejected_by_name() -> void:
	var cases: Array[Dictionary] = [
		{"name": "dimension character", "field": "dimensions", "key": "character_ids", "value": ["ghost_character"], "fragment": "ghost_character"},
		{"name": "dimension chapter", "field": "dimensions", "key": "story_chapter_ids", "value": ["ghost_chapter"], "fragment": "ghost_chapter"},
		{"name": "dimension family", "field": "dimensions", "key": "plant_family_ids", "value": ["ghost_family"], "fragment": "ghost_family"},
		{"name": "dimension asset", "field": "dimensions", "key": "environment_asset_id", "value": "ghost_asset", "fragment": "ghost_asset"},
		{"name": "character scene", "field": "characters", "key": "introduction_scene_id", "value": "ghost_scene", "fragment": "ghost_scene"},
		{"name": "character quest", "field": "characters", "key": "quest_ids", "value": ["ghost_quest"], "fragment": "ghost_quest"},
		{"name": "character order", "field": "characters", "key": "order_ids", "value": ["ghost_order"], "fragment": "ghost_order"},
		{"name": "character portrait", "field": "characters", "key": "portrait_asset_id", "value": "ghost_portrait", "fragment": "ghost_portrait"},
		{"name": "location asset", "field": "locations", "key": "background_asset_id", "value": "ghost_background", "fragment": "ghost_background"},
		{"name": "collectible art", "field": "collectibles", "key": "art_asset_id", "value": "ghost_art", "fragment": "ghost_art"},
		{"name": "nursery asset", "field": "nursery_upgrades", "key": "visual_asset_state_id", "value": "ghost_state", "fragment": "ghost_state"},
		{"name": "nursery scene", "field": "nursery_upgrades", "key": "narrative_scene_id", "value": "ghost_scene", "fragment": "ghost_scene"},
		{"name": "quest scene", "field": "quests", "key": "related_story_scene_ids", "value": ["ghost_scene"], "fragment": "ghost_scene"},
		{"name": "quest order", "field": "quests", "key": "related_order_ids", "value": ["ghost_order"], "fragment": "ghost_order"}
	]
	for case: Dictionary in cases:
		var raw: Dictionary = FIXTURES.content()
		(raw[case["field"]] as Array)[0][case["key"]] = case["value"]
		_expect_rejected(raw, str(case["fragment"]), "rejects an unknown %s reference" % case["name"])

	var objective: Dictionary = FIXTURES.content()
	objective["quests"][0]["objectives"][0]["target_id"] = "ghost_order"
	_expect_rejected(objective, "ghost_order", "rejects an unknown quest objective target")
	var produce: Dictionary = FIXTURES.content()
	produce["quests"][0]["objectives"] = [{"type": "produce_item", "target_id": "ghost_item", "count": 2}]
	_expect_rejected(produce, "ghost_item", "rejects an unknown produced item")
	var discover: Dictionary = FIXTURES.content()
	discover["collectibles"][0]["unlock_condition"]["target_id"] = "ghost_item"
	_expect_rejected(discover, "ghost_item", "rejects an unknown discover_item target")
	var prerequisite: Dictionary = FIXTURES.content()
	prerequisite["nursery_upgrades"][0]["prerequisites"] = [{"type": "completed_quest", "target_id": "ghost_quest"}]
	_expect_rejected(prerequisite, "ghost_quest", "rejects an unknown prerequisite quest")
	var chapter_prerequisite: Dictionary = FIXTURES.content()
	chapter_prerequisite["stories"][0]["prerequisites"] = [{"type": "installed_upgrade", "target_id": "ghost_upgrade"}]
	_expect_rejected(chapter_prerequisite, "ghost_upgrade", "rejects an unknown chapter prerequisite upgrade")
	var order_dimension: Dictionary = FIXTURES.content()
	order_dimension["orders"][0]["dimension_id"] = "ghost_dimension"
	_expect_rejected(order_dimension, "ghost_dimension", "rejects an order for an unknown dimension")
	var order_character: Dictionary = FIXTURES.content()
	order_character["orders"][0]["requester_character_id"] = "ghost_requester"
	_expect_rejected(order_character, "ghost_requester", "rejects an order from an unknown character")
	var family_stage: Dictionary = FIXTURES.content()
	family_stage["botanical_families"][0]["growth_stage_ids"] = ["ghost_stage"]
	_expect_rejected(family_stage, "ghost_stage", "rejects a missing growth stage asset")


func _test_legacy_catalog_ids_must_be_stable() -> void:
	var raw: Dictionary = FIXTURES.content()
	raw["items"][0]["id"] = "Moonflower Seed"
	_expect_rejected(raw, "Moonflower Seed", "rejects an item ID that is not lowercase snake_case")
	var orders: Dictionary = FIXTURES.content()
	orders["orders"][0]["id"] = "First-Request"
	_expect_rejected(orders, "First-Request", "rejects an order ID that is not lowercase snake_case")


func _test_hub_goal_and_order_gating_references() -> void:
	var raw: Dictionary = FIXTURES.content()
	raw["assets"].append(FIXTURES.asset(
		"verdant_courtyard_neglected", "hub_piece", "verdant_hollow_courtyard"
	))
	raw["assets"].append(FIXTURES.asset(
		"verdant_courtyard_restored", "hub_piece", "verdant_hollow_courtyard"
	))
	raw["hubs"] = [{
		"id": "verdant_hollow", "display_name": "Verdant Hollow", "kind": "dimension",
		"backdrop_asset_id": "verdant_hollow_environment", "board_owner_id": "verdant_hollow",
		"design_size": [720, 1280], "board_icon_rect": [600, 1168, 96, 96],
		"areas": [{
			"id": "courtyard", "display_name": "Courtyard", "anchor_rect": [40, 300, 300, 280],
			"pieces": {
				"neglected": "verdant_courtyard_neglected",
				"restored": "verdant_courtyard_restored"
			},
			"feature_id": null
		}],
		"residents": []
	}]
	raw["goals"] = [{
		"id": "answer_wren", "hub_id": "verdant_hollow", "order": 1,
		"title": "Answer Wren", "description": "Complete Wren's first request.",
		"completed_when": {"type": "completed_order", "target_id": "moonflower_first_request"},
		"highlight_area_id": "courtyard", "offer_scene_id": "verdant_arrival_one",
		"reward_text": "The courtyard is ready."
	}]
	_expect(ContentRegistry.new().load_content(raw), "valid hub pieces and goal references load.")

	var missing_piece: Dictionary = FIXTURES.content()
	missing_piece["assets"].append(FIXTURES.asset(
		"verdant_courtyard_neglected", "hub_piece", "verdant_hollow_courtyard"
	))
	missing_piece["hubs"] = raw["hubs"].duplicate(true)
	(missing_piece["hubs"][0]["areas"][0]["pieces"] as Dictionary)["neglected"] = "ghost_piece"
	_expect_rejected(missing_piece, "ghost_piece", "rejects an unknown hub piece asset")

	var unknown_order_prerequisite: Dictionary = raw.duplicate(true)
	unknown_order_prerequisite["goals"] = (raw["goals"] as Array).duplicate(true)
	unknown_order_prerequisite["goals"][0]["completed_when"]["target_id"] = "ghost_order"
	_expect_rejected(unknown_order_prerequisite, "ghost_order", "rejects an unknown completed_order target")

	var unknown_required_upgrade: Dictionary = FIXTURES.content()
	unknown_required_upgrade["orders"][0]["requires_upgrade_id"] = "ghost_upgrade"
	_expect_rejected(unknown_required_upgrade, "ghost_upgrade", "rejects an order with an unknown required upgrade")

	var before_gate: Dictionary = _gated_order_content("moonflower_first_request")
	_expect(ContentRegistry.new().load_content(before_gate), "allows a waiting order whose upgrade needs an already completed earlier request.")
	var wait_cycle: Dictionary = _gated_order_content("second_request")
	_expect_rejected(wait_cycle, "same chain", "rejects a waiting-order prerequisite cycle")


func _gated_order_content(required_order_id: String) -> Dictionary:
	var raw: Dictionary = FIXTURES.content()
	raw["orders"][0]["replacement_order_id"] = "second_request"
	raw["orders"].append({
		"id": "second_request", "requester_role": "Visitor",
		"required_items": {"moonflower_bloom": 1},
		"reward_currency_id": "bronze_marks", "reward_amount": 1,
		"replacement_order_id": null, "dimension_id": "verdant_hollow",
		"requires_upgrade_id": "greenhouse_bench"
	})
	raw["nursery_upgrades"][0]["prerequisites"] = [{
		"type": "completed_order", "target_id": required_order_id
	}]
	return raw


func _test_unlock_cycles_across_content_are_rejected() -> void:
	var raw: Dictionary = FIXTURES.content()
	raw["quests"][0]["prerequisites"] = [{"type": "unlocked_dimension", "target_id": "cloudmere_isles"}]
	_expect_rejected(raw, "cycle", "rejects a dimension and quest that unlock each other")
	var scene_cycle: Dictionary = FIXTURES.content()
	scene_cycle["stories"][0]["prerequisites"] = [{"type": "completed_quest", "target_id": "first_bloom_quest"}]
	scene_cycle["quests"][0]["prerequisites"] = [{"type": "completed_scene", "target_id": "verdant_arrival_two"}]
	_expect_rejected(scene_cycle, "cycle", "rejects a chapter and quest that require each other through a scene")
	var acyclic: ContentRegistry = ContentRegistry.new()
	_expect(acyclic.load_content(FIXTURES.content()), "accepts an acyclic unlock graph: %s" % acyclic.error_message)


func _test_integrated_assets_need_production_files() -> void:
	var raw: Dictionary = FIXTURES.content()
	var entry: Dictionary = raw["assets"][3]
	entry["lifecycle"] = "integrated"
	entry["approved_on"] = "2026-01-02"
	entry["license_status"] = "approved"
	entry["width"] = 64
	entry["height"] = 64
	entry["alpha"] = true
	_expect_rejected(raw, "wren_portrait", "rejects an integrated asset whose production file is missing")
	entry["canonical_path"] = "res://assets/sprites/items/moonflower_seed.png"
	var registry: ContentRegistry = ContentRegistry.new()
	_expect(registry.load_content(raw), "accepts an integrated asset whose production file exists: %s" % registry.error_message)


func _test_failed_load_clears_catalogs() -> void:
	var registry: ContentRegistry = ContentRegistry.new()
	registry.load_content(FIXTURES.content())
	var broken: Dictionary = FIXTURES.content()
	broken["quests"][0]["character_id"] = "ghost_character"
	_expect(not registry.load_content(broken), "rejects a quest from an unknown character.")
	_expect(
		registry.dimensions.dimension_ids().is_empty() and registry.items.get_all_definitions().is_empty(),
		"a failed load leaves no partial catalogs behind."
	)
