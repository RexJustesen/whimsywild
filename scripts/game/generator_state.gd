extends RefCounted
class_name GeneratorState

const INVALID_CELL: Vector2i = Vector2i(-1, -1)
const MAX_LEVEL: int = 1000
const MAX_COOLDOWN_SECONDS: int = 86400

var error_message: String = ""
var _generator_id: String = ""
var _level: int = 1
var _remaining_cooldown_seconds: int = 0
var _active: bool = false
var _elapsed_fraction: float = 0.0

var generator_id: String:
	get:
		return _generator_id

var level: int:
	get:
		return _level

var remaining_cooldown_seconds: int:
	get:
		return _remaining_cooldown_seconds

var active: bool:
	get:
		return _active


# Starts an unplaced generator using the catalog's default definition.
func initialize(generator_catalog: GeneratorCatalog) -> bool:
	if generator_catalog == null or generator_catalog.default_generator_id().is_empty():
		return _reject("A generator catalog with at least one definition is required.")
	var definition: Dictionary = generator_catalog.get_definition(generator_catalog.default_generator_id())
	_generator_id = str(definition["id"])
	_level = int(definition["level"])
	_remaining_cooldown_seconds = 0
	_elapsed_fraction = 0.0
	_active = false
	error_message = ""
	return true


# Puts the generator's board item in the first empty cell. Never overwrites an item.
func place_on_board(
	board: BoardState,
	item_catalog: ItemCatalog,
	generator_catalog: GeneratorCatalog
) -> Dictionary:
	if _generator_id.is_empty() or generator_catalog == null or not generator_catalog.has_generator(_generator_id):
		return {"ok": false, "position": INVALID_CELL, "error": "The generator definition is unavailable."}
	if _active:
		return {"ok": false, "position": INVALID_CELL, "error": "The generator is already on the board."}
	var definition: Dictionary = generator_catalog.get_definition(_generator_id)
	var position: Vector2i = board.first_empty_position()
	if position == INVALID_CELL:
		return {
			"ok": false,
			"position": INVALID_CELL,
			"error": "The board is full, so the generator cannot be added without overwriting an item."
		}
	if not board.set_item_at(position.x, position.y, str(definition["board_item_id"]), item_catalog):
		return {"ok": false, "position": INVALID_CELL, "error": board.error_message}
	_active = true
	error_message = ""
	return {"ok": true, "position": position, "error": ""}


func load_data(raw_state: Variant, generator_catalog: GeneratorCatalog = null) -> bool:
	if typeof(raw_state) != TYPE_DICTIONARY:
		return _reject("Generator state must be an object.")
	var state: Dictionary = raw_state
	var expected_keys: Array[String] = [
		"generator_id", "level", "remaining_cooldown_seconds", "active"
	]
	if state.size() != expected_keys.size():
		return _reject("Generator state has missing or unexpected fields.")
	for key: String in expected_keys:
		if not state.has(key):
			return _reject("Generator state is missing '%s'." % key)

	if typeof(state["generator_id"]) != TYPE_STRING or str(state["generator_id"]).strip_edges().is_empty():
		return _reject("generator_id must be a non-empty string.")
	var candidate_id: String = str(state["generator_id"])
	if generator_catalog != null and not generator_catalog.has_generator(candidate_id):
		return _reject("Generator state references unknown generator '%s'." % candidate_id)
	var candidate_level: int = _bounded_integer(state["level"], 1, MAX_LEVEL)
	if candidate_level < 0:
		return _reject("Generator level must be a positive integer.")
	var candidate_cooldown: int = _bounded_integer(
		state["remaining_cooldown_seconds"], 0, MAX_COOLDOWN_SECONDS
	)
	if candidate_cooldown < 0:
		return _reject("remaining_cooldown_seconds must be a nonnegative integer.")
	if typeof(state["active"]) != TYPE_BOOL:
		return _reject("Generator active must be a boolean.")

	_generator_id = candidate_id
	_level = candidate_level
	_remaining_cooldown_seconds = candidate_cooldown
	_active = bool(state["active"])
	_elapsed_fraction = 0.0
	error_message = ""
	return true


