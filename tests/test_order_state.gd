extends RefCounted

const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")

func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_waiting_and_releasing_an_order(failures)
	tests_run += 1
	_test_null_active_order_requires_a_waiting_chain(failures)
	return {"tests_run": tests_run, "failures": failures}


func _test_waiting_and_releasing_an_order(failures: Array[String]) -> void:
	var items: ItemCatalog = ItemCatalog.new()
	items.load_definitions(FIXTURES.moonflower_definitions())
	var catalog: OrderCatalog = OrderCatalog.new()
	catalog.load_definitions([
		_order("first", "second"),
		_order("second", null, "reception_upgrade")
	], items)
	var state: OrderState = OrderState.new()
	if not state.load_data({"active_order_id": "first", "completed_order_ids": []}, catalog):
		failures.append("order state: initial chain did not load: " + state.error_message)
		return
	var board: BoardState = BoardState.new()
	board.configure(3, 3)
	board.set_item_at(0, 0, "moonflower_bloom", items)
	var economy: EconomyState = EconomyState.new()
	var fulfilled: Dictionary = state.fulfill("first", catalog, board, economy)
	if fulfilled.get("status") != "fulfilled" or state.active_order_id != "":
		failures.append("order state: gated replacement should wait when its upgrade is missing.")
	if state.to_data() != {"active_order_id": null, "completed_order_ids": ["first"]}:
		failures.append("order state: waiting state must keep the existing exact save shape.")
	if state.release_waiting(catalog, []) \
			or not state.release_waiting(catalog, ["reception_upgrade"]) \
			or state.active_order_id != "second" \
			or state.release_waiting(catalog, ["reception_upgrade"]):
		failures.append("order state: waiting order must release once its upgrade is installed.")


func _test_null_active_order_requires_a_waiting_chain(failures: Array[String]) -> void:
	var items: ItemCatalog = ItemCatalog.new()
	items.load_definitions(FIXTURES.moonflower_definitions())
	var catalog: OrderCatalog = OrderCatalog.new()
	catalog.load_definitions([_order("first", "second"), _order("second", null)], items)
	var state: OrderState = OrderState.new()
	if state.load_data({"active_order_id": null, "completed_order_ids": ["first"]}, catalog) \
			or state.error_message.is_empty():
		failures.append("order state: a non-gated replacement cannot be left inactive.")
	var empty_chain: OrderCatalog = OrderCatalog.new()
	empty_chain.load_definitions([_order("first", null)], items)
	if not state.load_data({"active_order_id": null, "completed_order_ids": ["first"]}, empty_chain):
		failures.append("order state: a completed terminal chain may have no active order.")


func _order(id: String, replacement: Variant, required_upgrade: String = "") -> Dictionary:
	var order: Dictionary = {
		"id": id, "requester_role": "Visitor", "required_items": {"moonflower_bloom": 1},
		"reward_currency_id": "bronze_marks", "reward_amount": 1,
		"replacement_order_id": replacement
	}
	if not required_upgrade.is_empty():
		order["requires_upgrade_id"] = required_upgrade
	return order
