extends RefCounted

const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")


class Context extends RefCounted:
	var items: ItemCatalog = ItemCatalog.new()
	var orders: OrderCatalog = OrderCatalog.new()
	var board: BoardState = BoardState.new()
	var economy: EconomyState = EconomyState.new()
	var state: OrderState = OrderState.new()
	var ok: bool = false
	var error: String = ""

	func _init(definitions: Array = []) -> void:
		if not items.load_from_file():
			error = items.error_message
			return
		var loaded: bool = orders.load_from_file(items) if definitions.is_empty() else orders.load_definitions(definitions, items)
		if not loaded:
			error = orders.error_message
			return
		if not state.initialize(orders):
			error = state.error_message
			return
		ok = true

	func put(item_id: String, x: int, y: int) -> void:
		board.set_item_at(x, y, item_id, items)


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_exact_quantity_is_removed_and_rewarded(failures)
	tests_run += 1
	_test_missing_unknown_inactive_and_completed_orders_change_nothing(failures)
	tests_run += 1
	_test_multi_item_orders_remove_exactly_the_requirement(failures)
	tests_run += 1
	_test_replacement_order_becomes_active(failures)
	tests_run += 1
	_test_one_hundred_duplicate_attempts_reward_exactly_once(failures)
	tests_run += 1
	_test_shipped_chain_pays_each_tier_in_order(failures)
	tests_run += 1
	_test_order_state_validation_and_round_trip(failures)
	tests_run += 1
	_test_session_fulfillment_is_one_atomic_snapshot(failures)
	tests_run += 1
	_test_session_failed_save_retries_without_a_second_reward(failures)
	tests_run += 1
	_test_session_queue_saturation_blocks_fulfillment(failures)
	tests_run += 1
	_test_fulfilled_state_reopens_exactly(failures)
	tests_run += 1
	_test_order_metadata_and_per_dimension_initial_order(failures)
	FIXTURES.cleanup_created_storages()
	return {"tests_run": tests_run, "failures": failures}


func _context(failures: Array[String], name: String, definitions: Array = []) -> Context:
	var context: Context = Context.new(definitions)
	if not context.ok:
		failures.append("%s: fixture failed: %s" % [name, context.error])
	return context


func _test_exact_quantity_is_removed_and_rewarded(failures: Array[String]) -> void:
	var context: Context = _context(failures, "fulfillment")
	if not context.ok:
		return
	context.put("moonflower_seed", 0, 0)
	context.put("moonflower_bloom", 2, 2)
	context.put("moonflower_sprout", 3, 3)
	var result: Dictionary = context.state.fulfill(context.state.active_order_id, context.orders, context.board, context.economy)
	if (
		result.get("status") != "fulfilled"
		or result.get("reward_amount") != 4
		or context.economy.get_balance("bronze_marks") != 4
		or context.board.get_item_at(2, 2) != ""
		or context.board.get_item_at(0, 0) != "moonflower_seed"
		or context.board.get_item_at(3, 3) != "moonflower_sprout"
		or context.state.active_order_id != "moonflower_second_request"
		or context.state.completed_order_ids != ["moonflower_first_request"]
	):
		failures.append("fulfillment: exactly one bloom must be removed, 4 marks granted, and the order completed: %s" % str(result))


