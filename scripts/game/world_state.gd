extends RefCounted
class_name WorldState

# One board, generator, and order chain per dimension that has been entered, plus the
# dimension bookkeeping and the nursery tray. Gameplay code works on the active slice.

const DEFAULT_DIMENSION_ID: String = "verdant_hollow"
const DEFAULT_LEGACY_DIMENSION_ID: String = "verdant_hollow"
const DEFAULT_HUB_ID: String = "nursery"
const EXPECTED_KEYS: Array[String] = [
	"active_dimension_id", "unlocked_dimension_ids", "visited_dimension_ids",
	"current_story_chapter_id", "dimensions", "nursery_tray"
]
const DIMENSION_KEYS: Array[String] = ["board", "generator", "orders"]

var error_message: String = ""
var _dimension: DimensionState = DimensionState.new()
var _slices: Dictionary = {}
var _tray: NurseryTrayState = NurseryTrayState.new()

var active_dimension_id: String:
	get:
		return _dimension.active_dimension_id

var unlocked_dimension_ids: Array[String]:
	get:
		return _dimension.unlocked_dimension_ids

var visited_dimension_ids: Array[String]:
	get:
		return _dimension.visited_dimension_ids

var current_story_chapter_id: String:
	get:
		return _dimension.current_story_chapter_id


# Starts a world with one unlocked, visited, active dimension that owns the given state.
func start(
	dimension_id: String, board: BoardState, generator: GeneratorState, orders: OrderState
) -> bool:
	var candidate: DimensionState = DimensionState.new()
	if not candidate.initialize(dimension_id):
		return _reject(candidate.error_message)
	if board == null or generator == null or orders == null:
		return _reject("A dimension needs a board, generator, and order state.")
	_dimension = candidate
	_slices = {dimension_id: {"board": board, "generator": generator, "orders": orders}}
	_tray = NurseryTrayState.new()
	error_message = ""
	return true


func load_data(
	raw_state: Variant,
	item_catalog: ItemCatalog,
	generator_catalog: GeneratorCatalog,
	order_catalog: OrderCatalog,
	exclusivity: DimensionExclusivity = null,
	tray_capacity: int = NurseryTrayState.TRAY_CAPACITY
) -> bool:
	if typeof(raw_state) != TYPE_DICTIONARY:
		return _reject("World state must be an object.")
	var state: Dictionary = raw_state
	if not StateValidation.has_exact_keys(state, EXPECTED_KEYS):
		return _reject("World state has missing or unexpected fields.")
	var candidate_dimension: DimensionState = DimensionState.new()
	if not candidate_dimension.load_data({
		"active_dimension_id": state["active_dimension_id"],
		"unlocked_dimension_ids": state["unlocked_dimension_ids"],
		"visited_dimension_ids": state["visited_dimension_ids"],
		"current_story_chapter_id": state["current_story_chapter_id"]
	}):
		return _reject(candidate_dimension.error_message)
	if typeof(state["dimensions"]) != TYPE_DICTIONARY:
		return _reject("World dimensions must be an object.")
	var raw_dimensions: Dictionary = state["dimensions"]
	if raw_dimensions.size() > DimensionState.MAX_DIMENSIONS:
		return _reject("World has more than %d dimensions." % DimensionState.MAX_DIMENSIONS)
	var candidate_slices: Dictionary = {}
	for dimension_key: Variant in raw_dimensions.keys():
		if not StateValidation.is_id(dimension_key):
			return _reject("Dimension ids must be snake_case ids.")
		var dimension_id: String = str(dimension_key)
		if not candidate_dimension.is_visited(dimension_id):
			return _reject("Dimension '%s' has state but has not been visited." % dimension_id)
		var slice: Variant = _load_slice(
			dimension_id, raw_dimensions[dimension_key], item_catalog, generator_catalog, order_catalog, exclusivity
		)
		if typeof(slice) != TYPE_DICTIONARY:
			return false
		candidate_slices[dimension_id] = slice
	if not candidate_slices.has(candidate_dimension.active_dimension_id):
		return _reject("The active dimension '%s' has no board state." % candidate_dimension.active_dimension_id)
	var candidate_tray: NurseryTrayState = NurseryTrayState.new()
	if not candidate_tray.load_data(state["nursery_tray"], tray_capacity):
		return _reject(candidate_tray.error_message)

	_dimension = candidate_dimension
	_slices = candidate_slices
	_tray = candidate_tray
	error_message = ""
	return true


func has_dimension(dimension_id: String) -> bool:
	return _slices.has(dimension_id)


func dimension_ids() -> Array[String]:
	var result: Array[String] = []
	for dimension_id: Variant in _slices.keys():
		result.append(str(dimension_id))
	return result


func is_unlocked(dimension_id: String) -> bool:
	return _dimension.is_unlocked(dimension_id)


