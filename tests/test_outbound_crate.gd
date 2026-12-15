extends RefCounted

# The outbound crate (approved decision OD-1): a finished item dropped on the crate leaves the
# board and enters the nursery tray in exactly one snapshot; nothing else ever does.

const FX: Script = preload("res://tests/support/world_fixtures.gd")
const CRATE: String = "outbound_crate"


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_item_catalog_crate_kind(failures)
	tests_run += 1
	_test_fresh_boards_hold_a_crate_beside_the_generator(failures)
	tests_run += 1
	_test_finished_item_is_sent_in_one_snapshot(failures)
	tests_run += 1
	_test_unfinished_items_and_fixtures_are_rejected(failures)
	tests_run += 1
	_test_full_tray_changes_nothing(failures)
	tests_run += 1
	_test_tray_persists_and_failed_save_changes_nothing(failures)
	tests_run += 1
	_test_board_without_a_crate_cannot_send(failures)
	FX.FIXTURES.cleanup_created_storages()
	return {"tests_run": tests_run, "failures": failures}


func _put(session: GameSession, content: ContentRegistry, item_id: String, x: int, y: int) -> void:
	(session.get("_world") as WorldState).active_board().set_item_at(x, y, item_id, content.items)


func _crate_cell(session: GameSession) -> Vector2i:
	var found: Array[Vector2i] = (session.get("_world") as WorldState).active_board().find_item_positions(CRATE)
	return found[0] if found.size() == 1 else Vector2i(-1, -1)


func _test_item_catalog_crate_kind(failures: Array[String]) -> void:
	var items: ItemCatalog = ItemCatalog.new()
	if not items.load_from_file():
		failures.append("crate kind: the shipped items did not load: %s" % items.error_message)
		return
	if (
		not items.is_crate(CRATE) or not items.is_fixture(CRATE) or items.is_generator(CRATE)
		or items.can_merge(CRATE) or items.is_finished(CRATE) or items.crate_item_id() != CRATE
		or items.get_definition(CRATE).get("display_name") != "Outbound Crate"
		or not items.is_finished("moonflower_bloom") or items.is_finished("moonflower_seed")
		or items.is_finished("moonflower_generator") or items.is_finished("not_an_item")
		or not items.is_fixture("moonflower_generator") or items.is_fixture("moonflower_seed")
	):
		failures.append("crate kind: only the last tier of a chain is finished, and the crate is a fixed piece.")
	var base: Array = [
		{"id": "seed", "display_name": "Seed", "tier": 1, "next_id": "bloom"},
		{"id": "bloom", "display_name": "Bloom", "tier": 2, "next_id": null},
		{"id": "crate", "display_name": "Crate", "tier": 1, "next_id": null, "kind": "crate"}
	]
	var catalog: ItemCatalog = ItemCatalog.new()
	if not catalog.load_definitions(base) or catalog.crate_item_id() != "crate" or ItemCatalog.new().crate_item_id() != "":
		failures.append("crate kind: a crate must not need to belong to a chain: %s" % catalog.error_message)
	var next_crate: Array = base.duplicate(true)
	next_crate[2]["next_id"] = "bloom"
	var into_crate: Array = base.duplicate(true)
	into_crate[1]["next_id"] = "crate"
	var bad_kind: Array = base.duplicate(true)
	bad_kind[2]["kind"] = "chest"
	for invalid: Array in [next_crate, into_crate, bad_kind]:
		if ItemCatalog.new().load_definitions(invalid):
			failures.append("crate kind: accepted an invalid crate definition: %s" % str(invalid[2]))
	var order: Array = [{
		"id": "crate_order", "requester_role": "Visitor", "required_items": {CRATE: 1},
		"reward_currency_id": "bronze_marks", "reward_amount": 1, "replacement_order_id": null
	}]
	if OrderCatalog.new().load_definitions(order, items):
		failures.append("crate kind: an order must never require the crate.")
	var generator: Array = [{
		"id": "bad_generator", "display_name": "Bad", "level": 1,
		"board_item_id": "moonflower_generator", "output_item_id": CRATE
	}]
	if GeneratorCatalog.new().load_definitions(generator, items):
		failures.append("crate kind: a generator must never output the crate.")
	var board: BoardState = BoardState.new()
	board.set_item_at(0, 0, CRATE, items)
	var rules: BoardRules = BoardRules.new(items, board)
	if rules.discard(Vector2i(0, 0)).get("status") != "rejected" or board.get_item_at(0, 0) != CRATE:
		failures.append("crate kind: the crate must not be discardable.")
	if rules.produce_item(CRATE).get("status") != "rejected":
		failures.append("crate kind: the crate must not be producible.")


