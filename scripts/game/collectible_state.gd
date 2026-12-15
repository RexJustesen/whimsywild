extends RefCounted
class_name CollectibleState

const EXPECTED_KEYS: Array[String] = [
	"owned_collectible_ids", "discovery_order_by_id", "next_discovery_order"
]

var error_message: String = ""
var _owned_collectible_ids: Array[String] = []
var _discovery_order_by_id: Dictionary = {}
var _next_discovery_order: int = 1

var owned_collectible_ids: Array[String]:
	get:
		return _owned_collectible_ids.duplicate()

var discovery_order_by_id: Dictionary:
	get:
		return _discovery_order_by_id.duplicate()

# The strictly increasing counter that the next discovery will take.
var next_discovery_order: int:
	get:
		return _next_discovery_order


func _init() -> void:
	reset()


func reset() -> void:
	_owned_collectible_ids = []
	_discovery_order_by_id = {}
	_next_discovery_order = 1
	error_message = ""


func load_data(raw_state: Variant) -> bool:
	if typeof(raw_state) != TYPE_DICTIONARY:
		return _reject("Collectible state must be an object.")
	var state: Dictionary = raw_state
	if not StateValidation.has_exact_keys(state, EXPECTED_KEYS):
		return _reject("Collectible state has missing or unexpected fields.")
	var owned: Array[String] = []
	var list_error: String = StateValidation.read_id_list(
		state["owned_collectible_ids"], "owned_collectible_ids", StateValidation.MAX_ID_COUNT, owned
	)
	if not list_error.is_empty():
		return _reject(list_error)
	if typeof(state["discovery_order_by_id"]) != TYPE_DICTIONARY:
		return _reject("discovery_order_by_id must be an object.")
	var raw_orders: Dictionary = state["discovery_order_by_id"]
	if raw_orders.size() != owned.size():
		return _reject("discovery_order_by_id must list exactly the owned collectibles.")
	if not StateValidation.integer_in_range(state["next_discovery_order"], 1, StateValidation.MAX_COUNTER):
		return _reject("next_discovery_order must be a positive integer.")
	var next_order: int = int(state["next_discovery_order"])
	var orders: Dictionary = {}
	var used_orders: Dictionary = {}
	for collectible_id: String in owned:
		if not raw_orders.has(collectible_id):
			return _reject("Owned collectible '%s' has no discovery order." % collectible_id)
		var order_value: Variant = raw_orders[collectible_id]
		if not StateValidation.integer_in_range(order_value, 1, StateValidation.MAX_COUNTER):
			return _reject("Discovery order for '%s' must be a positive integer." % collectible_id)
		var order: int = int(order_value)
		if used_orders.has(order):
			return _reject("Discovery order %d is used more than once." % order)
		if order >= next_order:
			return _reject("next_discovery_order must be greater than every discovery order.")
		used_orders[order] = true
		orders[collectible_id] = order

	_owned_collectible_ids = owned
	_discovery_order_by_id = orders
	_next_discovery_order = next_order
	error_message = ""
	return true


func is_owned(collectible_id: String) -> bool:
	return _owned_collectible_ids.has(collectible_id)


func to_data() -> Dictionary:
	return {
		"owned_collectible_ids": _owned_collectible_ids.duplicate(),
		"discovery_order_by_id": _discovery_order_by_id.duplicate(),
		"next_discovery_order": _next_discovery_order
	}


func _reject(message: String) -> bool:
	error_message = message
	return false
