extends RefCounted

const FIXTURES: Script = preload("res://tests/support/content_fixtures.gd")

var _failures: Array[String] = []
var _tests_run: int = 0
var _registry: ContentRegistry = FIXTURES.loaded_registry()


func run() -> Dictionary:
	_test_locations()
	_test_dialogue_accepts_valid_and_empty()
	_test_dialogue_rejects_duplicates_and_bad_ids()
	_test_dialogue_rejects_unknown_references()
	_test_dialogue_rejects_malformed_scenes()
	_test_dialogue_scene_chains_are_linear_and_acyclic()
	_test_quests()
	_test_collectibles()
	_test_nursery_upgrades()
	_test_scaffold_files_load_empty()
	return {"tests_run": _tests_run, "failures": _failures}


func _expect(condition: bool, message: String) -> void:
	_tests_run += 1
	if not condition:
		_failures.append(message)


func _dialogue(raw: Array) -> DialogueCatalog:
	var catalog: DialogueCatalog = DialogueCatalog.new()
	catalog.load_definitions(raw, _registry.dimensions, _registry.characters, _registry.locations)
	return catalog


func _expect_dialogue_rejected(raw: Array, fragment: String, test_name: String) -> void:
	var catalog: DialogueCatalog = _dialogue(raw)
	_expect(not catalog.error_message.is_empty() and catalog.error_message.contains(fragment), "%s: expected an error naming '%s' but got '%s'." % [
		test_name, fragment, catalog.error_message
	])
	_expect(catalog.chapter_ids().is_empty() and catalog.scene_ids().is_empty(), "%s: a rejected load keeps no records." % test_name)


func _test_locations() -> void:
	var catalog: LocationCatalog = LocationCatalog.new()
	_expect(catalog.load_definitions(FIXTURES.locations(), _registry.dimensions), "accepts a valid location: %s" % catalog.error_message)
	_expect(catalog.load_definitions([], _registry.dimensions) and catalog.location_ids().is_empty(), "accepts an empty location list.")
	var duplicate: Array = FIXTURES.locations()
	duplicate.append(duplicate[0].duplicate(true))
	_expect(not catalog.load_definitions(duplicate, _registry.dimensions) and catalog.error_message.contains("greenhouse"), "rejects duplicate location IDs.")
	var bad_id: Array = FIXTURES.locations()
	bad_id[0]["id"] = "Green House"
	_expect(not catalog.load_definitions(bad_id, _registry.dimensions) and catalog.error_message.contains("snake_case"), "rejects a bad location ID pattern.")
	var unknown_owner: Array = FIXTURES.locations()
	unknown_owner[0]["owner_id"] = "ghost_dimension"
	_expect(not catalog.load_definitions(unknown_owner, _registry.dimensions) and catalog.error_message.contains("ghost_dimension"), "rejects an unknown owner.")
	var dimension_owner: Array = FIXTURES.locations()
	dimension_owner[0]["owner_id"] = "verdant_hollow"
	_expect(catalog.load_definitions(dimension_owner, _registry.dimensions), "accepts a dimension-owned location.")
	var extra: Array = FIXTURES.locations()
	extra[0]["script"] = "do_things()"
	_expect(not catalog.load_definitions(extra, _registry.dimensions), "rejects unsupported location fields.")


func _test_dialogue_accepts_valid_and_empty() -> void:
	var catalog: DialogueCatalog = _dialogue(FIXTURES.stories())
	_expect(catalog.error_message.is_empty() and catalog.has_chapter("verdant_arrival"), "accepts a valid chapter and scenes: %s" % catalog.error_message)
	_expect(catalog.scene_ids() == ["verdant_arrival_one", "verdant_arrival_two"], "keeps scene order.")
	_expect(_dialogue([]).error_message.is_empty(), "accepts empty story data.")
	var lineless: Array = FIXTURES.stories()
	lineless[2]["dialogue_lines"] = []
	_expect(_dialogue(lineless).error_message.is_empty(), "accepts a scene without dialogue lines.")
	_expect(not catalog.load_definitions(FIXTURES.stories(), _registry.dimensions, _registry.characters, null), "requires a location catalog.")
	var real: ContentRegistry = ContentRegistry.new()
	_expect(real.load_from_file() and real.dialogue.has_scene("nursery_opening_01"), "loads the real data/stories.json through the registry: %s" % real.error_message)