func _test_fresh_boards_hold_a_crate_beside_the_generator(failures: Array[String]) -> void:
	var context: Dictionary = FX.ready_context("crate_fresh", failures)
	if context.is_empty():
		return
	var session: GameSession = context["session"]
	var cells: Array = session.board_data()["cells"]
	var generator_cell: Vector2i = Vector2i(-1, -1)
	for cell: Dictionary in cells:
		if cell["item_id"] == "moonflower_generator":
			generator_cell = Vector2i(int(cell["x"]), int(cell["y"]))
	var crate_cell: Vector2i = _crate_cell(session)
	var offset: Vector2i = (crate_cell - generator_cell).abs()
	if cells.size() != 2 or generator_cell == Vector2i(-1, -1) or crate_cell == Vector2i(-1, -1) or offset.x + offset.y != 1:
		failures.append("fresh crate: a new world game must start with the generator and one crate side by side: %s" % str(cells))
	if session.world_data()["nursery_tray"] != {"slots": []}:
		failures.append("fresh crate: the tray must start empty.")
	var reopened: GameSession = FX.reopen(context)
	if reopened == null or reopened.board_data() != session.board_data():
		failures.append("fresh crate: the confirmed initial save must contain the crate.")
	session.finish_writer()


func _test_finished_item_is_sent_in_one_snapshot(failures: Array[String]) -> void:
	var context: Dictionary = FX.ready_context("crate_send", failures)
	if context.is_empty():
		return
	var session: GameSession = context["session"]
	var content: ContentRegistry = context["content"]
	var crate: Vector2i = _crate_cell(session)
	_put(session, content, "moonflower_bloom", 3, 3)
	var dropped: Dictionary = session.drop(Vector2i(3, 3), crate)
	var board: BoardState = (session.get("_world") as WorldState).active_board()
	if (
		dropped.get("status") != "saving" or dropped["action"]["status"] != "sent_to_tray"
		or session.pending_count != 1
		or board.get_item_at(3, 3) != "" or board.get_item_at(crate.x, crate.y) != CRATE
		or session.world_data()["nursery_tray"] != {"slots": [{"item_id": "moonflower_bloom", "origin_dimension_id": "verdant_hollow"}]}
	):
		failures.append("send: dropping a bloom on the crate must move it to the tray in one snapshot: %s" % str(dropped))
	var queued: Dictionary = (session.get("_pending") as Array)[0]["snapshot"]
	if queued["world"]["nursery_tray"]["slots"].size() != 1 or queued["world"]["dimensions"]["verdant_hollow"]["board"] != session.board_data():
		failures.append("send: the queued snapshot must hold both the emptied cell and the tray slot.")
	_put(session, content, "lanternshroom_great_lantern", 2, 2)
	var direct: Dictionary = session.send_to_tray(Vector2i(2, 2))
	var tray: Array = session.world_data()["nursery_tray"]["slots"]
	if (
		direct.get("status") != "saving" or session.pending_count != 2
		or (session.get("_world") as WorldState).active_board().get_item_at(2, 2) != ""
		or tray.size() != 2 or tray[1] != {"item_id": "lanternshroom_great_lantern", "origin_dimension_id": "verdant_hollow"}
	):
		failures.append("send: send_to_tray must append a finished item from any chain in order: %s" % str(tray))
	if session.send_to_tray(Vector2i(2, 2)).get("status") == "saving" or session.send_to_tray(Vector2i(9, 9)).get("status") == "saving":
		failures.append("send: an empty or off-board cell must be rejected.")
	if session.pending_count != 2:
		failures.append("send: rejected sends must not queue snapshots.")
	FX.drain(session)


func _test_unfinished_items_and_fixtures_are_rejected(failures: Array[String]) -> void:
	var context: Dictionary = FX.ready_context("crate_reject", failures)
	if context.is_empty():
		return
	var session: GameSession = context["session"]
	var content: ContentRegistry = context["content"]
	var crate: Vector2i = _crate_cell(session)
	var generator: Vector2i = (session.get("_world") as WorldState).active_generator().find_position(
		(session.get("_world") as WorldState).active_board(), content.generators
	)
	_put(session, content, "moonflower_seed", 3, 3)
	_put(session, content, "moonflower_sprout", 3, 2)
	_put(session, content, "lanternshroom_cap", 3, 1)
	var before: Dictionary = FX.everything(session)
	for source: Vector2i in [Vector2i(3, 3), Vector2i(3, 2), Vector2i(3, 1), generator]:
		var dropped: Dictionary = session.drop(source, crate)
		var direct: Dictionary = session.send_to_tray(source)
		if dropped.get("status") != "not_finished" or direct.get("status") != "not_finished":
			failures.append("reject: %s is not a finished item and must be refused: %s / %s" % [str(source), str(dropped), str(direct)])
	if session.pending_count != 0 or FX.everything(session) != before:
		failures.append("reject: refused sends must change nothing and queue no snapshot.")
	var moved: Dictionary = session.drop(crate, Vector2i(4, 5))
	if moved.get("status") != "saving" or _crate_cell(session) != Vector2i(4, 5):
		failures.append("reject: the crate may be moved like any piece: %s" % str(moved))
	var onto_item: Dictionary = session.drop(Vector2i(4, 5), Vector2i(3, 3))
	var discard: Dictionary = session.discard(Vector2i(4, 5), true)
	if onto_item.get("status") == "saving" or discard.get("status") == "saving" or _crate_cell(session) != Vector2i(4, 5):
		failures.append("reject: the crate can be neither merged nor discarded.")
	if session.world_data()["nursery_tray"] != {"slots": []}:
		failures.append("reject: no tray slot may appear from refused sends.")
	FX.drain(session)


