extends RefCounted

const BOARD_SCRIPT_PATH: String = "res://scripts/game/board_state.gd"
const CATALOG_SCRIPT_PATH: String = "res://scripts/game/item_catalog.gd"


func run() -> Dictionary:
	var failures: Array[String] = []
	var board_script: Script = null
	var catalog_script: Script = null
	if ResourceLoader.exists(BOARD_SCRIPT_PATH):
		board_script = load(BOARD_SCRIPT_PATH) as Script
	if ResourceLoader.exists(CATALOG_SCRIPT_PATH):
		catalog_script = load(CATALOG_SCRIPT_PATH) as Script

	_test_default_board(board_script, failures)
	_test_supported_dimensions(board_script, failures)
	_test_invalid_dimensions(board_script, failures)
	_test_rejects_duplicate_cells_without_mutation(board_script, catalog_script, failures)
	_test_rejects_invalid_coordinates_and_ids(board_script, catalog_script, failures)
	_test_round_trips_valid_occupied_cells(board_script, catalog_script, failures)
	_test_maximum_size_board_round_trips_fully_occupied(board_script, catalog_script, failures)
	_test_find_remove_and_first_empty_helpers(board_script, catalog_script, failures)

	return {
		"tests_run": 8,
		"failures": failures
	}


func _test_maximum_size_board_round_trips_fully_occupied(
	board_script: Script,
	catalog_script: Script,
	failures: Array[String]
) -> void:
	var board: Variant = _new_board(board_script, failures, "maximum board")
	var catalog: Variant = _new_catalog(catalog_script, failures, "maximum board")
	if board == null or catalog == null:
		return
	var cells: Array[Dictionary] = []
	for y: int in range(7):
		for x: int in range(6):
			cells.append({"x": x, "y": y, "item_id": "moonflower_seed"})
	var payload: Dictionary = {"width": 6, "height": 7, "cells": cells}
	if not bool(board.call("load_data", payload, catalog)):
		failures.append("maximum board: a full 6 by 7 board was rejected: %s" % str(board.get("error_message")))
		return
	if board.call("to_data").get("cells", []).size() != 42 or board.call("first_empty_position") != Vector2i(-1, -1):
		failures.append("maximum board: a full board must keep 42 items and report no empty position.")
	var round_trip: Variant = board_script.new()
	if not bool(round_trip.call("load_data", JSON.parse_string(JSON.stringify(board.call("to_data"))), catalog)):
		failures.append("maximum board: the JSON round trip of a full board failed.")


func _test_find_remove_and_first_empty_helpers(
	board_script: Script,
	catalog_script: Script,
	failures: Array[String]
) -> void:
	var board: Variant = _new_board(board_script, failures, "board helpers")
	var catalog: Variant = _new_catalog(catalog_script, failures, "board helpers")
	if board == null or catalog == null:
		return
	board.call("set_item_at", 0, 0, "moonflower_seed", catalog)
	board.call("set_item_at", 2, 0, "moonflower_seed", catalog)
	board.call("set_item_at", 1, 1, "moonflower_seed", catalog)
	board.call("set_item_at", 3, 1, "moonflower_bloom", catalog)
	if board.call("find_item_positions", "moonflower_seed") != [Vector2i(0, 0), Vector2i(2, 0), Vector2i(1, 1)]:
		failures.append("board helpers: find_item_positions must list matching cells in row-major order.")
	if not board.call("find_item_positions", "moonflower_sprout").is_empty() or not board.call("find_item_positions", "").is_empty():
		failures.append("board helpers: absent or blank IDs must find nothing.")
	if board.call("first_empty_position") != Vector2i(1, 0):
		failures.append("board helpers: the first empty position must be the first row-major gap.")
	if board.call("remove_item_at", 2, 0) != "moonflower_seed" or board.call("get_item_at", 2, 0) != "":
		failures.append("board helpers: remove_item_at must return and clear the removed item.")
	var before: Dictionary = board.call("to_data")
	for bad_cell: Vector2i in [Vector2i(2, 0), Vector2i(-1, 0), Vector2i(9, 9)]:
		if board.call("remove_item_at", bad_cell.x, bad_cell.y) != "" or str(board.get("error_message")).is_empty():
			failures.append("board helpers: removing from an empty or outside cell %s must fail with an error." % str(bad_cell))
	if board.call("to_data") != before:
		failures.append("board helpers: failed removals must not change the board.")


func _test_default_board(board_script: Script, failures: Array[String]) -> void:
	var board: Variant = _new_board(board_script, failures, "default board")
	if board == null:
		return
	if int(board.get("width")) != 5 or int(board.get("height")) != 6:
		failures.append("default board: expected dimensions 5 by 6.")
		return
	var serialized: Variant = board.call("to_data")
	if typeof(serialized) != TYPE_DICTIONARY or serialized.get("cells") != []:
		failures.append("default board: expected all cells to be empty.")


func _test_supported_dimensions(board_script: Script, failures: Array[String]) -> void:
	var board: Variant = _new_board(board_script, failures, "supported dimensions")
	if board == null:
		return
	for dimensions: Vector2i in [Vector2i(3, 3), Vector2i(6, 7)]:
		if not bool(board.call("configure", dimensions.x, dimensions.y)):
			failures.append("supported dimensions: rejected %d by %d." % [dimensions.x, dimensions.y])
			return
		if int(board.get("width")) != dimensions.x or int(board.get("height")) != dimensions.y:
			failures.append("supported dimensions: configured dimensions were not retained.")
			return