func _test_dialogue_rejects_duplicates_and_bad_ids() -> void:
	var duplicate_scene: Array = FIXTURES.stories()
	duplicate_scene.append(duplicate_scene[2].duplicate(true))
	_expect_dialogue_rejected(duplicate_scene, "verdant_arrival_two", "rejects duplicate scene IDs")
	var duplicate_chapter: Array = FIXTURES.stories()
	duplicate_chapter.append(duplicate_chapter[0].duplicate(true))
	_expect_dialogue_rejected(duplicate_chapter, "verdant_arrival", "rejects duplicate chapter IDs")
	var bad_scene_id: Array = FIXTURES.stories()
	bad_scene_id[1]["id"] = "Scene One"
	_expect_dialogue_rejected(bad_scene_id, "snake_case", "rejects a bad scene ID pattern")
	var bad_chapter_id: Array = FIXTURES.stories()
	bad_chapter_id[0]["id"] = "chapter-one"
	_expect_dialogue_rejected(bad_chapter_id, "snake_case", "rejects a bad chapter ID pattern")
	var no_kind: Array = FIXTURES.stories()
	no_kind[1].erase("kind")
	_expect_dialogue_rejected(no_kind, "kind", "rejects a record without kind")
	var shared_order: Array = FIXTURES.stories()
	var second_chapter: Dictionary = {"kind": "chapter", "id": "verdant_second", "dimension_id": "verdant_hollow", "title": "Second", "chapter_order": 1, "scene_ids": []}
	shared_order.append(second_chapter)
	_expect_dialogue_rejected(shared_order, "chapter_order", "rejects two chapters sharing an order in one dimension")


func _test_dialogue_rejects_unknown_references() -> void:
	var location: Array = FIXTURES.stories()
	location[1]["location_id"] = "ghost_location"
	_expect_dialogue_rejected(location, "ghost_location", "rejects a scene at an unknown location")
	var speaker: Array = FIXTURES.stories()
	speaker[1]["dialogue_lines"][0]["speaker_id"] = "ghost_speaker"
	_expect_dialogue_rejected(speaker, "ghost_speaker", "rejects an unknown speaker")
	var expression: Array = FIXTURES.stories()
	expression[1]["dialogue_lines"][0]["expression_id"] = "furious"
	_expect_dialogue_rejected(expression, "furious", "rejects an expression the speaker does not have")
	var present: Array = FIXTURES.stories()
	present[1]["characters_present"] = ["ghost_guest"]
	_expect_dialogue_rejected(present, "ghost_guest", "rejects an unknown character present")
	var next_scene: Array = FIXTURES.stories()
	next_scene[1]["next_scene_id"] = "ghost_scene"
	_expect_dialogue_rejected(next_scene, "ghost_scene", "rejects an unknown next scene")
	var chapter_dimension: Array = FIXTURES.stories()
	chapter_dimension[0]["dimension_id"] = "ghost_dimension"
	_expect_dialogue_rejected(chapter_dimension, "ghost_dimension", "rejects a chapter in an unknown dimension")
	var chapter_scene: Array = FIXTURES.stories()
	chapter_scene[0]["scene_ids"] = ["verdant_arrival_one", "verdant_arrival_two", "ghost_scene"]
	_expect_dialogue_rejected(chapter_scene, "ghost_scene", "rejects a chapter listing an unknown scene")
	var scene_chapter: Array = FIXTURES.stories()
	scene_chapter[1]["chapter_id"] = "ghost_chapter"
	scene_chapter[0]["scene_ids"] = ["verdant_arrival_two"]
	_expect_dialogue_rejected(scene_chapter, "ghost_chapter", "rejects a scene in an unknown chapter")
	var unlisted: Array = FIXTURES.stories()
	unlisted[0]["scene_ids"] = ["verdant_arrival_one"]
	_expect_dialogue_rejected(unlisted, "verdant_arrival_two", "rejects a scene its chapter does not list")