func _test_missing_unknown_inactive_and_completed_orders_change_nothing(failures: Array[String]) -> void:
	var context: Context = _context(failures, "rejections")
	if not context.ok:
		return
	context.put("moonflower_sprout", 1, 1)
	var board_before: Dictionary = context.board.to_data()
	var state_before: Dictionary = context.state.to_data()
	var missing: Dictionary = context.state.fulfill("moonflower_first_request", context.orders, context.board, context.economy)
	if missing.get("status") != "missing_items" or missing.get("missing") != {"moonflower_bloom": 1}:
		failures.append("rejections: a missing bloom must be reported as missing_items: %s" % str(missing))
	var unknown: Dictionary = context.state.fulfill("no_such_order", context.orders, context.board, context.economy)
	if unknown.get("status") != "rejected":
		failures.append("rejections: an unknown order must be rejected.")
	var null_catalog: Dictionary = context.state.fulfill("moonflower_first_request", null, context.board, context.economy)
	if null_catalog.get("status") != "rejected":
		failures.append("rejections: a missing catalog must be rejected.")
	if (
		context.board.to_data() != board_before
		or context.state.to_data() != state_before
		or context.economy.get_balance("bronze_marks") != 0
	):
		failures.append("rejections: failed attempts must not change the board, order state, or balance.")
	var second_orders: Array = [
		{"id": "a", "requester_role": "A", "required_items": {"moonflower_seed": 1}, "reward_currency_id": "bronze_marks", "reward_amount": 1, "replacement_order_id": null},
		{"id": "b", "requester_role": "B", "required_items": {"moonflower_seed": 1}, "reward_currency_id": "bronze_marks", "reward_amount": 2, "replacement_order_id": null}
	]
	var multi: Context = _context(failures, "inactive order", second_orders)
	if multi.ok:
		multi.put("moonflower_seed", 0, 0)
		var inactive: Dictionary = multi.state.fulfill("b", multi.orders, multi.board, multi.economy)
		if inactive.get("status") != "rejected" or multi.board.get_item_at(0, 0) != "moonflower_seed":
			failures.append("rejections: an order that is not active must be rejected without mutation.")


func _test_multi_item_orders_remove_exactly_the_requirement(failures: Array[String]) -> void:
	var definitions: Array = [{
		"id": "bundle", "requester_role": "Visitor",
		"required_items": {"moonflower_sprout": 2, "moonflower_bloom": 1},
		"reward_currency_id": "bronze_marks", "reward_amount": 9, "replacement_order_id": null
	}]
	var context: Context = _context(failures, "bundle", definitions)
	if not context.ok:
		return
	for x: int in range(3):
		context.put("moonflower_sprout", x, 0)
	context.put("moonflower_bloom", 0, 1)
	context.put("moonflower_bloom", 1, 1)
	var result: Dictionary = context.state.fulfill("bundle", context.orders, context.board, context.economy)
	if (
		result.get("status") != "fulfilled"
		or context.board.find_item_positions("moonflower_sprout").size() != 1
		or context.board.find_item_positions("moonflower_bloom").size() != 1
		or context.economy.get_balance("bronze_marks") != 9
	):
		failures.append("bundle: only two sprouts and one bloom may be removed: %s" % str(result))
	var short: Context = _context(failures, "short bundle", definitions)
	if short.ok:
		short.put("moonflower_sprout", 0, 0)
		short.put("moonflower_bloom", 1, 0)
		var before: Dictionary = short.board.to_data()
		var blocked: Dictionary = short.state.fulfill("bundle", short.orders, short.board, short.economy)
		if blocked.get("status") != "missing_items" or blocked.get("missing") != {"moonflower_sprout": 1} or short.board.to_data() != before:
			failures.append("bundle: one short item must block the whole order without mutation: %s" % str(blocked))


func _test_replacement_order_becomes_active(failures: Array[String]) -> void:
	var definitions: Array = [
		{"id": "first", "requester_role": "A", "required_items": {"moonflower_seed": 1}, "reward_currency_id": "bronze_marks", "reward_amount": 1, "replacement_order_id": "second"},
		{"id": "second", "requester_role": "B", "required_items": {"moonflower_seed": 2}, "reward_currency_id": "silver_marks", "reward_amount": 2, "replacement_order_id": null}
	]
	var context: Context = _context(failures, "replacement", definitions)
	if not context.ok:
		return
	context.put("moonflower_seed", 0, 0)
	context.state.fulfill("first", context.orders, context.board, context.economy)
	if context.state.active_order_id != "second" or context.state.completed_order_ids != ["first"]:
		failures.append("replacement: completing an order must activate its configured replacement.")