func _test_invalid_dimensions(board_script: Script, failures: Array[String]) -> void:
	var board: Variant = _new_board(board_script, failures, "invalid dimensions")
	if board == null:
		return
	var invalid_dimensions: Array[Vector2i] = [
		Vector2i(2, 3),
		Vector2i(7, 3),
		Vector2i(3, 2),
		Vector2i(3, 8)
	]
	for dimensions: Vector2i in invalid_dimensions:
		if bool(board.call("configure", dimensions.x, dimensions.y)):
			failures.append("invalid dimensions: unexpectedly accepted %d by %d." % [dimensions.x, dimensions.y])
			return
		var error_message: Variant = board.get("error_message")
		if typeof(error_message) != TYPE_STRING or str(error_message).is_empty():
			failures.append("invalid dimensions: rejected configuration without an explicit error.")
			return
		if int(board.get("width")) != 5 or int(board.get("height")) != 6:
			failures.append("invalid dimensions: failure changed the existing board.")
			return


func _test_rejects_duplicate_cells_without_mutation(
	board_script: Script,
	catalog_script: Script,
	failures: Array[String]
) -> void:
	var board: Variant = _new_board(board_script, failures, "duplicate occupied cells")
	var catalog: Variant = _new_catalog(catalog_script, failures, "duplicate occupied cells")
	if board == null or catalog == null:
		return
	var duplicate_cells: Dictionary = {
		"width": 3,
		"height": 3,
		"cells": [
			{"x": 1, "y": 2, "item_id": "moonflower_seed"},
			{"x": 1, "y": 2, "item_id": "moonflower_sprout"}
		]
	}
	if bool(board.call("load_data", duplicate_cells, catalog)):
		failures.append("duplicate occupied cells: accepted two items at one coordinate.")
		return
	var error_message: Variant = board.get("error_message")
	if typeof(error_message) != TYPE_STRING or str(error_message).is_empty():
		failures.append("duplicate occupied cells: rejected data without an explicit error.")
		return
	var current_state: Dictionary = board.call("to_data")
	if int(board.get("width")) != 5 or current_state.get("cells") != []:
		failures.append("duplicate occupied cells: invalid load partially changed the board.")


func _test_rejects_invalid_coordinates_and_ids(
	board_script: Script,
	catalog_script: Script,
	failures: Array[String]
) -> void:
	var board: Variant = _new_board(board_script, failures, "invalid occupied cells")
	var catalog: Variant = _new_catalog(catalog_script, failures, "invalid occupied cells")
	if board == null or catalog == null:
		return
	var invalid_payloads: Array[Dictionary] = [
		{
			"width": 3,
			"height": 3,
			"cells": [{"x": 3, "y": 0, "item_id": "moonflower_seed"}]
		},
		{
			"width": 3,
			"height": 3,
			"cells": [{"x": 0, "y": 0, "item_id": "unknown_item"}]
		},
		{
			"width": 1.0e100,
			"height": 3,
			"cells": []
		},
		{
			"width": 3,
			"height": 3,
			"cells": [{"x": 1.0e100, "y": 0, "item_id": "moonflower_seed"}]
		}
	]
	for payload: Dictionary in invalid_payloads:
		if bool(board.call("load_data", payload, catalog)):
			failures.append("invalid occupied cells: accepted an out-of-range coordinate or unknown ID.")
			return
		var error_message: Variant = board.get("error_message")
		if typeof(error_message) != TYPE_STRING or str(error_message).is_empty():
			failures.append("invalid occupied cells: rejected data without an explicit error.")
			return


func _test_round_trips_valid_occupied_cells(
	board_script: Script,
	catalog_script: Script,
	failures: Array[String]
) -> void:
	var board: Variant = _new_board(board_script, failures, "valid occupied cells")
	var catalog: Variant = _new_catalog(catalog_script, failures, "valid occupied cells")
	if board == null or catalog == null:
		return
	var valid_payload: Dictionary = {
		"width": 3,
		"height": 4,
		"cells": [
			{"x": 2, "y": 3, "item_id": "moonflower_bloom"},
			{"x": 1, "y": 0, "item_id": "moonflower_seed"}
		]
	}
	if not bool(board.call("load_data", valid_payload, catalog)):
		failures.append("valid occupied cells: rejected valid state: %s" % str(board.get("error_message")))
		return
	if board.call("get_item_at", 1, 0) != "moonflower_seed":
		failures.append("valid occupied cells: item lookup returned the wrong item.")
		return
	var serialized: Dictionary = board.call("to_data")
	var serialized_cells: Array = serialized.get("cells", [])
	if serialized_cells.size() != 2 or serialized_cells[0].get("x") != 1:
		failures.append("valid occupied cells: serialization did not preserve row-major coordinates.")


func _new_board(board_script: Script, failures: Array[String], test_name: String) -> Variant:
	if board_script == null:
		failures.append("%s: BoardState implementation is not present yet." % test_name)
		return null
	var board: Variant = board_script.new()
	if typeof(board) != TYPE_OBJECT or not board.has_method("to_data"):
		failures.append("%s: BoardState must expose to_data()." % test_name)
		return null
	return board


func _new_catalog(catalog_script: Script, failures: Array[String], test_name: String) -> Variant:
	if catalog_script == null:
		failures.append("%s: ItemCatalog dependency is not present." % test_name)
		return null
	var catalog: Variant = catalog_script.new()
	if not bool(catalog.call("load_from_file")):
		failures.append("%s: could not load test catalog: %s" % [test_name, str(catalog.get("error_message"))])
		return null
	return catalog
