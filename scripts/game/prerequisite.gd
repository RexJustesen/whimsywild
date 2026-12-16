extends RefCounted
class_name Prerequisite

# Pure prerequisite rules (specs/004-worldbuilding-bible/contracts/prerequisite.schema.json).
# Evaluation reads only a plain Dictionary snapshot with these keys:
#   completed_quest_ids, completed_scene_ids, installed_upgrade_ids, unlocked_dimension_ids: Array of IDs
#   balances: Dictionary of currency ID -> int
#   milestone_completion: Array of bool, indexed by milestone

const TYPE_COMPLETED_QUEST: String = "completed_quest"
const TYPE_COMPLETED_SCENE: String = "completed_scene"
const TYPE_COMPLETED_ORDER: String = "completed_order"
const TYPE_INSTALLED_UPGRADE: String = "installed_upgrade"
const TYPE_UNLOCKED_DIMENSION: String = "unlocked_dimension"
const TYPE_BALANCE_AT_LEAST: String = "balance_at_least"
const TYPE_MILESTONE_COMPLETE: String = "milestone_complete"

const TYPES: Array[String] = [
	TYPE_COMPLETED_QUEST, TYPE_COMPLETED_SCENE, TYPE_COMPLETED_ORDER, TYPE_INSTALLED_UPGRADE,
	TYPE_UNLOCKED_DIMENSION, TYPE_BALANCE_AT_LEAST, TYPE_MILESTONE_COMPLETE
]
const ALLOWED_FIELDS: Array[String] = ["type", "target_id", "currency_id", "amount", "index"]
const MAX_AMOUNT: int = 1000000

# Snapshot key that holds the IDs for each target-based prerequisite type.
const SNAPSHOT_KEYS: Dictionary = {
	TYPE_COMPLETED_QUEST: "completed_quest_ids",
	TYPE_COMPLETED_SCENE: "completed_scene_ids",
	TYPE_COMPLETED_ORDER: "completed_order_ids",
	TYPE_INSTALLED_UPGRADE: "installed_upgrade_ids",
	TYPE_UNLOCKED_DIMENSION: "unlocked_dimension_ids"
}


# Returns an empty string when the record is valid, otherwise the reason it is not.
static func validate(record: Variant) -> String:
	if typeof(record) != TYPE_DICTIONARY:
		return "Prerequisite must be an object."
	var prerequisite: Dictionary = record
	for key: Variant in prerequisite:
		if typeof(key) != TYPE_STRING or not ALLOWED_FIELDS.has(str(key)):
			return "Prerequisite has unsupported field '%s'." % str(key)
	var type_value: Variant = prerequisite.get("type")
	if typeof(type_value) != TYPE_STRING or not TYPES.has(str(type_value)):
		return "Prerequisite has unsupported type '%s'." % str(type_value)
	var type: String = str(type_value)
	if SNAPSHOT_KEYS.has(type):
		return _validate_target(prerequisite, type)
	if type == TYPE_BALANCE_AT_LEAST:
		return _validate_balance(prerequisite)
	return _validate_milestone(prerequisite)


# Returns an empty string when every record in the list is valid.
static func validate_list(value: Variant) -> String:
	if typeof(value) != TYPE_ARRAY:
		return "Prerequisites must be an array."
	var records: Array = value
	for record: Variant in records:
		var problem: String = validate(record)
		if not problem.is_empty():
			return problem
	return ""


# Returns a copy with numeric fields converted to int; the record must already be valid.
static func normalized(record: Dictionary) -> Dictionary:
	var copy: Dictionary = record.duplicate(true)
	for field: String in ["amount", "index"]:
		if copy.has(field):
			copy[field] = int(copy[field])
	return copy


# Returns the snapshot-independent ID the record points at as {"type": String, "id": String},
# or an empty Dictionary for types without a target ID.
static func target_of(record: Dictionary) -> Dictionary:
	var type: String = str(record.get("type", ""))
	if not SNAPSHOT_KEYS.has(type):
		return {}
	return {"type": type, "id": str(record.get("target_id", ""))}