func _test_one_hundred_duplicate_attempts_reward_exactly_once(failures: Array[String]) -> void:
	var context: Context = _context(failures, "duplicates")
	if not context.ok:
		return
	context.put("moonflower_bloom", 0, 0)
	context.put("moonflower_bloom", 1, 0)
	var fulfilled: int = 0
	var already: int = 0
	for _attempt: int in range(100):
		var result: Dictionary = context.state.fulfill("moonflower_first_request", context.orders, context.board, context.economy)
		match str(result.get("status")):
			"fulfilled":
				fulfilled += 1
			"already_completed":
				already += 1
	if (
		fulfilled != 1 or already != 99
		or context.economy.get_balance("bronze_marks") != 4
		or context.board.find_item_positions("moonflower_bloom").size() != 1
		or context.state.completed_order_ids != ["moonflower_first_request"]
	):
		failures.append("duplicates: 100 attempts must reward once (%d fulfilled, %d repeats, balance %d)." % [fulfilled, already, context.economy.get_balance("bronze_marks")])


func _test_shipped_chain_pays_each_tier_in_order(failures: Array[String]) -> void:
	var context: Context = _context(failures, "reward chain")
	if not context.ok:
		return
	for x: int in range(5):
		context.put("moonflower_bloom", x, 0)
	for x: int in range(2):
		context.put("moonflower_sprout", x, 1)
	var expected: Array[Dictionary] = [
		{"id": "moonflower_first_request", "bronze": 4, "silver": 0, "gold": 0},
		{"id": "moonflower_second_request", "bronze": 4, "silver": 3, "gold": 0},
		{"id": "moonflower_third_request", "bronze": 4, "silver": 3, "gold": 1}
	]
	for step: Dictionary in expected:
		if context.state.active_order_id != step["id"]:
			failures.append("reward chain: expected request '%s' to be active, got '%s'." % [step["id"], context.state.active_order_id])
			return
		var result: Dictionary = context.state.fulfill(str(step["id"]), context.orders, context.board, context.economy)
		if (
			result.get("status") != "fulfilled"
			or context.economy.get_balance("bronze_marks") != step["bronze"]
			or context.economy.get_balance("silver_marks") != step["silver"]
			or context.economy.get_balance("gold_marks") != step["gold"]
		):
			failures.append("reward chain: request '%s' did not pay only its own tier: %s" % [step["id"], str(context.economy.to_data())])
			return
	if context.state.active_order_id != "" or context.board.find_item_positions("moonflower_bloom").size() != 0:
		failures.append("reward chain: after the three requests nothing may remain active and exactly 5 blooms must be used.")
	if context.board.find_item_positions("moonflower_sprout").size() != 0:
		failures.append("reward chain: the second request must consume both sprouts.")


func _test_order_state_validation_and_round_trip(failures: Array[String]) -> void:
	var context: Context = _context(failures, "order state")
	if not context.ok:
		return
	var data: Dictionary = context.state.to_data()
	var copy: OrderState = OrderState.new()
	if not copy.load_data(JSON.parse_string(JSON.stringify(data)), context.orders) or copy.to_data() != data:
		failures.append("order state: the initial state must survive a JSON round trip.")
	var invalid: Array = [
		null, [], {},
		{"active_order_id": "moonflower_first_request"},
		{"active_order_id": 5, "completed_order_ids": []},
		{"active_order_id": "", "completed_order_ids": []},
		{"active_order_id": "nope", "completed_order_ids": []},
		{"active_order_id": null, "completed_order_ids": "x"},
		{"active_order_id": null, "completed_order_ids": [3]},
		{"active_order_id": null, "completed_order_ids": ["nope"]},
		{"active_order_id": null, "completed_order_ids": ["moonflower_first_request", "moonflower_first_request"]},
		{"active_order_id": "moonflower_first_request", "completed_order_ids": ["moonflower_first_request"]}
	]
	for candidate: Variant in invalid:
		var probe: OrderState = OrderState.new()
		probe.load_data(data, context.orders)
		if probe.load_data(candidate, context.orders):
			failures.append("order state: load_data accepted %s." % str(candidate))
		elif probe.to_data() != data:
			failures.append("order state: a rejected load must not change the state (%s)." % str(candidate))