func _test_dialogue_rejects_malformed_scenes() -> void:
	var empty_text: Array = FIXTURES.stories()
	empty_text[1]["dialogue_lines"][0]["text"] = " "
	_expect_dialogue_rejected(empty_text, "text", "rejects a line without text")
	var extra_line_field: Array = FIXTURES.stories()
	extra_line_field[1]["dialogue_lines"][0]["script"] = "boom()"
	_expect_dialogue_rejected(extra_line_field, "script", "rejects embedded script fields on a line")
	var extra_scene_field: Array = FIXTURES.stories()
	extra_scene_field[1]["trigger_code"] = "boom()"
	_expect_dialogue_rejected(extra_scene_field, "trigger_code", "rejects embedded event code on a scene")
	var missing: Array = FIXTURES.stories()
	missing[1].erase("objective")
	_expect_dialogue_rejected(missing, "objective", "rejects a scene missing a required field")
	var empty_objective: Array = FIXTURES.stories()
	empty_objective[1]["objective"] = ""
	_expect_dialogue_rejected(empty_objective, "objective", "rejects an empty objective")
	var bad_actions: Array = FIXTURES.stories()
	bad_actions[1]["actions"] = [3]
	_expect_dialogue_rejected(bad_actions, "actions", "rejects non-text actions")
	var bad_prerequisite: Array = FIXTURES.stories()
	bad_prerequisite[0]["prerequisites"] = [{"type": "completed_quest"}]
	_expect_dialogue_rejected(bad_prerequisite, "target_id", "rejects an invalid chapter prerequisite")
	var bad_order: Array = FIXTURES.stories()
	bad_order[0]["chapter_order"] = 0
	_expect_dialogue_rejected(bad_order, "chapter_order", "rejects a non-positive chapter order")
	_expect_dialogue_rejected([5], "must be an object", "rejects a non-object record")


func _test_dialogue_scene_chains_are_linear_and_acyclic() -> void:
	var cycle: Array = FIXTURES.stories()
	cycle[2]["next_scene_id"] = "verdant_arrival_one"
	_expect_dialogue_rejected(cycle, "cycle", "rejects a cyclic scene chain")
	var self_loop: Array = FIXTURES.stories()
	self_loop[2]["next_scene_id"] = "verdant_arrival_two"
	_expect_dialogue_rejected(self_loop, "own next scene", "rejects a scene that continues into itself")
	var branching: Array = FIXTURES.stories()
	branching[1]["next_scene_id"] = ["verdant_arrival_two"]
	_expect_dialogue_rejected(branching, "next_scene_id", "rejects branching next_scene_id values")


func _quests(raw: Array) -> QuestCatalog:
	var catalog: QuestCatalog = QuestCatalog.new()
	catalog.load_definitions(raw, _registry.dimensions, _registry.characters)
	return catalog


func _expect_quest_rejected(raw: Array, fragment: String, test_name: String) -> void:
	var catalog: QuestCatalog = _quests(raw)
	_expect(not catalog.error_message.is_empty() and catalog.error_message.contains(fragment), "%s: expected an error naming '%s' but got '%s'." % [
		test_name, fragment, catalog.error_message
	])