# Empty string when the board agrees with this state; otherwise the reason it does not.
func check_board(
	board: BoardState,
	item_catalog: ItemCatalog,
	generator_catalog: GeneratorCatalog
) -> String:
	var generator_positions: Array[Vector2i] = []
	for y: int in range(board.height):
		for x: int in range(board.width):
			var item_id: String = board.get_item_at(x, y)
			if not item_id.is_empty() and item_catalog.is_generator(item_id):
				generator_positions.append(Vector2i(x, y))
	if not _active:
		if not generator_positions.is_empty():
			return "A generator is on the board but the generator state is inactive."
		return ""
	var definition: Dictionary = generator_catalog.get_definition(_generator_id)
	if definition.is_empty():
		return "The active generator has no definition."
	if generator_positions.size() != 1:
		return "An active generator requires exactly one generator item on the board; found %d." % generator_positions.size()
	var found_id: String = board.get_item_at(generator_positions[0].x, generator_positions[0].y)
	if found_id != str(definition["board_item_id"]):
		return "The generator item on the board does not match generator '%s'." % _generator_id
	return ""


func find_position(board: BoardState, generator_catalog: GeneratorCatalog) -> Vector2i:
	if not _active or generator_catalog == null:
		return INVALID_CELL
	var definition: Dictionary = generator_catalog.get_definition(_generator_id)
	if definition.is_empty():
		return INVALID_CELL
	var positions: Array[Vector2i] = board.find_item_positions(str(definition["board_item_id"]))
	return INVALID_CELL if positions.size() != 1 else positions[0]


# Activates the generator. Nothing is mutated unless the result status is "generated".
func activate(
	generator_catalog: GeneratorCatalog,
	rules: BoardRules,
	economy: EconomyState,
	position: Vector2i = INVALID_CELL,
	extra_output: int = 0
) -> Dictionary:
	var definition: Dictionary = generator_catalog.get_definition(_generator_id) if generator_catalog != null else {}
	if definition.is_empty():
		return _outcome("rejected", "The generator definition is unavailable.")
	if not _active:
		return _outcome("rejected", "The generator is not on the board.")
	var generator_position: Vector2i = find_position(rules.board, generator_catalog)
	if generator_position == INVALID_CELL:
		return _outcome("rejected", "The generator could not be found on the board.")
	if position != INVALID_CELL and position != generator_position:
		return _outcome("rejected", "That item is not the generator.")
	if _remaining_cooldown_seconds > 0:
		return _outcome("rejected", "The generator is recharging (%d s)." % _remaining_cooldown_seconds)
	if not rules.has_empty_cell():
		return _outcome("board_full", "Merge or discard an item.")
	var cost: int = int(definition["activation_cost"])
	if cost > 0 and not economy.can_afford(EconomyState.DEFAULT_CURRENCY, cost):
		return _outcome("rejected", "Not enough marks to activate the generator.")

	var produced: Dictionary = rules.produce_item(str(definition["output_item_id"]))
	if produced.get("status") != "generated":
		return produced
	var additional_positions: Array[Vector2i] = []
	for _index: int in range(clampi(extra_output, 0, 2)):
		if not rules.has_empty_cell():
			break
		var additional: Dictionary = rules.produce_item(str(definition["output_item_id"]))
		if additional.get("status") != "generated":
			return _outcome("rejected", "The generator could not place its additional output.")
		additional_positions.append(additional["position"])
	if cost > 0 and not economy.spend(EconomyState.DEFAULT_CURRENCY, cost):
		return _outcome("rejected", economy.error_message)
	_remaining_cooldown_seconds = int(definition["cooldown_seconds"])
	_elapsed_fraction = 0.0
	produced["generator_position"] = generator_position
	produced["additional_positions"] = additional_positions
	return produced


# Transient cooldown countdown; the whole-second remainder is what snapshots record.
func advance_time(seconds: float) -> void:
	if _remaining_cooldown_seconds <= 0 or seconds <= 0.0:
		return
	_elapsed_fraction += seconds
	var whole_seconds: int = int(floor(_elapsed_fraction))
	if whole_seconds > 0:
		_elapsed_fraction -= float(whole_seconds)
		_remaining_cooldown_seconds = maxi(0, _remaining_cooldown_seconds - whole_seconds)


func to_data() -> Dictionary:
	return {
		"generator_id": _generator_id,
		"level": _level,
		"remaining_cooldown_seconds": _remaining_cooldown_seconds,
		"active": _active
	}


func _outcome(status: String, message: String) -> Dictionary:
	return {
		"status": status,
		"message": message,
		"position": INVALID_CELL,
		"item_id": ""
	}


# Returns -1 when value is not an integer within [minimum, maximum].
func _bounded_integer(value: Variant, minimum: int, maximum: int) -> int:
	if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
		return -1
	var number: float = float(value)
	if not is_finite(number) or number != floor(number):
		return -1
	if number < float(minimum) or number > float(maximum):
		return -1
	return int(number)


func _reject(message: String) -> bool:
	error_message = message
	return false
