extends RefCounted
class_name NurseryTrayState

# Placeholder capacity until the director approves the tray size.
const TRAY_CAPACITY: int = 4
const EXPECTED_KEYS: Array[String] = ["slots"]
const SLOT_KEYS: Array[String] = ["item_id", "origin_dimension_id"]

var error_message: String = ""
var _slots: Array[Dictionary] = []
var _capacity: int = TRAY_CAPACITY

var slots: Array[Dictionary]:
	get:
		return _slots.duplicate(true)

var slot_count: int:
	get:
		return _slots.size()


func _init() -> void:
	reset()


func reset() -> void:
	_slots = []
	_capacity = TRAY_CAPACITY
	error_message = ""


func load_data(raw_state: Variant, capacity: int = TRAY_CAPACITY) -> bool:
	if typeof(raw_state) != TYPE_DICTIONARY:
		return _reject("Nursery tray must be an object.")
	var state: Dictionary = raw_state
	if not StateValidation.has_exact_keys(state, EXPECTED_KEYS):
		return _reject("Nursery tray has missing or unexpected fields.")
	if typeof(state["slots"]) != TYPE_ARRAY:
		return _reject("Nursery tray slots must be an array.")
	var raw_slots: Array = state["slots"]
	_capacity = clampi(capacity, TRAY_CAPACITY, 8)
	if raw_slots.size() > _capacity:
		return _reject("Nursery tray holds at most %d items." % _capacity)
	var candidate: Array[Dictionary] = []
	for raw_slot: Variant in raw_slots:
		if typeof(raw_slot) != TYPE_DICTIONARY:
			return _reject("Each nursery tray slot must be an object.")
		var slot: Dictionary = raw_slot
		if not StateValidation.has_exact_keys(slot, SLOT_KEYS):
			return _reject("Nursery tray slots require exactly item_id and origin_dimension_id.")
		if not StateValidation.is_id(slot["item_id"]) or not StateValidation.is_id(slot["origin_dimension_id"]):
			return _reject("Nursery tray slot ids must be snake_case.")
		candidate.append({
			"item_id": str(slot["item_id"]),
			"origin_dimension_id": str(slot["origin_dimension_id"])
		})
	_slots = candidate
	error_message = ""
	return true


func is_full() -> bool:
	return _slots.size() >= _capacity


# Appends an item; a full tray or an invalid id changes nothing.
func add_item(item_id: String, origin_dimension_id: String) -> bool:
	if not StateValidation.is_id(item_id) or not StateValidation.is_id(origin_dimension_id):
		return _reject("Nursery tray slot ids must be snake_case.")
	if is_full():
		return _reject("The nursery tray is full.")
	_slots.append({"item_id": item_id, "origin_dimension_id": origin_dimension_id})
	error_message = ""
	return true


func remove_item_at(index: int) -> bool:
	if index < 0 or index >= _slots.size():
		return _reject("There is no nursery tray slot at that position.")
	_slots.remove_at(index)
	error_message = ""
	return true


func to_data() -> Dictionary:
	return {"slots": _slots.duplicate(true)}


func _reject(message: String) -> bool:
	error_message = message
	return false