func _test_full_tray_changes_nothing(failures: Array[String]) -> void:
	var context: Dictionary = FX.ready_context("crate_full", failures)
	if context.is_empty():
		return
	var session: GameSession = context["session"]
	var content: ContentRegistry = context["content"]
	var crate: Vector2i = _crate_cell(session)
	for slot: int in range(NurseryTrayState.TRAY_CAPACITY):
		_put(session, content, "moonflower_bloom", 3, 3)
		if session.drop(Vector2i(3, 3), crate).get("status") != "saving":
			failures.append("full tray: send %d was refused." % (slot + 1))
			return
	_put(session, content, "whistlevine_garland", 3, 3)
	var before: Dictionary = FX.everything(session)
	var queued: int = session.pending_count
	var dropped: Dictionary = session.drop(Vector2i(3, 3), crate)
	var direct: Dictionary = session.send_to_tray(Vector2i(3, 3))
	if (
		dropped.get("status") != "tray_full" or direct.get("status") != "tray_full"
		or session.pending_count != queued or FX.everything(session) != before
		or (session.get("_world") as WorldState).active_board().get_item_at(3, 3) != "whistlevine_garland"
		or session.world_data()["nursery_tray"]["slots"].size() != NurseryTrayState.TRAY_CAPACITY
	):
		failures.append("full tray: a fifth item must stay on the board with nothing saved: %s" % str(dropped))
	FX.drain(session)


func _test_tray_persists_and_failed_save_changes_nothing(failures: Array[String]) -> void:
	var context: Dictionary = FX.ready_context("crate_persist", failures)
	if context.is_empty():
		return
	var session: GameSession = context["session"]
	var content: ContentRegistry = context["content"]
	var crate: Vector2i = _crate_cell(session)
	_put(session, content, "moonflower_bloom", 3, 3)
	session.drop(Vector2i(3, 3), crate)
	if not FX.drain(session):
		failures.append("persist: the send was not written.")
		return
	var reopened: GameSession = FX.reopen(context)
	if (
		reopened == null or FX.everything(reopened) != FX.everything(session)
		or reopened.world_data()["nursery_tray"]["slots"] != [{"item_id": "moonflower_bloom", "origin_dimension_id": "verdant_hollow"}]
		or reopened.board_data()["cells"].size() != 2
	):
		failures.append("persist: the tray, the emptied cell, and the crate must survive reopening.")
		return
	_put(reopened, content, "moonflower_bloom", 3, 3)
	_put(reopened, content, "moonflower_bloom", 3, 2)
	reopened.drop(Vector2i(3, 3), crate)
	context["storage"].call("fail_on", "write")
	if FX.drain(reopened) or reopened.state != "save_failed":
		failures.append("persist: the injected write failure did not fail the save.")
		return
	var frozen: Dictionary = FX.everything(reopened)
	var refused: Dictionary = reopened.drop(Vector2i(3, 2), crate)
	if refused.get("status") != "save_failed" or FX.everything(reopened) != frozen:
		failures.append("persist: while the save is failed no send may change anything: %s" % str(refused))
	context["storage"].call("clear_failure", "write")
	if not reopened.retry_save() or not FX.drain(reopened):
		failures.append("persist: the retry did not write.")
		return
	var again: GameSession = FX.reopen(context)
	if again == null or FX.everything(again) != frozen or again.world_data()["nursery_tray"]["slots"].size() != 2:
		failures.append("persist: after the retry the tray must hold each sent item exactly once.")


func _test_board_without_a_crate_cannot_send(failures: Array[String]) -> void:
	var content: ContentRegistry = ContentRegistry.new()
	content.load_from_file()
	var storage: Variant = FX.FIXTURES.create_isolated_storage("crate_none")
	var store: SaveStore = SaveStore.new()
	store.configure(storage, content.items)
	var session: GameSession = GameSession.new()
	session.configure(content.items, store, content.generators, content.orders)
	session.start_new_game(false, 5, 6)
	FX.drain(session)
	_put(session, content, "moonflower_bloom", 3, 3)
	var before: Dictionary = FX.everything(session)
	var result: Dictionary = session.send_to_tray(Vector2i(3, 3))
	if result.get("status") != "no_crate" or session.pending_count != 0 or FX.everything(session) != before:
		failures.append("no crate: a board without a crate must refuse to send: %s" % str(result))