func _test_quests() -> void:
	var catalog: QuestCatalog = _quests(FIXTURES.quests())
	_expect(catalog.error_message.is_empty() and catalog.has_quest("first_bloom_quest"), "accepts a valid quest: %s" % catalog.error_message)
	_expect(catalog.get_definition("first_bloom_quest")["objectives"][0]["count"] == 1, "stores objective counts as integers.")
	_expect(catalog.get_definition("first_bloom_quest")["prerequisites"] == [], "defaults quest prerequisites to none.")
	_expect(_quests([]).error_message.is_empty(), "accepts an empty quest list.")
	var duplicate: Array = FIXTURES.quests()
	duplicate.append(duplicate[0].duplicate(true))
	_expect_quest_rejected(duplicate, "first_bloom_quest", "rejects duplicate quest IDs")
	var bad_id: Array = FIXTURES.quests()
	bad_id[0]["id"] = "First Bloom"
	_expect_quest_rejected(bad_id, "snake_case", "rejects a bad quest ID pattern")
	var unknown_character: Array = FIXTURES.quests()
	unknown_character[0]["character_id"] = "ghost_character"
	_expect_quest_rejected(unknown_character, "ghost_character", "rejects an unknown quest character")
	var unknown_dimension: Array = FIXTURES.quests()
	unknown_dimension[0]["dimension_id"] = "ghost_dimension"
	_expect_quest_rejected(unknown_dimension, "ghost_dimension", "rejects an unknown quest dimension")
	var cases: Array[Dictionary] = [
		{"key": "objectives", "value": [], "fragment": "objectives"},
		{"key": "objectives", "value": [{"type": "fulfill_order", "target_id": "moonflower_first_request", "count": 0}], "fragment": "count"},
		{"key": "objectives", "value": [{"type": "fulfill_order", "target_id": "moonflower_first_request", "count": 1.5}], "fragment": "count"},
		{"key": "objectives", "value": [{"type": "sing_song", "target_id": "moonflower_first_request", "count": 1}], "fragment": "sing_song"},
		{"key": "objectives", "value": [{"type": "fulfill_order", "target_id": "Order One", "count": 1}], "fragment": "target_id"},
		{"key": "objectives", "value": [{"type": "fulfill_order", "target_id": "moonflower_first_request"}], "fragment": "objective 0"},
		{"key": "reward_data", "value": {"currency_id": "bronze_marks", "amount": 2, "item_id": "moonflower_bloom"}, "fragment": "reward_data"},
		{"key": "reward_data", "value": {"currency_id": "copper_marks", "amount": 2}, "fragment": "copper_marks"},
		{"key": "reward_data", "value": {"currency_id": "bronze_marks", "amount": 0}, "fragment": "amount"},
		{"key": "prerequisites", "value": [{"type": "balance_at_least", "currency_id": "bronze_marks"}], "fragment": "amount"},
		{"key": "title", "value": "", "fragment": "title"}
	]
	for case: Dictionary in cases:
		var raw: Array = FIXTURES.quests()
		raw[0][case["key"]] = case["value"]
		_expect_quest_rejected(raw, str(case["fragment"]), "rejects invalid quest %s" % case["key"])
	var real_quests: ContentRegistry = ContentRegistry.new()
	_expect(real_quests.load_from_file() and real_quests.quests.has_quest("verdant_first_bloom"), "loads the real data/quests.json through the registry: %s" % real_quests.error_message)


func _collectibles(raw: Array) -> CollectibleCatalog:
	var catalog: CollectibleCatalog = CollectibleCatalog.new()
	catalog.load_definitions(raw, _registry.dimensions)
	return catalog


func _expect_collectible_rejected(raw: Array, fragment: String, test_name: String) -> void:
	var catalog: CollectibleCatalog = _collectibles(raw)
	_expect(not catalog.error_message.is_empty() and catalog.error_message.contains(fragment), "%s: expected an error naming '%s' but got '%s'." % [
		test_name, fragment, catalog.error_message
	])


func _test_collectibles() -> void:
	var catalog: CollectibleCatalog = _collectibles(FIXTURES.collectibles())
	_expect(catalog.error_message.is_empty() and catalog.has_collectible("moonflower_card"), "accepts a discover_item collectible: %s" % catalog.error_message)
	var prerequisite: Array = FIXTURES.collectibles()
	prerequisite[0]["unlock_condition"] = {"type": "completed_quest", "target_id": "first_bloom_quest"}
	_expect(_collectibles(prerequisite).error_message.is_empty(), "accepts a prerequisite as the unlock condition.")
	_expect(_collectibles([]).error_message.is_empty(), "accepts an empty collectible list.")
	var duplicate: Array = FIXTURES.collectibles()
	duplicate.append(duplicate[0].duplicate(true))
	_expect_collectible_rejected(duplicate, "moonflower_card", "rejects duplicate collectible IDs")
	var bad_id: Array = FIXTURES.collectibles()
	bad_id[0]["id"] = "Moonflower Card"
	_expect_collectible_rejected(bad_id, "snake_case", "rejects a bad collectible ID pattern")
	var unknown_dimension: Array = FIXTURES.collectibles()
	unknown_dimension[0]["dimension_id"] = "ghost_dimension"
	_expect_collectible_rejected(unknown_dimension, "ghost_dimension", "rejects an unknown collectible dimension")
	var rarity: Array = FIXTURES.collectibles()
	rarity[0]["rarity"] = "mythic"
	_expect_collectible_rejected(rarity, "mythic", "rejects an unknown collectible rarity")
	var bad_condition: Array = FIXTURES.collectibles()
	bad_condition[0]["unlock_condition"] = {"type": "discover_item"}
	_expect_collectible_rejected(bad_condition, "discover_item", "rejects a discover_item condition without an item")
	var bad_prerequisite: Array = FIXTURES.collectibles()
	bad_prerequisite[0]["unlock_condition"] = {"type": "wait_a_week", "target_id": "x"}
	_expect_collectible_rejected(bad_prerequisite, "wait_a_week", "rejects an unsupported unlock condition")
	var bad_art: Array = FIXTURES.collectibles()
	bad_art[0]["art_asset_id"] = "Card Art"
	_expect_collectible_rejected(bad_art, "art_asset_id", "rejects a malformed art asset ID")


