extends RefCounted

# Dimension exclusivity (T116): generators, orders, quest rewards, and dimension boards.
# Fixture content adds a second owned dimension (cloudmere_isles, kiteflower) so a foreign item exists.

const FIXTURES: Script = preload("res://tests/support/content_fixtures.gd")
const TEST_FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")
const VERDANT: String = "verdant_hollow"
const CLOUDMERE: String = "cloudmere_isles"

var _failures: Array[String] = []
var _tests_run: int = 0


func run() -> Dictionary:
	_test_real_data_is_exclusive()
	_test_native_item_rule()
	_test_generator_output_must_be_native()
	_test_order_items_must_be_native()
	_test_quest_rewards_never_grant_items()
	_test_board_load_rejects_foreign_items()
	_test_world_load_rejects_foreign_items()
	_test_tray_may_hold_items_from_any_dimension()
	return {"tests_run": _tests_run, "failures": _failures}


func _expect(condition: bool, message: String) -> void:
	_tests_run += 1
	if not condition:
		_failures.append(message)


func _two_dimension_content() -> Dictionary:
	var raw: Dictionary = FIXTURES.content()
	raw["items"].append_array([
		{"id": "kiteflower_seed", "display_name": "Kiteflower Seed", "tier": 1, "next_id": "kiteflower_bloom"},
		{"id": "kiteflower_bloom", "display_name": "Kiteflower Bloom", "tier": 2, "next_id": null},
		{"id": "kiteflower_generator", "display_name": "Kiteflower Generator", "tier": 1, "next_id": null, "kind": "generator"},
		{"id": "outbound_crate", "display_name": "Outbound Crate", "tier": 1, "next_id": null, "kind": "crate"}
	])
	raw["generators"].append({
		"id": "kiteflower_generator", "display_name": "Kiteflower Generator", "level": 1,
		"board_item_id": "kiteflower_generator", "output_item_id": "kiteflower_seed"
	})
	raw["botanical_families"].append_array([
		{
			"kind": "family", "id": "kiteflower_family", "display_name": "Kiteflowers", "native_dimension_id": CLOUDMERE,
			"rarity": "common", "merge_chain_ids": ["kiteflower_chain"], "generator_ids": ["kiteflower_generator"]
		},
		{
			"kind": "merge_chain", "id": "kiteflower_chain", "family_id": "kiteflower_family",
			"item_ids": ["kiteflower_seed", "kiteflower_bloom"],
			"tier_to_item_map": {"1": "kiteflower_seed", "2": "kiteflower_bloom"},
			"native_dimension_id": CLOUDMERE, "generator_id": "kiteflower_generator"
		}
	])
	var cloudmere: Dictionary = raw["dimensions"][1]
	cloudmere["plant_family_ids"] = ["kiteflower_family"]
	cloudmere["generator_ids"] = ["kiteflower_generator"]
	cloudmere["item_chain_ids"] = ["kiteflower_chain"]
	return raw


func _registry(raw: Dictionary) -> ContentRegistry:
	var registry: ContentRegistry = ContentRegistry.new()
	registry.load_content(raw)
	return registry


func _expect_rejected(raw: Dictionary, fragment: String, test_name: String) -> void:
	var registry: ContentRegistry = ContentRegistry.new()
	var loaded: bool = registry.load_content(raw)
	_expect(not loaded and registry.error_message.contains(fragment), "%s: expected an error naming '%s' but got '%s'." % [
		test_name, fragment, registry.error_message
	])


func _board(cells: Array) -> Dictionary:
	return {"width": 5, "height": 6, "cells": cells}


func _cell(x: int, y: int, item_id: String) -> Dictionary:
	return {"x": x, "y": y, "item_id": item_id}