static func evaluate(record: Variant, state: Dictionary) -> bool:
	if not validate(record).is_empty():
		return false
	var prerequisite: Dictionary = record
	var type: String = str(prerequisite["type"])
	if SNAPSHOT_KEYS.has(type):
		return _snapshot_ids(state, str(SNAPSHOT_KEYS[type])).has(str(prerequisite["target_id"]))
	if type == TYPE_BALANCE_AT_LEAST:
		return _balance(state, str(prerequisite["currency_id"])) >= int(prerequisite["amount"])
	return _milestone_complete(state, int(prerequisite["index"]))


# True when every prerequisite holds; an empty list always holds.
static func evaluate_all(records: Variant, state: Dictionary) -> bool:
	if typeof(records) != TYPE_ARRAY:
		return false
	var list: Array = records
	for record: Variant in list:
		if not evaluate(record, state):
			return false
	return true


# graph maps a node ID to the Array of node IDs it depends on. Returns the node IDs along the
# first cycle found (first and last entries are equal), or an empty array when acyclic.
static func find_cycle(graph: Dictionary) -> Array[String]:
	var finished: Dictionary = {}
	var path: Array[String] = []
	var on_path: Dictionary = {}
	var node_ids: Array = graph.keys()
	node_ids.sort()
	for node_key: Variant in node_ids:
		var cycle: Array[String] = _walk(str(node_key), graph, finished, on_path, path)
		if not cycle.is_empty():
			return cycle
	return []


static func _walk(
	node_id: String, graph: Dictionary, finished: Dictionary, on_path: Dictionary, path: Array[String]
) -> Array[String]:
	if finished.has(node_id):
		return []
	if on_path.has(node_id):
		var cycle: Array[String] = path.slice(path.find(node_id))
		cycle.append(node_id)
		return cycle
	on_path[node_id] = true
	path.append(node_id)
	var dependencies: Variant = graph.get(node_id, [])
	if typeof(dependencies) == TYPE_ARRAY:
		var list: Array = dependencies
		for dependency: Variant in list:
			var cycle: Array[String] = _walk(str(dependency), graph, finished, on_path, path)
			if not cycle.is_empty():
				return cycle
	path.pop_back()
	on_path.erase(node_id)
	finished[node_id] = true
	return []


static func _validate_target(prerequisite: Dictionary, type: String) -> String:
	var target: Variant = prerequisite.get("target_id")
	if not ContentRegistry.is_valid_id(target):
		return "Prerequisite '%s' needs a stable target_id." % type
	return ""


static func _validate_balance(prerequisite: Dictionary) -> String:
	var currency: Variant = prerequisite.get("currency_id")
	if typeof(currency) != TYPE_STRING or not EconomyState.KNOWN_CURRENCIES.has(str(currency)):
		return "Prerequisite 'balance_at_least' has unknown currency '%s'." % str(currency)
	if ContentRegistry.bounded_integer(prerequisite.get("amount"), 1, MAX_AMOUNT) < 0:
		return "Prerequisite 'balance_at_least' amount must be a positive integer."
	return ""


static func _validate_milestone(prerequisite: Dictionary) -> String:
	if ContentRegistry.bounded_integer(prerequisite.get("index"), 0, ProgressState.MILESTONE_COUNT - 1) < 0:
		return "Prerequisite 'milestone_complete' index must be an integer from 0 to %d." % (ProgressState.MILESTONE_COUNT - 1)
	return ""


static func _snapshot_ids(state: Dictionary, key: String) -> Array:
	var value: Variant = state.get(key, [])
	return value if typeof(value) == TYPE_ARRAY else []


static func _balance(state: Dictionary, currency_id: String) -> int:
	var balances: Variant = state.get("balances", {})
	if typeof(balances) != TYPE_DICTIONARY:
		return 0
	var value: Variant = (balances as Dictionary).get(currency_id, 0)
	if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
		return 0
	return int(value)


static func _milestone_complete(state: Dictionary, index: int) -> bool:
	var value: Variant = state.get("milestone_completion", [])
	if typeof(value) != TYPE_ARRAY:
		return false
	var milestones: Array = value
	return index < milestones.size() and milestones[index] == true
