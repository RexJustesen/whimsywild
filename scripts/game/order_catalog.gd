extends RefCounted
class_name OrderCatalog

const DEFAULT_DATA_PATH: String = "res://data/orders.json"
const MAX_QUANTITY: int = 999
const MAX_REWARD: int = 1000000
const DELIVERY_BOARD: String = "dimension_board"
const DELIVERY_TRAY: String = "nursery_tray"
const DELIVERY_LOCATIONS: Array[String] = [DELIVERY_BOARD, DELIVERY_TRAY]

var error_message: String = ""
var _definitions_by_id: Dictionary = {}
var _definition_order: Array[String] = []


func load_from_file(item_catalog: ItemCatalog, path: String = DEFAULT_DATA_PATH) -> bool:
	_clear()
	if not FileAccess.file_exists(path):
		return _reject("Order definition file does not exist: %s" % path)
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return _reject(
			"Could not open order definition file %s: %s"
			% [path, error_string(FileAccess.get_open_error())]
		)
	var json_text: String = file.get_as_text()
	file.close()
	var parser: JSON = JSON.new()
	if parser.parse(json_text) != OK:
		return _reject(
			"Could not parse order definition file %s at line %d: %s"
			% [path, parser.get_error_line(), parser.get_error_message()]
		)
	return load_definitions(parser.data, item_catalog)


func load_definitions(raw_definitions: Variant, item_catalog: ItemCatalog) -> bool:
	_clear()
	if item_catalog == null:
		return _reject("A validated item catalog is required for order definitions.")
	if typeof(raw_definitions) != TYPE_ARRAY:
		return _reject("Order definitions must be a JSON array.")
	var raw_list: Array = raw_definitions
	if raw_list.is_empty():
		return _reject("At least one order definition is required.")

	for index: int in range(raw_list.size()):
		var raw_definition: Variant = raw_list[index]
		if typeof(raw_definition) != TYPE_DICTIONARY:
			return _reject("Order definition %d must be an object." % index)
		var definition: Dictionary = raw_definition
		for required_field: String in [
			"id", "requester_role", "required_items",
			"reward_currency_id", "reward_amount", "replacement_order_id"
		]:
			if not definition.has(required_field):
				return _reject("Order definition %d is missing '%s'." % [index, required_field])

		var order_id: String = _string_field(definition, "id")
		if order_id.is_empty():
			return _reject("Order definition %d must have a non-empty string id." % index)
		if _definitions_by_id.has(order_id):
			return _reject("Duplicate order ID '%s'." % order_id)
		var requester_role: String = _string_field(definition, "requester_role")
		if requester_role.is_empty():
			return _reject("Order '%s' must have a non-empty requester_role." % order_id)

		if typeof(definition["required_items"]) != TYPE_DICTIONARY:
			return _reject("Order '%s' required_items must be an object." % order_id)
		var raw_required: Dictionary = definition["required_items"]
		if raw_required.is_empty():
			return _reject("Order '%s' must require at least one item." % order_id)
		var required_items: Dictionary = {}
		for raw_item_id: Variant in raw_required:
			var item_id: String = str(raw_item_id)
			if not item_catalog.has_item(item_id) or item_catalog.is_fixture(item_id):
				return _reject("Order '%s' requires unknown or non-requestable item '%s'." % [order_id, item_id])
			var quantity: int = _bounded_integer(raw_required[raw_item_id], 1, MAX_QUANTITY)
			if quantity < 0:
				return _reject("Order '%s' quantity for '%s' must be a positive integer." % [order_id, item_id])
			required_items[item_id] = quantity

		var reward_currency_id: String = _string_field(definition, "reward_currency_id")
		if not EconomyState.KNOWN_CURRENCIES.has(reward_currency_id):
			return _reject("Order '%s' rewards unknown currency '%s'." % [order_id, reward_currency_id])
		var reward_amount: int = _bounded_integer(definition["reward_amount"], 1, MAX_REWARD)
		if reward_amount < 0:
			return _reject("Order '%s' reward_amount must be a positive integer." % order_id)

		var replacement: Variant = definition["replacement_order_id"]
		if replacement != null and (typeof(replacement) != TYPE_STRING or str(replacement).strip_edges().is_empty()):
			return _reject("Order '%s' replacement_order_id must be an order ID or null." % order_id)

		var dimension_id: String = ""
		if definition.has("dimension_id") and definition["dimension_id"] != null:
			if not _is_id(definition["dimension_id"]):
				return _reject("Order '%s' dimension_id must be a snake_case id." % order_id)
			dimension_id = str(definition["dimension_id"])
		var requester_character_id: String = ""
		if definition.has("requester_character_id") and definition["requester_character_id"] != null:
			if not _is_id(definition["requester_character_id"]):
				return _reject("Order '%s' requester_character_id must be a snake_case id." % order_id)
			requester_character_id = str(definition["requester_character_id"])
		var delivery_location: String = DELIVERY_BOARD
		if definition.has("delivery_location"):
			var location_value: Variant = definition["delivery_location"]
			if typeof(location_value) != TYPE_STRING or not DELIVERY_LOCATIONS.has(str(location_value)):
				return _reject("Order '%s' delivery_location must be dimension_board or nursery_tray." % order_id)
			delivery_location = str(location_value)

		var requires_upgrade_id: String = ""
		if definition.has("requires_upgrade_id") and definition["requires_upgrade_id"] != null:
			if not _is_id(definition["requires_upgrade_id"]):
				return _reject("Order '%s' requires_upgrade_id must be a snake_case id." % order_id)
			requires_upgrade_id = str(definition["requires_upgrade_id"])

		_definitions_by_id[order_id] = {
			"id": order_id,
			"requester_role": requester_role,
			"dimension_id": dimension_id,
			"requester_character_id": requester_character_id,
			"delivery_location": delivery_location,
			"required_items": required_items,
			"reward_currency_id": reward_currency_id,
			"reward_amount": reward_amount,
			"replacement_order_id": replacement,
			"requires_upgrade_id": requires_upgrade_id
		}
		_definition_order.append(order_id)

	for order_id: String in _definition_order:
		var replacement_value: Variant = _definitions_by_id[order_id]["replacement_order_id"]
		if replacement_value != null and not _definitions_by_id.has(str(replacement_value)):
			return _reject("Order '%s' references unknown replacement '%s'." % [order_id, str(replacement_value)])
	for order_id: String in _definition_order:
		var seen: Dictionary = {}
		var current: String = order_id
		while not current.is_empty():
			if seen.has(current):
				return _reject("Order replacement chain contains a cycle at '%s'." % current)
			seen[current] = true
			var following: Variant = _definitions_by_id[current]["replacement_order_id"]
			current = "" if following == null else str(following)
	error_message = ""
	return true


