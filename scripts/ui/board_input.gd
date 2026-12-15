extends RefCounted
class_name BoardInput

const INVALID_CELL: Vector2i = Vector2i(-1, -1)

var rules: BoardRules
var selected_position: Vector2i = INVALID_CELL
var drag_source: Vector2i = INVALID_CELL
var discard_confirmation_pending: bool = false
var grid_rect: Rect2 = Rect2()
var cell_size: float = 96.0
var cell_gap: float = 8.0
var _active_touch_index: int = -1
var _mouse_drag_active: bool = false
var drop_action: Callable
var discard_action: Callable
var activate_action: Callable


func _init(board_rules: BoardRules) -> void:
	rules = board_rules
	drop_action = rules.drop
	discard_action = rules.discard


func configure_grid(board_rect: Rect2, tile_size: float, gap: float) -> void:
	grid_rect = board_rect
	cell_size = tile_size
	cell_gap = gap


func select_cell(position: Vector2i) -> bool:
	if rules == null or rules.board == null:
		return false
	if not rules.board.contains_position(position.x, position.y):
		return false
	if rules.board.get_item_at(position.x, position.y).is_empty():
		return false
	selected_position = position
	return true


func begin_drag(position: Vector2i) -> bool:
	if not select_cell(position):
		return false
	drag_source = position
	discard_confirmation_pending = false
	return true


func release_drag(target: Variant) -> Dictionary:
	if drag_source == INVALID_CELL or rules == null:
		return _result("cancelled", "No item is being dragged.")
	var source: Vector2i = drag_source
	drag_source = INVALID_CELL
	if target == null or typeof(target) != TYPE_VECTOR2I:
		return _result("rejected", "Drop outside the board.")
	var target_position: Vector2i = target
	if not rules.board.contains_position(target_position.x, target_position.y):
		return _result("rejected", "Drop outside the board.")
	if target_position == source and _is_generator_cell(source) and activate_action.is_valid():
		return activate_action.call(source)
	var result: Dictionary = drop_action.call(source, target_position)
	if result.get("status") == "moved" or result.get("status") == "merged":
		selected_position = target_position
	return result


func cancel_drag() -> Dictionary:
	drag_source = INVALID_CELL
	return _result("cancelled", "Drag cancelled.")


func handle_focus_lost() -> Dictionary:
	_active_touch_index = -1
	_mouse_drag_active = false
	return cancel_drag()


func request_discard() -> bool:
	if rules == null or drag_source != INVALID_CELL or selected_position == INVALID_CELL:
		return false
	if rules.board.get_item_at(selected_position.x, selected_position.y).is_empty():
		selected_position = INVALID_CELL
		return false
	discard_confirmation_pending = true
	return true


func confirm_discard(confirmed: bool) -> Dictionary:
	if not discard_confirmation_pending:
		return _result("rejected", "No discard confirmation is pending.")
	discard_confirmation_pending = false
	if not confirmed:
		return _result("discard_cancelled", "Discard cancelled.")
	var result: Dictionary = discard_action.call(selected_position)
	if result.get("status") == "discarded":
		selected_position = INVALID_CELL
	return result


func handle_event(event: InputEvent, local_position: Vector2) -> Dictionary:
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return {"handled": false}
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event
		if touch.canceled:
			if touch.index == _active_touch_index:
				_active_touch_index = -1
				return _handled(cancel_drag())
			return {"handled": false}
		if touch.pressed:
			if _active_touch_index != -1 or _mouse_drag_active or not _begin_at(local_position):
				return {"handled": false}
			_active_touch_index = touch.index
			return {"handled": true, "status": "selected"}
		if touch.index == _active_touch_index:
			_active_touch_index = -1
			return _handled(release_drag(_cell_at(local_position)))
		return {"handled": false}

	if event is InputEventMouseButton:
		var mouse_button: InputEventMouseButton = event
		if mouse_button.button_index != MOUSE_BUTTON_LEFT:
			return {"handled": false}
		if mouse_button.pressed:
			if _mouse_drag_active or _active_touch_index != -1 or not _begin_at(local_position):
				return {"handled": false}
			_mouse_drag_active = true
			return {"handled": true, "status": "selected"}
		if _mouse_drag_active:
			_mouse_drag_active = false
			return _handled(release_drag(_cell_at(local_position)))

	return {"handled": false}


func _is_generator_cell(position: Vector2i) -> bool:
	if rules == null or rules.catalog == null:
		return false
	return rules.catalog.is_generator(rules.board.get_item_at(position.x, position.y))


func _begin_at(position: Vector2) -> bool:
	var cell: Variant = _cell_at(position)
	return typeof(cell) == TYPE_VECTOR2I and begin_drag(cell)


func _cell_at(position: Vector2) -> Variant:
	if not grid_rect.has_point(position) or cell_size <= 0.0:
		return null
	var relative: Vector2 = position - grid_rect.position
	var stride: float = cell_size + cell_gap
	var x: int = int(floor(relative.x / stride))
	var y: int = int(floor(relative.y / stride))
	if x < 0 or y < 0 or x >= rules.board.width or y >= rules.board.height:
		return null
	var in_cell: Vector2 = Vector2(fposmod(relative.x, stride), fposmod(relative.y, stride))
	if in_cell.x >= cell_size or in_cell.y >= cell_size:
		return null
	return Vector2i(x, y)


func _handled(action_result: Dictionary) -> Dictionary:
	var result: Dictionary = action_result.duplicate(true)
	result["handled"] = true
	return result


func _result(status: String, message: String) -> Dictionary:
	return {
		"status": status,
		"message": message,
		"position": INVALID_CELL,
		"item_id": ""
	}
