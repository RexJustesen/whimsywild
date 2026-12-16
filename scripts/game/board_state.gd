extends RefCounted
class_name BoardState

const DEFAULT_WIDTH: int = 5
const DEFAULT_HEIGHT: int = 6
const MIN_WIDTH: int = 3
const MAX_WIDTH: int = 6
const MIN_HEIGHT: int = 3
const MAX_HEIGHT: int = 7

var error_message: String = ""
var _width: int = DEFAULT_WIDTH
var _height: int = DEFAULT_HEIGHT
var _cells: Array[String] = []

var width: int:
	get:
		return _width

var height: int:
	get:
		return _height

var cells: Array[String]:
	get:
		return _cells.duplicate()


func _init() -> void:
	_reset_cells()


func configure(board_width: int = DEFAULT_WIDTH, board_height: int = DEFAULT_HEIGHT) -> bool:
	if not _dimensions_are_supported(board_width, board_height):
		return _reject(
			"Board dimensions must be %d–%d columns by %d–%d rows."
			% [MIN_WIDTH, MAX_WIDTH, MIN_HEIGHT, MAX_HEIGHT]
		)
	_width = board_width
	_height = board_height
	_reset_cells()
	error_message = ""
	return true


# With exclusivity and a dimension_id, every item must be allowed on that dimension's board.
func load_data(
	board_data: Variant, catalog: ItemCatalog,
	exclusivity: DimensionExclusivity = null, dimension_id: String = ""
) -> bool:
	if typeof(board_data) != TYPE_DICTIONARY:
		return _reject("Board state must be an object.")
	var state: Dictionary = board_data
	for required_field: String in ["width", "height", "cells"]:
		if not state.has(required_field):
			return _reject("Board state is missing required field '%s'." % required_field)

	var width_value: Variant = state["width"]
	var height_value: Variant = state["height"]
	if not _is_integer_value(width_value) or not _is_integer_value(height_value):
		return _reject("Board width and height must be integers.")
	if (
		float(width_value) < float(MIN_WIDTH)
		or float(width_value) > float(MAX_WIDTH)
		or float(height_value) < float(MIN_HEIGHT)
		or float(height_value) > float(MAX_HEIGHT)
	):
		return _reject("Saved board dimensions are outside the supported range.")
	var board_width: int = int(width_value)
	var board_height: int = int(height_value)
	if not _dimensions_are_supported(board_width, board_height):
		return _reject(
			"Saved board dimensions %d by %d are outside the supported range."
			% [board_width, board_height]
		)

	if typeof(state["cells"]) != TYPE_ARRAY:
		return _reject("Board cells must be an array of occupied-cell records.")
	if catalog == null:
		return _reject("A validated item catalog is required to load board contents.")

	var candidate_cells: Array[String] = []
	candidate_cells.resize(board_width * board_height)
	candidate_cells.fill("")
	var occupied_cells: Array = state["cells"]
	for record_index: int in range(occupied_cells.size()):
		var raw_record: Variant = occupied_cells[record_index]
		if typeof(raw_record) != TYPE_DICTIONARY:
			return _reject("Occupied-cell record %d must be an object." % record_index)
		var record: Dictionary = raw_record
		for required_field: String in ["x", "y", "item_id"]:
			if not record.has(required_field):
				return _reject(
					"Occupied-cell record %d is missing required field '%s'."
					% [record_index, required_field]
				)

		var x_value: Variant = record["x"]
		var y_value: Variant = record["y"]
		if not _is_integer_value(x_value) or not _is_integer_value(y_value):
			return _reject("Occupied-cell coordinates must be integers.")
		if (
			float(x_value) < 0.0
			or float(x_value) >= float(board_width)
			or float(y_value) < 0.0
			or float(y_value) >= float(board_height)
		):
			return _reject("Occupied-cell coordinate is outside the board.")
		var x: int = int(x_value)
		var y: int = int(y_value)

		var item_id_value: Variant = record["item_id"]
		if typeof(item_id_value) != TYPE_STRING or str(item_id_value).is_empty():
			return _reject("Occupied-cell item_id must be a non-empty string.")
		var item_id: String = str(item_id_value)
		if not catalog.has_item(item_id):
			return _reject("Occupied cell (%d, %d) references unknown item '%s'." % [x, y, item_id])
		if exclusivity != null and not exclusivity.allows_on_board(item_id, dimension_id):
			return _reject(
				"Occupied cell (%d, %d) holds '%s', which is not native to dimension '%s'."
				% [x, y, item_id, dimension_id]
			)

		var cell_index: int = _index_for(x, y, board_width)
		if not candidate_cells[cell_index].is_empty():
			return _reject("More than one item occupies coordinate (%d, %d)." % [x, y])
		candidate_cells[cell_index] = item_id

	_width = board_width
	_height = board_height
	_cells = candidate_cells
	error_message = ""
	return true