func has_order(order_id: String) -> bool:
	return _definitions_by_id.has(order_id)


func get_definition(order_id: String) -> Dictionary:
	if not _definitions_by_id.has(order_id):
		return {}
	return _definitions_by_id[order_id].duplicate(true)


func order_ids() -> Array[String]:
	return _definition_order.duplicate()


# An empty dimension_id keeps the single-chain behavior: the first order overall.
func initial_order_id(dimension_id: String = "") -> String:
	if dimension_id.is_empty():
		return "" if _definition_order.is_empty() else _definition_order[0]
	for order_id: String in _definition_order:
		if _definitions_by_id[order_id]["dimension_id"] == dimension_id:
			return order_id
	return ""


# Returns the next order after the most recently completed request in this saved chain.
func next_order_id(completed_order_ids: Array) -> String:
	var next_id: String = ""
	for order_id: Variant in completed_order_ids:
		var definition: Dictionary = get_definition(str(order_id))
		if definition.is_empty():
			continue
		var replacement: Variant = definition.get("replacement_order_id")
		if replacement != null and not completed_order_ids.has(str(replacement)):
			next_id = str(replacement)
	return next_id


func waiting_order_id(completed_order_ids: Array) -> String:
	var next_id: String = next_order_id(completed_order_ids)
	if next_id.is_empty():
		return ""
	var definition: Dictionary = get_definition(next_id)
	return next_id if not str(definition.get("requires_upgrade_id", "")).is_empty() else ""


func _is_id(value: Variant) -> bool:
	return typeof(value) == TYPE_STRING and ContentRegistry.is_valid_id(value)


func _string_field(definition: Dictionary, field: String) -> String:
	var value: Variant = definition.get(field)
	if typeof(value) != TYPE_STRING:
		return ""
	return str(value).strip_edges()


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


func _clear() -> void:
	_definitions_by_id.clear()
	_definition_order.clear()
	error_message = ""


func _reject(message: String) -> bool:
	_clear()
	error_message = message
	return false
