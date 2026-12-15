extends RefCounted

# WorldState holds one board, generator, and order chain per entered dimension.
# DimensionState (the bookkeeping part) is covered in test_dimension_state.gd.

const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")
const SECOND_DIMENSION: String = "glimmer_reach"


func run() -> Dictionary:
	var failures: Array[String] = []
	var context: Dictionary = _context(failures)
	if context.is_empty():
		return {"tests_run": 1, "failures": failures}
	var tests_run: int = 0
	tests_run += 1
	_test_start_creates_one_dimension(context, failures)
	tests_run += 1
	_test_two_dimensions_round_trip_and_stay_independent(context, failures)
	tests_run += 1
	_test_rejects_invalid_dimension_bookkeeping(context, failures)
	tests_run += 1
	_test_rejects_invalid_dimension_slices(context, failures)
	tests_run += 1
	_test_exact_keys(context, failures)
	tests_run += 1
	_test_failed_load_changes_nothing(context, failures)
	return {"tests_run": tests_run, "failures": failures}


func _context(failures: Array[String]) -> Dictionary:
	var catalog: ItemCatalog = ItemCatalog.new()
	if not catalog.load_from_file():
		failures.append("world state: could not load the item catalog.")
		return {}
	var generators: GeneratorCatalog = GeneratorCatalog.new()
	var orders: OrderCatalog = OrderCatalog.new()
	if not generators.load_from_file(catalog) or not orders.load_from_file(catalog):
		failures.append("world state: could not load the generator and order catalogs.")
		return {}
	return {"items": catalog, "generators": generators, "orders": orders}


func _load(context: Dictionary, world: WorldState, data: Variant) -> bool:
	return world.load_data(data, context["items"], context["generators"], context["orders"])


func _slice(board_cells: Array = [], generator_active: bool = false) -> Dictionary:
	var cells: Array = board_cells.duplicate()
	var generator: Dictionary = FIXTURES.inactive_generator()
	if generator_active:
		cells.push_front({"x": 0, "y": 0, "item_id": "moonflower_generator"})
		generator = FIXTURES.active_generator()
	return {
		"board": {"width": 5, "height": 6, "cells": cells},
		"generator": generator,
		"orders": FIXTURES.initial_orders()
	}


func _world(overrides: Dictionary = {}) -> Dictionary:
	var data: Dictionary = {
		"active_dimension_id": "verdant_hollow",
		"unlocked_dimension_ids": ["verdant_hollow", SECOND_DIMENSION],
		"visited_dimension_ids": ["verdant_hollow", SECOND_DIMENSION],
		"current_story_chapter_id": "verdant_arrival",
		"dimensions": {
			"verdant_hollow": _slice([{"x": 1, "y": 0, "item_id": "moonflower_seed"}], true),
			SECOND_DIMENSION: _slice([{"x": 2, "y": 2, "item_id": "moonflower_bloom"}])
		},
		"nursery_tray": {"slots": [{"item_id": "moonflower_bloom", "origin_dimension_id": SECOND_DIMENSION}]}
	}
	data.merge(overrides, true)
	return data


func _test_start_creates_one_dimension(context: Dictionary, failures: Array[String]) -> void:
	var board: BoardState = BoardState.new()
	var generator: GeneratorState = GeneratorState.new()
	generator.initialize(context["generators"])
	generator.place_on_board(board, context["items"], context["generators"])
	var orders: OrderState = OrderState.new()
	orders.initialize(context["orders"])
	var world: WorldState = WorldState.new()
	if not world.start(WorldState.DEFAULT_DIMENSION_ID, board, generator, orders):
		failures.append("world start: a valid dimension was rejected: %s" % world.error_message)
		return
	var data: Dictionary = world.to_data()
	if (
		WorldState.DEFAULT_DIMENSION_ID != "verdant_hollow"
		or world.active_dimension_id != "verdant_hollow"
		or world.unlocked_dimension_ids != ["verdant_hollow"]
		or world.visited_dimension_ids != ["verdant_hollow"]
		or world.dimension_ids() != ["verdant_hollow"]
		or world.active_board() != board
		or world.active_generator() != generator
		or world.active_orders() != orders
		or world.board_for("glimmer_reach") != null
		or world.has_dimension("glimmer_reach")
		or world.current_story_chapter_id != ""
		or not world.tray().to_data()["slots"].is_empty()
		or data["dimensions"].size() != 1
		or data["dimensions"]["verdant_hollow"]["board"] != board.to_data()
	):
		failures.append("world start: a fresh world must hold exactly the default dimension: %s" % str(data))
	var reloaded: WorldState = WorldState.new()
	if not _load(context, reloaded, data) or reloaded.to_data() != data:
		failures.append("world start: a started world must reload to the same data: %s" % reloaded.error_message)
	var rejected: WorldState = WorldState.new()
	if rejected.start("Bad Id", board, generator, orders) or rejected.start("verdant_hollow", null, generator, orders):
		failures.append("world start: an invalid id or missing state was accepted.")