func _test_order_metadata_and_per_dimension_initial_order(failures: Array[String]) -> void:
	var items: ItemCatalog = ItemCatalog.new()
	if not items.load_from_file():
		failures.append("order metadata: could not load items.")
		return
	var shipped: OrderCatalog = OrderCatalog.new()
	if not shipped.load_from_file(items):
		failures.append("order metadata: shipped orders failed to load: %s" % shipped.error_message)
		return
	var first: Dictionary = shipped.get_definition("moonflower_first_request")
	if (
		first.get("dimension_id") != "verdant_hollow"
		or first.get("requester_character_id") != "hortense_mossop"
		or first.get("delivery_location") != "dimension_board"
		or shipped.initial_order_id() != "moonflower_first_request"
		or shipped.initial_order_id("verdant_hollow") != "moonflower_first_request"
		or shipped.initial_order_id("nursery") != "nursery_first_request"
		or shipped.initial_order_id("cloudmere_isles") != ""
	):
		failures.append("order metadata: shipped orders must expose their dimension, requester, and delivery: %s" % str(first))
	var base: Dictionary = {
		"id": "plain_order", "requester_role": "Visitor", "required_items": {"moonflower_bloom": 1},
		"reward_currency_id": "bronze_marks", "reward_amount": 1, "replacement_order_id": null
	}
	var catalog: OrderCatalog = OrderCatalog.new()
	if not catalog.load_definitions([base], items):
		failures.append("order metadata: an order without the new fields must stay valid.")
		return
	var plain: Dictionary = catalog.get_definition("plain_order")
	if plain.get("dimension_id") != "" or plain.get("delivery_location") != "dimension_board":
		failures.append("order metadata: absent fields must default to no dimension and dimension_board: %s" % str(plain))
	var second: Dictionary = base.duplicate(true)
	second["id"] = "second_order"
	second["dimension_id"] = "cloudmere_isles"
	second["delivery_location"] = "nursery_tray"
	if not catalog.load_definitions([base, second], items) or catalog.initial_order_id("cloudmere_isles") != "second_order" or catalog.initial_order_id() != "plain_order":
		failures.append("order metadata: the first order of a dimension must be its initial order.")
	for mutation: Dictionary in [
		{"dimension_id": "Not An Id"}, {"dimension_id": 5}, {"requester_character_id": "Bad Id"},
		{"delivery_location": "mailbox"}, {"delivery_location": 3}
	]:
		var bad: Dictionary = base.duplicate(true)
		bad.merge(mutation, true)
		if catalog.load_definitions([bad], items):
			failures.append("order metadata: accepted invalid metadata %s." % str(mutation))
		elif catalog.initial_order_id() != "":
			failures.append("order metadata: a rejected load must leave an empty catalog.")


# --- session level -------------------------------------------------------------------

func _session_context(label: String, failures: Array[String]) -> Dictionary:
	var storage: Variant = FIXTURES.create_isolated_storage(label)
	var catalog: ItemCatalog = ItemCatalog.new()
	if not catalog.load_from_file():
		failures.append("%s: catalog failed to load." % label)
		return {}
	var store: SaveStore = SaveStore.new()
	store.configure(storage, catalog)
	var session: GameSession = GameSession.new()
	session.configure(catalog, store)
	session.start_new_game()
	if not _drain(session):
		failures.append("%s: initial state did not save." % label)
		return {}
	return {"storage": storage, "catalog": catalog, "store": store, "session": session}


func _make_bloom(session: GameSession) -> bool:
	for _index: int in range(4):
		if session.activate_generator().get("status") != "saving":
			return false
	return (
		session.drop(Vector2i(1, 0), Vector2i(2, 0)).get("status") == "saving"
		and session.drop(Vector2i(3, 0), Vector2i(4, 0)).get("status") == "saving"
		and session.drop(Vector2i(2, 0), Vector2i(4, 0)).get("status") == "saving"
	)


