extends RefCounted
class_name BoardRules

const BoardStateScript = preload("res://scripts/game/board_state.gd")
const ItemCatalogScript = preload("res://scripts/game/item_catalog.gd")
const SEED_ID: String = "moonflower_seed"

var catalog: ItemCatalog
var board: BoardState


func _init(item_catalog: ItemCatalog, board_state: BoardState = null) -> void:
	catalog = item_catalog
	board = board_state if board_state != null else BoardStateScript.new()


func generate_seed() -> Dictionary:
	if catalog == null or board == null:
		return _result("rejected", "The board is not ready.")
	for y: int in range(board.height):
		for x: int in range(board.width):
			if board.get_item_at(x, y).is_empty():
				if not board.set_item_at(x, y, SEED_ID, catalog):
					return _result("rejected", board.error_message)
				return _result(
					"generated",
					"Moonflower seed generated at row %d, column %d." % [y + 1, x + 1],
					Vector2i(x, y),
					SEED_ID
				)
	return _result("board_full", "Merge or discard an item.")


func drop(source: Vector2i, target: Vector2i) -> Dictionary:
	if board == null or catalog == null:
		return _result("rejected", "The board is not ready.")
	if not board.contains_position(source.x, source.y):
		return _result("rejected", "The source is outside the board.")
	if not board.contains_position(target.x, target.y):
		return _result("rejected", "The target is outside the board.")
	if source == target:
		return _result("cancelled", "Move cancelled.")

	var source_id: String = board.get_item_at(source.x, source.y)
	if source_id.is_empty():
		return _result("rejected", "No item is present at the drag source.")
	var target_id: String = board.get_item_at(target.x, target.y)
	if target_id.is_empty():
		if not _apply_cells(source, target, source_id):
			return _result("rejected", board.error_message)
		return _result("moved", "Item moved.", target, source_id)

	if source_id != target_id:
		return _result("rejected", "Items do not match.")
	var definition: Dictionary = catalog.get_definition(source_id)
	var next_id_value: Variant = definition.get("next_id")
	if next_id_value == null:
		return _result("rejected", "Final-tier blooms cannot merge.")
	var merged_id: String = str(next_id_value)
	if not _apply_cells(source, target, merged_id):
		return _result("rejected", board.error_message)
	var merged_definition: Dictionary = catalog.get_definition(merged_id)
	var display_name: String = str(merged_definition.get("display_name", merged_id))
	return _result(
		"merged",
		"Merge! Created %s at the target cell." % display_name,
		target,
		merged_id
	)


func discard(position: Vector2i) -> Dictionary:
	if board == null or catalog == null:
		return _result("rejected", "The board is not ready.")
	if not board.contains_position(position.x, position.y):
		return _result("rejected", "The selected cell is outside the board.")
	var item_id: String = board.get_item_at(position.x, position.y)
	if item_id.is_empty():
		return _result("rejected", "Select an occupied cell before discarding.")
	if not _apply_cells(position, position, ""):
		return _result("rejected", board.error_message)
	return _result("discarded", "Item discarded.", position, item_id)


func _apply_cells(source: Vector2i, target: Vector2i, target_item_id: String) -> bool:
	var board_data: Dictionary = board.to_data()
	var remaining_cells: Array[Dictionary] = []
	for raw_record: Variant in board_data.get("cells", []):
		if typeof(raw_record) != TYPE_DICTIONARY:
			continue
		var record: Dictionary = raw_record
		var position: Vector2i = Vector2i(int(record["x"]), int(record["y"]))
		if position == source or position == target:
			continue
		remaining_cells.append(record.duplicate(true))
	if not target_item_id.is_empty():
		remaining_cells.append({
			"x": target.x,
			"y": target.y,
			"item_id": target_item_id
		})
	return board.load_data({
		"width": board.width,
		"height": board.height,
		"cells": remaining_cells
	}, catalog)


func _result(
	status: String,
	message: String,
	position: Vector2i = Vector2i(-1, -1),
	item_id: String = ""
) -> Dictionary:
	return {
		"status": status,
		"message": message,
		"position": position,
		"item_id": item_id
	}
