extends RefCounted
class_name EconomyState

const KNOWN_CURRENCIES: Array[String] = ["bronze_marks", "silver_marks", "gold_marks"]
const DEFAULT_CURRENCY: String = "bronze_marks"
# Short tier names for the interface; every tier is a kind of "marks".
const SHORT_NAMES: Dictionary = {
	"bronze_marks": "Bronze",
	"silver_marks": "Silver",
	"gold_marks": "Gold"
}
const MAX_BALANCE: int = 1000000000

var error_message: String = ""
var _balances: Dictionary = {}


func _init() -> void:
	reset()


func reset() -> void:
	_balances.clear()
	for currency_id: String in KNOWN_CURRENCIES:
		_balances[currency_id] = 0
	error_message = ""


func load_data(raw_state: Variant) -> bool:
	if typeof(raw_state) != TYPE_DICTIONARY:
		return _reject("Economy state must be an object.")
	var state: Dictionary = raw_state
	if state.size() != 1 or not state.has("balances"):
		return _reject("Economy state requires exactly a balances map.")
	if typeof(state["balances"]) != TYPE_DICTIONARY:
		return _reject("Economy balances must be an object.")
	var raw_balances: Dictionary = state["balances"]
	if raw_balances.size() != KNOWN_CURRENCIES.size():
		return _reject("Economy balances must list every known currency and nothing else.")
	var candidate: Dictionary = {}
	for currency_id: String in KNOWN_CURRENCIES:
		if not raw_balances.has(currency_id):
			return _reject("Economy balances are missing currency '%s'." % currency_id)
		var value: Variant = raw_balances[currency_id]
		if not _is_integer_value(value):
			return _reject("Balance for '%s' must be an integer." % currency_id)
		var amount_number: float = float(value)
		if amount_number < 0.0 or amount_number > float(MAX_BALANCE):
			return _reject("Balance for '%s' is outside the supported range." % currency_id)
		candidate[currency_id] = int(amount_number)
	_balances = candidate
	error_message = ""
	return true


func get_balance(currency_id: String) -> int:
	return int(_balances.get(currency_id, 0))


static func short_name(currency_id: String) -> String:
	return str(SHORT_NAMES.get(currency_id, currency_id))


# Interface form of a balance: plain up to 9,999, then 12K, then 3M, so a tier never needs
# more than four characters.
static func compact(amount: int) -> String:
	if amount < 10000:
		return str(amount)
	if amount < 1000000:
		return "%dK" % (amount / 1000)
	return "%dM" % mini(amount / 1000000, 999)


static func display_name(currency_id: String) -> String:
	return "%s Marks" % short_name(currency_id)


func grant(currency_id: String, amount: int) -> bool:
	if not KNOWN_CURRENCIES.has(currency_id):
		return _reject("Unknown currency '%s'." % currency_id)
	if amount <= 0:
		return _reject("A reward must be a positive amount.")
	var updated: int = get_balance(currency_id) + amount
	if updated > MAX_BALANCE:
		return _reject("The balance would exceed the supported maximum.")
	_balances[currency_id] = updated
	error_message = ""
	return true


func can_afford(currency_id: String, amount: int) -> bool:
	return KNOWN_CURRENCIES.has(currency_id) and amount >= 0 and get_balance(currency_id) >= amount


func spend(currency_id: String, amount: int) -> bool:
	if not KNOWN_CURRENCIES.has(currency_id):
		return _reject("Unknown currency '%s'." % currency_id)
	if amount < 0:
		return _reject("A cost cannot be negative.")
	if get_balance(currency_id) < amount:
		return _reject("Not enough %s." % currency_id)
	_balances[currency_id] = get_balance(currency_id) - amount
	error_message = ""
	return true


func to_data() -> Dictionary:
	return {"balances": _balances.duplicate()}


func _is_integer_value(value: Variant) -> bool:
	if typeof(value) == TYPE_INT:
		return true
	if typeof(value) != TYPE_FLOAT:
		return false
	var number: float = float(value)
	return is_finite(number) and number == floor(number)


func _reject(message: String) -> bool:
	error_message = message
	return false
