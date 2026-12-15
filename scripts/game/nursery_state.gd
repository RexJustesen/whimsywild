extends RefCounted
class_name NurseryState

const MAX_STAGE: int = 6
const MAX_DECOR_SLOTS: int = 64
const EXPECTED_KEYS: Array[String] = [
	"installed_upgrade_ids", "nursery_stage", "completed_upgrade_ids", "decor_slot_states"
]

var error_message: String = ""
var _installed_upgrade_ids: Array[String] = []
var _nursery_stage: int = 0
var _completed_upgrade_ids: Array[String] = []
var _decor_slot_states: Dictionary = {}

var installed_upgrade_ids: Array[String]:
	get:
		return _installed_upgrade_ids.duplicate()

var nursery_stage: int:
	get:
		return _nursery_stage

var completed_upgrade_ids: Array[String]:
	get:
		return _completed_upgrade_ids.duplicate()

var decor_slot_states: Dictionary:
	get:
		return _decor_slot_states.duplicate()


func _init() -> void:
	reset()


func reset() -> void:
	_installed_upgrade_ids = []
	_nursery_stage = 0
	_completed_upgrade_ids = []
	_decor_slot_states = {}
	error_message = ""


func load_data(raw_state: Variant) -> bool:
	if typeof(raw_state) != TYPE_DICTIONARY:
		return _reject("Nursery state must be an object.")
	var state: Dictionary = raw_state
	if not StateValidation.has_exact_keys(state, EXPECTED_KEYS):
		return _reject("Nursery state has missing or unexpected fields.")
	var installed: Array[String] = []
	var list_error: String = StateValidation.read_id_list(
		state["installed_upgrade_ids"], "installed_upgrade_ids", StateValidation.MAX_ID_COUNT, installed
	)
	if not list_error.is_empty():
		return _reject(list_error)
	if not StateValidation.integer_in_range(state["nursery_stage"], 0, MAX_STAGE):
		return _reject("nursery_stage must be an integer from 0 to %d." % MAX_STAGE)
	var completed: Array[String] = []
	list_error = StateValidation.read_id_list(
		state["completed_upgrade_ids"], "completed_upgrade_ids", StateValidation.MAX_ID_COUNT, completed
	)
	if not list_error.is_empty():
		return _reject(list_error)
	for upgrade_id: String in installed:
		if not completed.has(upgrade_id):
			return _reject("Installed upgrade '%s' is not in completed_upgrade_ids." % upgrade_id)
	if typeof(state["decor_slot_states"]) != TYPE_DICTIONARY:
		return _reject("decor_slot_states must be an object.")
	var raw_decor: Dictionary = state["decor_slot_states"]
	if raw_decor.size() > MAX_DECOR_SLOTS:
		return _reject("decor_slot_states has more than %d slots." % MAX_DECOR_SLOTS)
	var decor: Dictionary = {}
	for slot_id: Variant in raw_decor.keys():
		if not StateValidation.is_id(slot_id) or not StateValidation.is_id(raw_decor[slot_id]):
			return _reject("decor_slot_states must map snake_case slot ids to snake_case state ids.")
		decor[str(slot_id)] = str(raw_decor[slot_id])

	_installed_upgrade_ids = installed
	_nursery_stage = int(state["nursery_stage"])
	_completed_upgrade_ids = completed
	_decor_slot_states = decor
	error_message = ""
	return true


func is_upgrade_installed(upgrade_id: String) -> bool:
	return _installed_upgrade_ids.has(upgrade_id)


func to_data() -> Dictionary:
	return {
		"installed_upgrade_ids": _installed_upgrade_ids.duplicate(),
		"nursery_stage": _nursery_stage,
		"completed_upgrade_ids": _completed_upgrade_ids.duplicate(),
		"decor_slot_states": _decor_slot_states.duplicate()
	}


func _reject(message: String) -> bool:
	error_message = message
	return false