func _snapshot_of(session: GameSession) -> Dictionary:
	return {
		"board": session.board_data(),
		"progress": session.progress_data(),
		"generator": session.generator_data(),
		"orders": session.order_data(),
		"economy": session.economy_data()
	}


func _drain(session: GameSession) -> bool:
	for _attempt: int in range(5000):
		if session.state == "save_failed":
			return false
		if not session.save_pending:
			return session.state == "ready"
		session.process_next_save()
		OS.delay_msec(1)
	return false


func _test_session_fulfillment_is_one_atomic_snapshot(failures: Array[String]) -> void:
	var context: Dictionary = _session_context("fulfill_atomic", failures)
	if context.is_empty():
		return
	var session: GameSession = context["session"]
	if not _make_bloom(session) or not _drain(session):
		failures.append("session fulfillment: could not build and save a bloom.")
		return
	var order_id: String = str(session.order_data()["active_order_id"])
	var before: Dictionary = _snapshot_of(session)
	var cancelled: Dictionary = session.fulfill_order(order_id, false)
	if cancelled.get("status") != "cancelled" or _snapshot_of(session) != before or session.pending_count != 0:
		failures.append("session fulfillment: an unconfirmed request must change nothing and queue nothing.")
	var result: Dictionary = session.fulfill_order(order_id, true)
	if result.get("status") != "saving" or result.get("action", {}).get("status") != "fulfilled" or session.pending_count != 1:
		failures.append("session fulfillment: fulfillment must queue exactly one snapshot: %s" % str(result))
		return
	var after: Dictionary = _snapshot_of(session)
	var expected_board: Dictionary = before["board"].duplicate(true)
	expected_board["cells"] = expected_board["cells"].filter(func(cell: Dictionary) -> bool: return cell["item_id"] != "moonflower_bloom")
	if (
		session.balance() != 4
		or after["board"] != expected_board
		or after["progress"] != before["progress"]
		or after["generator"] != before["generator"]
		or after["orders"] != {"active_order_id": "moonflower_second_request", "completed_order_ids": [order_id]}
	):
		failures.append("session fulfillment: the board, orders, and balance must change together and nothing else.")
	var repeat: Dictionary = session.fulfill_order(order_id, true)
	if repeat.get("status") != "already_completed" or session.balance() != 4 or session.pending_count != 1 or _snapshot_of(session) != after:
		failures.append("session fulfillment: a repeat must be rejected without a second reward or snapshot: %s" % str(repeat))
	if not _drain(session):
		failures.append("session fulfillment: the fulfillment snapshot did not save.")
	session.finish_writer()
	var missing_context: Dictionary = _session_context("fulfill_missing", failures)
	if missing_context.is_empty():
		return
	var fresh: GameSession = missing_context["session"]
	var fresh_before: Dictionary = _snapshot_of(fresh)
	var blocked: Dictionary = fresh.fulfill_order("moonflower_first_request", true)
	if blocked.get("status") != "missing_items" or _snapshot_of(fresh) != fresh_before or fresh.pending_count != 0:
		failures.append("session fulfillment: a missing bloom must change and queue nothing: %s" % str(blocked))
	fresh.finish_writer()