func _upgrades(raw: Array) -> NurseryCatalog:
	var catalog: NurseryCatalog = NurseryCatalog.new()
	catalog.load_definitions(raw)
	return catalog


func _expect_upgrade_rejected(raw: Array, fragment: String, test_name: String) -> void:
	var catalog: NurseryCatalog = _upgrades(raw)
	_expect(not catalog.error_message.is_empty() and catalog.error_message.contains(fragment), "%s: expected an error naming '%s' but got '%s'." % [
		test_name, fragment, catalog.error_message
	])


func _test_nursery_upgrades() -> void:
	var catalog: NurseryCatalog = _upgrades(FIXTURES.nursery_upgrades())
	_expect(catalog.error_message.is_empty() and catalog.has_upgrade("greenhouse_bench"), "accepts a valid upgrade: %s" % catalog.error_message)
	var marks: Dictionary = catalog.get_definition("greenhouse_bench")["mark_requirements"]
	_expect(marks == {"bronze_marks": 5, "silver_marks": 0, "gold_marks": 0}, "normalizes Mark requirements to all three currencies.")
	_expect(_upgrades([]).error_message.is_empty(), "accepts an empty upgrade list.")
	var duplicate: Array = FIXTURES.nursery_upgrades()
	duplicate.append(duplicate[0].duplicate(true))
	_expect_upgrade_rejected(duplicate, "greenhouse_bench", "rejects duplicate upgrade IDs")
	var bad_id: Array = FIXTURES.nursery_upgrades()
	bad_id[0]["id"] = "Greenhouse Bench"
	_expect_upgrade_rejected(bad_id, "snake_case", "rejects a bad upgrade ID pattern")
	var bad_asset: Array = FIXTURES.nursery_upgrades()
	bad_asset[0]["visual_asset_state_id"] = "Bench State"
	_expect_upgrade_rejected(bad_asset, "visual_asset_state_id", "rejects a malformed visual asset state ID")
	var cases: Array[Dictionary] = [
		{"value": {"platinum_marks": 1}, "fragment": "platinum_marks"},
		{"value": {"bronze_marks": -1}, "fragment": "bronze_marks"},
		{"value": {"bronze_marks": 1.5}, "fragment": "bronze_marks"},
		{"value": [5], "fragment": "mark_requirements"}
	]
	for case: Dictionary in cases:
		var raw: Array = FIXTURES.nursery_upgrades()
		raw[0]["mark_requirements"] = case["value"]
		_expect_upgrade_rejected(raw, str(case["fragment"]), "rejects mark_requirements %s" % str(case["value"]))
	var bad_prerequisite: Array = FIXTURES.nursery_upgrades()
	bad_prerequisite[0]["prerequisites"] = [{"type": "milestone_complete", "index": 3}]
	_expect_upgrade_rejected(bad_prerequisite, "index", "rejects an invalid prerequisite")
	_expect(catalog.load_from_file(), "loads the scaffold data/nursery_upgrades.json: %s" % catalog.error_message)


func _test_scaffold_files_load_empty() -> void:
	var real: ContentRegistry = ContentRegistry.new()
	_expect(real.load_from_file() and real.collectibles.has_collectible("dawn_moonflower"), "loads the real data/collectibles.json through the registry: %s" % real.error_message)
	_expect(real.locations.has_location("nursery_courtyard"), "loads the real data/locations.json through the registry.")