func _test_two_dimensions_round_trip_and_stay_independent(context: Dictionary, failures: Array[String]) -> void:
	var world: WorldState = WorldState.new()
	var parsed: Variant = JSON.parse_string(JSON.stringify(_world()))
	if not _load(context, world, parsed):
		failures.append("world load: a valid two-dimension world was rejected: %s" % world.error_message)
		return
	if world.to_data() != _world():
		failures.append("world load: a JSON round trip changed the world.")
	var hollow: BoardState = world.board_for("verdant_hollow")
	var reach: BoardState = world.board_for(SECOND_DIMENSION)
	if (
		world.dimension_ids().size() != 2
		or hollow == reach
		or hollow.get_item_at(1, 0) != "moonflower_seed"
		or reach.get_item_at(1, 0) != ""
		or reach.get_item_at(2, 2) != "moonflower_bloom"
		or world.active_board() != hollow
		or world.generator_for(SECOND_DIMENSION).active
		or not world.generator_for("verdant_hollow").active
		or world.tray().slot_count != 1
		or not world.is_unlocked(SECOND_DIMENSION)
		or not world.is_visited(SECOND_DIMENSION)
		or world.current_story_chapter_id != "verdant_arrival"
	):
		failures.append("world load: each dimension must keep its own board, generator, and orders.")
	hollow.remove_item_at(1, 0)
	if world.board_for(SECOND_DIMENSION).get_item_at(2, 2) != "moonflower_bloom":
		failures.append("world load: changing one board must not change another.")
	var copy: WorldState = WorldState.new()
	world.unlocked_dimension_ids.append("tampered")
	if not _load(context, copy, world.to_data()) or copy.unlocked_dimension_ids.size() != 2:
		failures.append("world load: a returned id list must be a copy.")
	var only_reach: Dictionary = _world({"active_dimension_id": SECOND_DIMENSION})
	var switched: WorldState = WorldState.new()
	if not _load(context, switched, only_reach) or switched.active_board() != switched.board_for(SECOND_DIMENSION):
		failures.append("world load: the active accessors must follow active_dimension_id.")


func _test_rejects_invalid_dimension_bookkeeping(context: Dictionary, failures: Array[String]) -> void:
	var many: Dictionary = {}
	var many_ids: Array = []
	for index: int in range(DimensionState.MAX_DIMENSIONS + 1):
		many_ids.append("dimension_%d" % index)
		many["dimension_%d" % index] = _slice()
	var cases: Array[Dictionary] = [
		{"name": "an active dimension that is not unlocked", "data": _world({"active_dimension_id": "ghost_land"})},
		{"name": "an active dimension with no board", "data": _world({"unlocked_dimension_ids": ["verdant_hollow", SECOND_DIMENSION, "ghost_land"], "active_dimension_id": "ghost_land"})},
		{"name": "a visited dimension that is not unlocked", "data": _world({"visited_dimension_ids": ["verdant_hollow", "ghost_land"]})},
		{"name": "state for a dimension that was never visited", "data": _world({"visited_dimension_ids": ["verdant_hollow"]})},
		{"name": "duplicate unlocked ids", "data": _world({"unlocked_dimension_ids": ["verdant_hollow", "verdant_hollow"]})},
		{"name": "duplicate visited ids", "data": _world({"visited_dimension_ids": ["verdant_hollow", "verdant_hollow"]})},
		{"name": "a non-snake-case id", "data": _world({"unlocked_dimension_ids": ["verdant_hollow", "Glimmer Reach"]})},
		{"name": "a non-string chapter id", "data": _world({"current_story_chapter_id": 4})},
		{"name": "a non-snake-case chapter id", "data": _world({"current_story_chapter_id": "Arrival"})},
		{"name": "no dimensions", "data": _world({"dimensions": {}})},
		{"name": "dimensions that are not an object", "data": _world({"dimensions": []})},
		{"name": "too many dimensions", "data": _world({"unlocked_dimension_ids": many_ids, "visited_dimension_ids": many_ids, "active_dimension_id": "dimension_0", "dimensions": many})},
		{"name": "a full tray plus one", "data": _world({"nursery_tray": {"slots": [
			{"item_id": "a_item", "origin_dimension_id": "verdant_hollow"}, {"item_id": "a_item", "origin_dimension_id": "verdant_hollow"},
			{"item_id": "a_item", "origin_dimension_id": "verdant_hollow"}, {"item_id": "a_item", "origin_dimension_id": "verdant_hollow"},
			{"item_id": "a_item", "origin_dimension_id": "verdant_hollow"}]}})},
		{"name": "a malformed tray", "data": _world({"nursery_tray": []})},
		{"name": "a world that is not an object", "data": []}
	]
	for case: Dictionary in cases:
		var world: WorldState = WorldState.new()
		if _load(context, world, case["data"]):
			failures.append("world bookkeeping: accepted %s." % case["name"])
		elif world.error_message.is_empty():
			failures.append("world bookkeeping: rejected %s without an error message." % case["name"])