func _test_real_data_is_exclusive() -> void:
	var registry: ContentRegistry = ContentRegistry.new()
	_expect(registry.load_from_file(), "the real content passes exclusivity validation: %s" % registry.error_message)
	var native: DimensionExclusivity = registry.exclusivity
	for item_id: String in [
		"moonflower_seed", "moonflower_bloom", "moonflower_generator", "lanternshroom_cap",
		"lanternshroom_generator", "whistlevine_garland", "whistlevine_generator"
	]:
		var is_moonflower: bool = item_id.begins_with("moonflower_")
		_expect(
			native.is_native(item_id, VERDANT)
			and native.is_native(item_id, "nursery") == is_moonflower
			and not native.is_native(item_id, CLOUDMERE),
			"'%s' must be native to Verdant Hollow and only Moonflowers also to the Nursery." % item_id
		)
	_expect(
		native.is_native("outbound_crate", VERDANT) and native.is_native("outbound_crate", "starfall_gardens"),
		"the outbound crate is a utility cell allowed on every board."
	)
	_expect(
		native.is_enforced(VERDANT) and not native.is_enforced(CLOUDMERE) and native.is_enforced("nursery"),
		"only authored dimension and hub boards with native items are enforced."
	)
	_expect(registry.placeholder_dimension_ids().size() == 5, "the five dimensions without native content are placeholders.")


func _test_native_item_rule() -> void:
	var registry: ContentRegistry = _registry(_two_dimension_content())
	_expect(registry.error_message.is_empty(), "two-dimension fixture content loads: %s" % registry.error_message)
	var native: DimensionExclusivity = registry.exclusivity
	_expect(native.native_dimension_ids("moonflower_sprout") == [VERDANT], "a chain item is native to its chain's dimension.")
	_expect(native.native_dimension_ids("kiteflower_generator") == [CLOUDMERE], "a generator piece is native where its output item is.")
	_expect(native.is_native("outbound_crate", VERDANT) and native.is_native("outbound_crate", CLOUDMERE), "the crate is native everywhere.")
	_expect(not native.is_native("kiteflower_seed", VERDANT) and not native.is_native("moonflower_seed", CLOUDMERE), "chain items are not native to other dimensions.")
	_expect(not native.is_native("unlisted_item", VERDANT), "an item outside every chain is native nowhere.")
	var placeholder: ContentRegistry = _registry(FIXTURES.content())
	_expect(
		placeholder.exclusivity.allows_on_board("moonflower_seed", CLOUDMERE) and not placeholder.exclusivity.is_enforced(CLOUDMERE),
		"a dimension with no native items yet is an unenforced placeholder."
	)


func _test_generator_output_must_be_native() -> void:
	var declared: Dictionary = _two_dimension_content()
	declared["generators"][1]["dimension_id"] = VERDANT
	declared["dimensions"][1]["generator_ids"] = []
	_expect_rejected(declared, "not native to dimension 'verdant_hollow'", "rejects a generator declared in a dimension that does not own its output")

	var listed: Dictionary = _two_dimension_content()
	listed["dimensions"][0]["generator_ids"].append("kiteflower_generator")
	_expect_rejected(listed, "Generator 'kiteflower_generator' output 'kiteflower_seed' is not native", "rejects a generator listed by a dimension that does not own its output")

	var mismatched: Dictionary = _two_dimension_content()
	mismatched["generators"][1]["dimension_id"] = CLOUDMERE
	mismatched["dimensions"][0]["generator_ids"].append("kiteflower_generator")
	_expect_rejected(mismatched, "declares dimension", "rejects a generator whose declared dimension differs from the dimension listing it")

	var unknown: Dictionary = _two_dimension_content()
	unknown["generators"][1]["dimension_id"] = "no_such_place"
	_expect_rejected(unknown, "unknown dimension 'no_such_place'", "rejects a generator declaring an unknown dimension")

	var declared_native: Dictionary = _two_dimension_content()
	declared_native["generators"][1]["dimension_id"] = CLOUDMERE
	_expect(_registry(declared_native).error_message.is_empty(), "accepts a generator declared in the dimension that owns its output.")