func _test_session_failed_save_retries_without_a_second_reward(failures: Array[String]) -> void:
	var context: Dictionary = _session_context("fulfill_failure", failures)
	if context.is_empty():
		return
	var session: GameSession = context["session"]
	if not _make_bloom(session) or not _drain(session):
		failures.append("failed fulfillment save: could not build and save a bloom.")
		return
	session.fulfill_order(str(session.order_data()["active_order_id"]), true)
	context["storage"].call("fail_next", "write")
	for _attempt: int in range(5000):
		session.process_next_save()
		if session.state == "save_failed":
			break
		OS.delay_msec(1)
	if session.state != "save_failed" or session.pending_count != 1:
		failures.append("failed fulfillment save: the failed snapshot must stay queued.")
		return
	var blocked: Dictionary = session.fulfill_order("moonflower_first_request", true)
	var activation: Dictionary = session.activate_generator()
	if blocked.get("status") == "saving" or activation.get("status") != "save_failed" or session.balance() != 4:
		failures.append("failed fulfillment save: play must pause without granting anything further.")
	if not session.retry_save() or not _drain(session):
		failures.append("failed fulfillment save: retry did not confirm the queued snapshot.")
		return
	if session.balance() != 4 or session.pending_count != 0:
		failures.append("failed fulfillment save: retry must not grant a second reward.")
	var final_state: Dictionary = _snapshot_of(session)
	session.finish_writer()
	var reopened: GameSession = GameSession.new()
	reopened.configure(context["catalog"], context["store"])
	var loaded: Dictionary = reopened.load_game()
	if loaded.get("status") == "recovery_choice":
		for candidate: Dictionary in reopened.candidates:
			if candidate["snapshot"]["economy"]["balances"]["bronze_marks"] == 4:
				reopened.choose_candidate(str(candidate["id"]))
	if reopened.state != "ready" or _snapshot_of(reopened) != final_state:
		failures.append("failed fulfillment save: the reopened game must hold the reward exactly once.")
	reopened.finish_writer()


func _test_session_queue_saturation_blocks_fulfillment(failures: Array[String]) -> void:
	var context: Dictionary = _session_context("fulfill_queue", failures)
	if context.is_empty():
		return
	var session: GameSession = context["session"]
	if not _make_bloom(session):
		failures.append("queue saturation: could not build a bloom.")
		return
	var toggle: bool = true
	while session.pending_count < GameSession.MAX_PENDING_SNAPSHOTS:
		var source: Vector2i = Vector2i(0, 0) if toggle else Vector2i(0, 1)
		var target: Vector2i = Vector2i(0, 1) if toggle else Vector2i(0, 0)
		if session.drop(source, target).get("status") != "saving":
			failures.append("queue saturation: could not fill the queue with generator moves.")
			return
		toggle = not toggle
	var before: Dictionary = _snapshot_of(session)
	var result: Dictionary = session.fulfill_order("moonflower_first_request", true)
	if result.get("status") != "queue_full" or _snapshot_of(session) != before or session.balance() != 0:
		failures.append("queue saturation: a full queue must refuse fulfillment without mutation: %s" % str(result))
	_drain(session)
	session.finish_writer()


func _test_fulfilled_state_reopens_exactly(failures: Array[String]) -> void:
	var context: Dictionary = _session_context("fulfill_reopen", failures)
	if context.is_empty():
		return
	var session: GameSession = context["session"]
	if not _make_bloom(session) or not _drain(session):
		failures.append("reopen: could not build and save a bloom.")
		return
	session.fulfill_order(str(session.order_data()["active_order_id"]), true)
	if not _drain(session):
		failures.append("reopen: the fulfillment did not save.")
		return
	var expected: Dictionary = _snapshot_of(session)
	session.finish_writer()
	var reopened: GameSession = GameSession.new()
	reopened.configure(context["catalog"], context["store"])
	var loaded: Dictionary = reopened.load_game()
	if loaded.get("status") == "recovery_choice":
		for candidate: Dictionary in reopened.candidates:
			if candidate["snapshot"]["economy"]["balances"]["bronze_marks"] == 4:
				reopened.choose_candidate(str(candidate["id"]))
	if reopened.state != "ready" or _snapshot_of(reopened) != expected:
		failures.append("reopen: board, generator, orders, balance, and progress must all restore exactly.")
	var repeat: Dictionary = reopened.fulfill_order("moonflower_first_request", true)
	if repeat.get("status") != "already_completed" or reopened.balance() != 4:
		failures.append("reopen: a restored completed order must not pay out again.")
	reopened.finish_writer()