func is_visited(dimension_id: String) -> bool:
	return _dimension.is_visited(dimension_id)


# The slice accessors return the live state so staged copies can be changed in place;
# they return null for a dimension that has not been entered.
func board_for(dimension_id: String) -> BoardState:
	return _slice_state(dimension_id, "board") as BoardState


func generator_for(dimension_id: String) -> GeneratorState:
	return _slice_state(dimension_id, "generator") as GeneratorState


func orders_for(dimension_id: String) -> OrderState:
	return _slice_state(dimension_id, "orders") as OrderState


func active_board() -> BoardState:
	return board_for(active_dimension_id)


func active_generator() -> GeneratorState:
	return generator_for(active_dimension_id)


func active_orders() -> OrderState:
	return orders_for(active_dimension_id)


func tray() -> NurseryTrayState:
	return _tray


func set_tray_capacity(capacity: int) -> bool:
	if not _tray.load_data(_tray.to_data(), capacity):
		return _reject(_tray.error_message)
	return true


func unlock_dimension(dimension_id: String) -> bool:
	if not _dimension.unlock(dimension_id):
		return _reject(_dimension.error_message)
	return true


# First entry: the dimension must be unlocked and have no slice yet. The new slice becomes active.
func enter_dimension(
	dimension_id: String, board: BoardState, generator: GeneratorState, orders: OrderState
) -> bool:
	if _slices.has(dimension_id):
		return _reject("Dimension '%s' has already been entered." % dimension_id)
	if board == null or generator == null or orders == null:
		return _reject("A dimension needs a board, generator, and order state.")
	if not _dimension.mark_visited(dimension_id) or not _dimension.activate(dimension_id):
		return _reject(_dimension.error_message)
	_slices[dimension_id] = {"board": board, "generator": generator, "orders": orders}
	return true


# Returns to a dimension that has been entered; its slice is untouched.
func activate_dimension(dimension_id: String) -> bool:
	if not _slices.has(dimension_id):
		return _reject("Dimension '%s' has not been entered." % dimension_id)
	if not _dimension.activate(dimension_id):
		return _reject(_dimension.error_message)
	return true


func set_current_story_chapter(chapter_id: String) -> bool:
	if not _dimension.set_current_story_chapter(chapter_id):
		return _reject(_dimension.error_message)
	return true


func to_data() -> Dictionary:
	var dimensions: Dictionary = {}
	for dimension_id: Variant in _slices.keys():
		var slice: Dictionary = _slices[dimension_id]
		dimensions[dimension_id] = {
			"board": (slice["board"] as BoardState).to_data(),
			"generator": (slice["generator"] as GeneratorState).to_data(),
			"orders": (slice["orders"] as OrderState).to_data()
		}
	var data: Dictionary = _dimension.to_data()
	data["dimensions"] = dimensions
	data["nursery_tray"] = _tray.to_data()
	return data


func _load_slice(
	dimension_id: String,
	raw_slice: Variant,
	item_catalog: ItemCatalog,
	generator_catalog: GeneratorCatalog,
	order_catalog: OrderCatalog,
	exclusivity: DimensionExclusivity
) -> Variant:
	if item_catalog == null:
		_reject("A validated item catalog is required to load a world.")
		return null
	if typeof(raw_slice) != TYPE_DICTIONARY or not StateValidation.has_exact_keys(raw_slice, DIMENSION_KEYS):
		_reject("Dimension '%s' requires exactly board, generator, and orders." % dimension_id)
		return null
	var slice_data: Dictionary = raw_slice
	var board: BoardState = BoardState.new()
	if not board.load_data(slice_data["board"], item_catalog, exclusivity, dimension_id):
		_reject("Invalid saved board for '%s': %s" % [dimension_id, board.error_message])
		return null
	var generator: GeneratorState = GeneratorState.new()
	if not generator.load_data(slice_data["generator"], generator_catalog):
		_reject("Invalid saved generator for '%s': %s" % [dimension_id, generator.error_message])
		return null
	var orders: OrderState = OrderState.new()
	if not orders.load_data(slice_data["orders"], order_catalog):
		_reject("Invalid saved orders for '%s': %s" % [dimension_id, orders.error_message])
		return null
	if generator_catalog != null:
		var board_error: String = generator.check_board(board, item_catalog, generator_catalog)
		if not board_error.is_empty():
			_reject("Invalid saved generator for '%s': %s" % [dimension_id, board_error])
			return null
	return {"board": board, "generator": generator, "orders": orders}


func _slice_state(dimension_id: String, key: String) -> Variant:
	if not _slices.has(dimension_id):
		return null
	return (_slices[dimension_id] as Dictionary)[key]


func _reject(message: String) -> bool:
	error_message = message
	return false