func _test_order_items_must_be_native() -> void:
	var foreign: Dictionary = _two_dimension_content()
	foreign["orders"][0]["required_items"] = {"kiteflower_bloom": 1}
	_expect_rejected(foreign, "Order 'moonflower_first_request' requires item 'kiteflower_bloom' that is not native to dimension 'verdant_hollow'", "rejects an order requiring a foreign item")

	var mixed: Dictionary = _two_dimension_content()
	mixed["orders"][0]["required_items"] = {"moonflower_bloom": 1, "kiteflower_seed": 2}
	_expect_rejected(mixed, "not native", "rejects an order that mixes native and foreign items")

	var native_elsewhere: Dictionary = _two_dimension_content()
	native_elsewhere["orders"][0]["dimension_id"] = CLOUDMERE
	native_elsewhere["orders"][0]["required_items"] = {"kiteflower_bloom": 1}
	_expect(_registry(native_elsewhere).error_message.is_empty(), "accepts an order whose items are native to its own dimension.")

	var tray: Dictionary = _two_dimension_content()
	tray["orders"][0]["required_items"] = {"kiteflower_bloom": 1}
	tray["orders"][0]["delivery_location"] = "nursery_tray"
	_expect(_registry(tray).error_message.is_empty(), "leaves nursery_tray orders free to require items from any dimension.")

	var legacy: Dictionary = _two_dimension_content()
	legacy["orders"][0].erase("dimension_id")
	legacy["orders"][0]["required_items"] = {"kiteflower_bloom": 1}
	_expect(_registry(legacy).error_message.is_empty(), "does not check an order that names no dimension.")


func _test_quest_rewards_never_grant_items() -> void:
	var item_reward: Dictionary = _two_dimension_content()
	item_reward["quests"][0]["reward_data"] = {"item_id": "moonflower_bloom", "amount": 1}
	_expect_rejected(item_reward, "reward_data", "rejects a quest reward that grants an item")

	var both: Dictionary = _two_dimension_content()
	both["quests"][0]["reward_data"] = {"currency_id": "bronze_marks", "amount": 2, "item_id": "moonflower_seed"}
	_expect_rejected(both, "reward_data", "rejects a quest reward that adds an item to Marks")

	var item_as_currency: Dictionary = _two_dimension_content()
	item_as_currency["quests"][0]["reward_data"] = {"currency_id": "moonflower_bloom", "amount": 1}
	_expect_rejected(item_as_currency, "unknown currency", "rejects an item named as the reward currency")


func _test_board_load_rejects_foreign_items() -> void:
	var registry: ContentRegistry = _registry(_two_dimension_content())
	var native: DimensionExclusivity = registry.exclusivity
	var foreign: BoardState = BoardState.new()
	_expect(
		not foreign.load_data(_board([_cell(0, 0, "kiteflower_seed")]), registry.items, native, VERDANT)
		and foreign.error_message.contains("not native to dimension 'verdant_hollow'"),
		"a verdant board rejects an item native to cloudmere_isles: %s" % foreign.error_message
	)
	var foreign_generator: BoardState = BoardState.new()
	_expect(
		not foreign_generator.load_data(_board([_cell(0, 0, "kiteflower_generator")]), registry.items, native, VERDANT),
		"a verdant board rejects another dimension's generator piece."
	)
	var other_way: BoardState = BoardState.new()
	_expect(
		not other_way.load_data(_board([_cell(1, 1, "moonflower_bloom")]), registry.items, native, CLOUDMERE),
		"a cloudmere board rejects a verdant item."
	)
	var accepted: BoardState = BoardState.new()
	var accepted_cells: Array = [_cell(0, 0, "moonflower_generator"), _cell(1, 0, "moonflower_seed"), _cell(2, 0, "outbound_crate")]
	_expect(
		accepted.load_data(_board(accepted_cells), registry.items, native, VERDANT)
		and accepted.get_item_at(2, 0) == "outbound_crate",
		"a verdant board accepts native items and the crate: %s" % accepted.error_message
	)
	var cloudmere: BoardState = BoardState.new()
	_expect(
		cloudmere.load_data(_board([_cell(0, 0, "kiteflower_seed"), _cell(1, 0, "outbound_crate")]), registry.items, native, CLOUDMERE),
		"a cloudmere board accepts its native item and the crate: %s" % cloudmere.error_message
	)
	var unchecked: BoardState = BoardState.new()
	_expect(
		unchecked.load_data(_board([_cell(0, 0, "kiteflower_seed")]), registry.items),
		"loading without exclusivity keeps the single-dimension behavior."
	)
	var failed: BoardState = BoardState.new()
	failed.load_data(_board([_cell(0, 0, "moonflower_seed")]), registry.items, native, VERDANT)
	failed.load_data(_board([_cell(1, 1, "kiteflower_seed")]), registry.items, native, VERDANT)
	_expect(failed.get_item_at(0, 0) == "moonflower_seed" and failed.get_item_at(1, 1) == "", "a rejected load leaves the board unchanged.")