func set_item_at(x: int, y: int, item_id: String, catalog: ItemCatalog) -> bool:
	if not _contains_position(x, y):
		return _reject("Cell coordinate (%d, %d) is outside the board." % [x, y])
	if catalog == null or not catalog.has_item(item_id):
		return _reject("Cannot place unknown item '%s'." % item_id)
	var cell_index: int = _index_for(x, y, _width)
	if not _cells[cell_index].is_empty():
		return _reject("Cell coordinate (%d, %d) is already occupied." % [x, y])
	_cells[cell_index] = item_id
	error_message = ""
	return true


func remove_item_at(x: int, y: int) -> String:
	if not _contains_position(x, y):
		_reject("Cell coordinate (%d, %d) is outside the board." % [x, y])
		return ""
	var cell_index: int = _index_for(x, y, _width)
	var removed_id: String = _cells[cell_index]
	if removed_id.is_empty():
		_reject("Cell coordinate (%d, %d) is already empty." % [x, y])
		return ""
	_cells[cell_index] = ""
	error_message = ""
	return removed_id


func get_item_at(x: int, y: int) -> String:
	if not _contains_position(x, y):
		return ""
	return _cells[_index_for(x, y, _width)]


# Row-major positions of every cell holding item_id.
func find_item_positions(item_id: String) -> Array[Vector2i]:
	var positions: Array[Vector2i] = []
	if item_id.is_empty():
		return positions
	for y: int in range(_height):
		for x: int in range(_width):
			if _cells[_index_for(x, y, _width)] == item_id:
				positions.append(Vector2i(x, y))
	return positions


func first_empty_position() -> Vector2i:
	for y: int in range(_height):
		for x: int in range(_width):
			if _cells[_index_for(x, y, _width)].is_empty():
				return Vector2i(x, y)
	return Vector2i(-1, -1)


func contains_position(x: int, y: int) -> bool:
	return _contains_position(x, y)


func to_data() -> Dictionary:
	var occupied_cells: Array[Dictionary] = []
	for y: int in range(_height):
		for x: int in range(_width):
			var item_id: String = _cells[_index_for(x, y, _width)]
			if not item_id.is_empty():
				occupied_cells.append({
					"x": x,
					"y": y,
					"item_id": item_id
				})
	return {
		"width": _width,
		"height": _height,
		"cells": occupied_cells
	}


func _contains_position(x: int, y: int) -> bool:
	return x >= 0 and x < _width and y >= 0 and y < _height


func _dimensions_are_supported(board_width: int, board_height: int) -> bool:
	return (
		board_width >= MIN_WIDTH
		and board_width <= MAX_WIDTH
		and board_height >= MIN_HEIGHT
		and board_height <= MAX_HEIGHT
	)


func _is_integer_value(value: Variant) -> bool:
	if typeof(value) == TYPE_INT:
		return true
	if typeof(value) != TYPE_FLOAT:
		return false
	var number: float = float(value)
	return is_finite(number) and number == floor(number)


func _index_for(x: int, y: int, board_width: int) -> int:
	return y * board_width + x


func _reset_cells() -> void:
	_cells.resize(_width * _height)
	_cells.fill("")


func _reject(message: String) -> bool:
	error_message = message
	return false
