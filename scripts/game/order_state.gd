extends RefCounted
class_name OrderState

var error_message: String = ""
var _active_order_id: String = ""
var _completed_order_ids: Array[String] = []

var active_order_id: String:
	get:
		return _active_order_id

var completed_order_ids: Array[String]:
	get:
		return _completed_order_ids.duplicate()


# Starts with the catalog's initial order active and nothing completed.
func initialize(order_catalog: OrderCatalog) -> bool:
	if order_catalog == null or order_catalog.initial_order_id().is_empty():
		error_message = "An order catalog with at least one definition is required."
		return false
	_active_order_id = order_catalog.initial_order_id()
	_completed_order_ids = []
	error_message = ""
	return true


func load_data(raw_state: Variant, order_catalog: OrderCatalog = null) -> bool:
	if typeof(raw_state) != TYPE_DICTIONARY:
		return _reject("Order state must be an object.")
	var state: Dictionary = raw_state
	if state.size() != 2 or not state.has("active_order_id") or not state.has("completed_order_ids"):
		return _reject("Order state requires exactly active_order_id and completed_order_ids.")

	var active_value: Variant = state["active_order_id"]
	var candidate_active: String = ""
	if active_value != null:
		if typeof(active_value) != TYPE_STRING or str(active_value).strip_edges().is_empty():
			return _reject("active_order_id must be an order ID or null.")
		candidate_active = str(active_value)
	if typeof(state["completed_order_ids"]) != TYPE_ARRAY:
		return _reject("completed_order_ids must be an array.")
	var candidate_completed: Array[String] = []
	var seen: Dictionary = {}
	for raw_id: Variant in state["completed_order_ids"]:
		if typeof(raw_id) != TYPE_STRING or str(raw_id).strip_edges().is_empty():
			return _reject("Completed order IDs must be non-empty strings.")
		var order_id: String = str(raw_id)
		if seen.has(order_id):
			return _reject("Completed order '%s' is listed more than once." % order_id)
		seen[order_id] = true
		candidate_completed.append(order_id)
	if not candidate_active.is_empty() and seen.has(candidate_active):
		return _reject("Order '%s' cannot be both active and completed." % candidate_active)
	if order_catalog != null:
		for order_id: String in candidate_completed:
			if not order_catalog.has_order(order_id):
				return _reject("Completed order '%s' is not defined." % order_id)
		if not candidate_active.is_empty() and not order_catalog.has_order(candidate_active):
			return _reject("Active order '%s' is not defined." % candidate_active)
		if candidate_active.is_empty():
			var next_order_id: String = order_catalog.next_order_id(candidate_completed)
			if not next_order_id.is_empty() and order_catalog.waiting_order_id(candidate_completed).is_empty():
				return _reject("A non-gated replacement order must be active.")

	_active_order_id = candidate_active
	_completed_order_ids = candidate_completed
	error_message = ""
	return true


func is_completed(order_id: String) -> bool:
	return _completed_order_ids.has(order_id)


# Counts how many of an order's required items the board currently holds.
func missing_items(
	order_definition: Dictionary,
	board: BoardState
) -> Dictionary:
	var missing: Dictionary = {}
	var required: Dictionary = order_definition.get("required_items", {})
	for item_id: String in required:
		var needed: int = int(required[item_id])
		var held: int = board.find_item_positions(item_id).size()
		if held < needed:
			missing[item_id] = needed - held
	return missing


# All-or-nothing: the board, economy, and order state change only when the result
# status is "fulfilled". Callers pass staged copies and discard them otherwise.
func fulfill(
	order_id: String,
	order_catalog: OrderCatalog,
	board: BoardState,
	economy: EconomyState,
	installed_upgrade_ids: Array = []
) -> Dictionary:
	if order_catalog == null or not order_catalog.has_order(order_id):
		return _outcome("rejected", "That request does not exist.")
	if _completed_order_ids.has(order_id):
		return _outcome("already_completed", "That request is already complete.")
	if _active_order_id != order_id:
		return _outcome("rejected", "That request is not currently active.")
	var definition: Dictionary = order_catalog.get_definition(order_id)
	var missing: Dictionary = missing_items(definition, board)
	if not missing.is_empty():
		return _outcome("missing_items", "Missing items for this request.", missing)

	var reward_currency: String = str(definition["reward_currency_id"])
	var reward_amount: int = int(definition["reward_amount"])
	var required: Dictionary = definition["required_items"]
	var removed: Array[Vector2i] = []
	for item_id: String in required:
		var positions: Array[Vector2i] = board.find_item_positions(item_id)
		for index: int in range(int(required[item_id])):
			var position: Vector2i = positions[index]
			if board.remove_item_at(position.x, position.y) != item_id:
				return _outcome("rejected", "A required item could not be removed.")
			removed.append(position)
	if not economy.grant(reward_currency, reward_amount):
		return _outcome("rejected", economy.error_message)

	_completed_order_ids.append(order_id)
	var replacement: Variant = definition["replacement_order_id"]
	_active_order_id = ""
	if replacement != null:
		var next_definition: Dictionary = order_catalog.get_definition(str(replacement))
		var required_upgrade_id: String = str(next_definition.get("requires_upgrade_id", ""))
		if required_upgrade_id.is_empty() or installed_upgrade_ids.has(required_upgrade_id):
			_active_order_id = str(replacement)
	var result: Dictionary = _outcome(
		"fulfilled",
		"Earned %d %s." % [reward_amount, EconomyState.display_name(reward_currency)]
	)
	result["order_id"] = order_id
	result["reward_currency_id"] = reward_currency
	result["reward_amount"] = reward_amount
	result["removed_positions"] = removed
	return result


func release_waiting(order_catalog: OrderCatalog, installed_upgrade_ids: Array) -> bool:
	if not _active_order_id.is_empty() or order_catalog == null:
		return false
	var waiting_id: String = order_catalog.waiting_order_id(_completed_order_ids)
	if waiting_id.is_empty():
		return false
	var required_upgrade_id: String = str(
		order_catalog.get_definition(waiting_id).get("requires_upgrade_id", "")
	)
	if required_upgrade_id.is_empty() or not installed_upgrade_ids.has(required_upgrade_id):
		return false
	_active_order_id = waiting_id
	error_message = ""
	return true


func to_data() -> Dictionary:
	return {
		"active_order_id": null if _active_order_id.is_empty() else _active_order_id,
		"completed_order_ids": _completed_order_ids.duplicate()
	}


func _outcome(status: String, message: String, missing: Dictionary = {}) -> Dictionary:
	return {
		"status": status,
		"message": message,
		"position": Vector2i(-1, -1),
		"item_id": "",
		"missing": missing
	}


func _reject(message: String) -> bool:
	error_message = message
	return false
