extends RefCounted

const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")

func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_upgrade_gated_order_chain(failures)
	tests_run += 1
	_test_requires_upgrade_validation(failures)
	return {"tests_run": tests_run, "failures": failures}


func _test_upgrade_gated_order_chain(failures: Array[String]) -> void:
	var catalog: OrderCatalog = OrderCatalog.new()
	if not catalog.load_definitions([
		_order("first", "second"),
		_order("second", null, "reception_upgrade")
	], _items()):
		failures.append("order catalog: valid gated chain rejected: " + catalog.error_message)
		return
	if catalog.next_order_id(["first"]) != "second" \
			or catalog.waiting_order_id(["first"]) != "second" \
			or not catalog.waiting_order_id(["second"]).is_empty():
		failures.append("order catalog: waiting order derivation is incorrect.")


func _test_requires_upgrade_validation(failures: Array[String]) -> void:
	var invalid: Dictionary = _order("first", null, "Bad-ID")
	var catalog: OrderCatalog = OrderCatalog.new()
	if catalog.load_definitions([invalid], _items()) or catalog.error_message.is_empty():
		failures.append("order catalog: malformed requires_upgrade_id was accepted.")


func _order(id: String, replacement: Variant, required_upgrade: String = "") -> Dictionary:
	var order: Dictionary = {
		"id": id, "requester_role": "Visitor", "required_items": {"moonflower_bloom": 1},
		"reward_currency_id": "bronze_marks", "reward_amount": 1,
		"replacement_order_id": replacement
	}
	if not required_upgrade.is_empty():
		order["requires_upgrade_id"] = required_upgrade
	return order


func _items() -> ItemCatalog:
	var items: ItemCatalog = ItemCatalog.new()
	items.load_definitions(FIXTURES.moonflower_definitions())
	return items
