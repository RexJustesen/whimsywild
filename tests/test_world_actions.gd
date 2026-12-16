extends RefCounted

func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_nursery_slice_uses_its_own_board_and_order(failures)
	return {"tests_run": tests_run, "failures": failures}


func _test_nursery_slice_uses_its_own_board_and_order(failures: Array[String]) -> void:
	var content: ContentRegistry = ContentRegistry.new()
	if not content.load_from_file():
		failures.append("world actions: content failed to load: %s" % content.error_message)
		return
	var actions: WorldActions = WorldActions.new()
	actions.configure(content, content.items, content.generators, content.orders)
	var slice: Dictionary = actions.fresh_slice(WorldState.DEFAULT_HUB_ID)
	if not bool(slice.get("ok", false)):
		failures.append("world actions: the Nursery slice failed to build: %s" % str(slice.get("error", "")))
		return
	var board: BoardState = slice["board"]
	var orders: OrderState = slice["orders"]
	if (
		board.width != 6
		or board.height != 7
		or board.find_item_positions("moonflower_generator").size() != 1
		or board.find_item_positions("outbound_crate").size() != 1
		or orders.active_order_id != "nursery_first_request"
	):
		failures.append("world actions: the Nursery needs its 6x7 generator/crate board and Nursery-owned first request.")