func _test_rejects_invalid_dimension_slices(context: Dictionary, failures: Array[String]) -> void:
	var bad_slices: Array[Dictionary] = [
		{"name": "an unknown item", "slice": _slice([{"x": 3, "y": 3, "item_id": "mystery_item"}])},
		{"name": "an off-board cell", "slice": _slice([{"x": 9, "y": 3, "item_id": "moonflower_seed"}])},
		{"name": "an active generator missing from the board", "slice": {"board": _slice()["board"], "generator": FIXTURES.active_generator(), "orders": FIXTURES.initial_orders()}},
		{"name": "a generator on the board while inactive", "slice": {"board": _slice([], true)["board"], "generator": FIXTURES.inactive_generator(), "orders": FIXTURES.initial_orders()}},
		{"name": "an unknown order", "slice": {"board": _slice()["board"], "generator": FIXTURES.inactive_generator(), "orders": {"active_order_id": "mystery_order", "completed_order_ids": []}}},
		{"name": "a slice without orders", "slice": {"board": _slice()["board"], "generator": FIXTURES.inactive_generator()}},
		{"name": "a slice with an extra field", "slice": {"board": _slice()["board"], "generator": FIXTURES.inactive_generator(), "orders": FIXTURES.initial_orders(), "extra": 1}},
		{"name": "a slice that is not an object", "slice": "board"}
	]
	for case: Dictionary in bad_slices:
		var data: Dictionary = _world()
		data["dimensions"][SECOND_DIMENSION] = case["slice"]
		var world: WorldState = WorldState.new()
		if _load(context, world, data):
			failures.append("world slices: accepted %s." % case["name"])
		elif not world.error_message.contains(SECOND_DIMENSION):
			failures.append("world slices: the error for %s must name the dimension: %s" % [case["name"], world.error_message])
	var without_catalog: WorldState = WorldState.new()
	if without_catalog.load_data(_world(), null, context["generators"], context["orders"]):
		failures.append("world slices: loading without an item catalog must be rejected.")


func _test_exact_keys(context: Dictionary, failures: Array[String]) -> void:
	for key: Variant in _world().keys():
		var missing: Dictionary = _world()
		missing.erase(key)
		if _load(context, WorldState.new(), missing):
			failures.append("world keys: accepted a world without '%s'." % str(key))
	var extra: Dictionary = _world()
	extra["board"] = FIXTURES.empty_board()
	if _load(context, WorldState.new(), extra):
		failures.append("world keys: accepted an unexpected top-level field.")


func _test_failed_load_changes_nothing(context: Dictionary, failures: Array[String]) -> void:
	var world: WorldState = WorldState.new()
	if not _load(context, world, _world()):
		failures.append("world load: setup failed: %s" % world.error_message)
		return
	var before: Dictionary = world.to_data()
	var bad: Dictionary = _world()
	bad["dimensions"][SECOND_DIMENSION]["board"]["cells"] = [{"x": 0, "y": 0, "item_id": "mystery_item"}]
	if _load(context, world, bad) or world.to_data() != before:
		failures.append("world load: a rejected load must leave the previous world untouched.")