func _world_data(verdant_cells: Array, slots: Array = []) -> Dictionary:
	return {
		"active_dimension_id": VERDANT,
		"unlocked_dimension_ids": [VERDANT, CLOUDMERE],
		"visited_dimension_ids": [VERDANT, CLOUDMERE],
		"current_story_chapter_id": "",
		"dimensions": {
			VERDANT: {"board": _board(verdant_cells), "generator": TEST_FIXTURES.inactive_generator(), "orders": TEST_FIXTURES.initial_orders()},
			CLOUDMERE: {"board": _board([_cell(2, 2, "kiteflower_bloom")]), "generator": TEST_FIXTURES.inactive_generator(), "orders": TEST_FIXTURES.initial_orders()}
		},
		"nursery_tray": {"slots": slots}
	}


func _load_world(registry: ContentRegistry, data: Dictionary, world: WorldState, enforce: bool = true) -> bool:
	var native: DimensionExclusivity = registry.exclusivity if enforce else null
	return world.load_data(JSON.parse_string(JSON.stringify(data)), registry.items, registry.generators, registry.orders, native)


func _test_world_load_rejects_foreign_items() -> void:
	var registry: ContentRegistry = _registry(_two_dimension_content())
	var foreign: WorldState = WorldState.new()
	_expect(
		not _load_world(registry, _world_data([_cell(0, 0, "kiteflower_seed")]), foreign)
		and foreign.error_message.contains("Invalid saved board for 'verdant_hollow'")
		and foreign.error_message.contains("not native"),
		"a world load fails validation for a foreign item on a dimension board: %s" % foreign.error_message
	)
	var valid: WorldState = WorldState.new()
	var native_cells: Array = [_cell(0, 0, "moonflower_seed"), _cell(1, 0, "outbound_crate")]
	_expect(
		_load_world(registry, _world_data(native_cells), valid) and valid.board_for(CLOUDMERE).get_item_at(2, 2) == "kiteflower_bloom",
		"a world load accepts native items and the crate on every board: %s" % valid.error_message
	)
	var unchecked: WorldState = WorldState.new()
	_expect(_load_world(registry, _world_data([_cell(0, 0, "kiteflower_seed")]), unchecked, false), "a world load without exclusivity behaves as before.")
	var untouched: WorldState = WorldState.new()
	_load_world(registry, _world_data(native_cells), untouched)
	_load_world(registry, _world_data([_cell(0, 0, "kiteflower_seed")]), untouched)
	_expect(untouched.board_for(VERDANT).get_item_at(0, 0) == "moonflower_seed", "a rejected world load leaves the loaded world unchanged.")


# T136 will let a tray order require any dimension's items, so the tray must not be restricted.
func _test_tray_may_hold_items_from_any_dimension() -> void:
	var registry: ContentRegistry = _registry(_two_dimension_content())
	var slots: Array = [{"item_id": "kiteflower_bloom", "origin_dimension_id": CLOUDMERE}]
	var world: WorldState = WorldState.new()
	_expect(
		_load_world(registry, _world_data([_cell(0, 0, "moonflower_seed")], slots), world) and world.tray().slot_count == 1,
		"a tray in the verdant session may hold a cloudmere item: %s" % world.error_message
	)
