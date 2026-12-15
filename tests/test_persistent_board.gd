extends RefCounted

const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")
const MAIN_SCENE: PackedScene = preload("res://scenes/board.tscn")


func run() -> Dictionary:
	var failures: Array[String] = []
	var storage: Variant = FIXTURES.create_isolated_storage("persistent_board")
	var board: Control = _open_board(storage, failures)
	if board == null:
		FIXTURES.cleanup_created_storages()
		return {"tests_run": 1, "failures": failures}
	if not _wait_for_state(board, "ready"):
		failures.append("persistent board: initial state did not save before enabling play.")
		board.free()
		FIXTURES.cleanup_created_storages()
		return {"tests_run": 1, "failures": failures}
	board.call("activate_generator")
	if board.get("session").call("board_data").get("cells", []).size() != 2:
		failures.append("persistent board: generation did not mutate the persistent session.")
	if not _wait_for_saves(board):
		failures.append("persistent board: generated item did not finish saving.")
	board.free()
	board = _open_board(storage, failures)
	if board != null:
		var session: Variant = board.get("session")
		if session.get("state") != "recovery_choice":
			failures.append("persistent board: distinct saved states did not prompt on reopening.")
		else:
			var selected: String = ""
			for candidate: Dictionary in session.get("candidates"):
				if SaveSnapshot.active_slice(candidate["snapshot"])["board"]["cells"].size() == 2:
					selected = str(candidate["id"])
			board.get("recovery_dialogs").call("_on_action", "candidate:" + selected)
			if (
				session.get("state") != "ready"
				or board.get("board").call("get_item_at", 1, 0) != "moonflower_seed"
				or board.get("board").call("get_item_at", 0, 0) != "moonflower_generator"
			):
				failures.append("persistent board: selecting a candidate did not restore the board.")
		board.free()
	_test_save_failure_and_retry(failures)
	_test_nondefault_initial_dimensions(failures)
	_test_initial_failure_and_retry(failures)
	_test_board_actions_and_pending_quit(failures)
	_test_goal_and_badge_presentation(failures)
	_test_full_loop_reopens_with_order_and_balance(failures)
	FIXTURES.cleanup_created_storages()
	return {"tests_run": 15, "failures": failures}


func _test_full_loop_reopens_with_order_and_balance(failures: Array[String]) -> void:
	var storage: Variant = FIXTURES.create_isolated_storage("board_full_loop")
	var board: Control = _open_board(storage, failures)
	if board == null:
		return
	if not _wait_for_state(board, "ready"):
		failures.append("full loop: initial save did not finish.")
		board.free()
		return
	for _index: int in range(4):
		board.call("activate_generator")
	_drag(board, Vector2i(1, 0), Vector2i(2, 0))
	_drag(board, Vector2i(3, 0), Vector2i(4, 0))
	_drag(board, Vector2i(2, 0), Vector2i(4, 0))
	board.get("fulfill_button").emit_signal("pressed")
	if not _wait_for_saves(board):
		failures.append("full loop: the saves did not finish.")
		board.free()
		return
	var expected: Dictionary = board.get("session").call("board_data")
	board.free()

	var reopened: Control = _open_board(storage, failures)
	if reopened == null:
		return
	var session: Variant = reopened.get("session")
	if session.get("state") == "recovery_choice":
		var latest: String = ""
		var latest_generation: int = -1
		for candidate: Dictionary in session.get("candidates"):
			if int(candidate["snapshot"]["generation"]) > latest_generation:
				latest_generation = int(candidate["snapshot"]["generation"])
				latest = str(candidate["id"])
		reopened.get("recovery_dialogs").call("_on_action", "candidate:" + latest)
	if not _wait_for_state(reopened, "ready"):
		failures.append("full loop: the reopened game did not become ready.")
		reopened.free()
		return
	var order_text: String = reopened.get("order_label").get("text")
	if (
		session.call("board_data") != expected
		or session.call("balance") != 4
		or not order_text.contains("Sprout x2, Bloom x1")
		or reopened.call("marks_text") != "4 0 0"
		or not reopened.get("goal_label").get("text").contains("BADGE EARNED")
		or reopened.get("board").call("get_item_at", 0, 0) != "moonflower_generator"
	):
		failures.append("full loop: the board, order, balance, badge, and generator must all restore (%s)." % order_text)
	if reopened.call("activate_generator").get("status") != "generated":
		failures.append("full loop: the restored generator must still produce items.")
	reopened.get("fulfill_button").emit_signal("pressed")
	if session.call("balance") != 4 or session.call("order_data")["completed_order_ids"] != ["moonflower_first_request"]:
		failures.append("full loop: a restored completed request must not pay out again, and the next one must still be waiting.")
	_wait_for_saves(reopened)
	reopened.free()


func _test_save_failure_and_retry(failures: Array[String]) -> void:
	var storage: Variant = FIXTURES.create_isolated_storage("board_save_failure")
	var board: Control = _open_board(storage, failures)
	if board == null:
		return
	if not _wait_for_state(board, "ready"):
		failures.append("persistent board: initial save did not finish in failure test.")
		board.free()
		return
	storage.call("fail_next", "write")
	board.call("activate_generator")
	if not _wait_for_state(board, "save_failed"):
		failures.append("persistent board: failed write did not pause play.")
		board.free()
		return
	var dialog: Variant = board.get("recovery_dialogs")
	if board.call("is_generator_enabled") or not str(dialog.get("message")).contains("Injected"):
		failures.append("persistent board: save error details or blocked controls are missing.")
	dialog.call("_on_action", "retry_save")
	if not _wait_for_state(board, "ready") or not _wait_for_saves(board):
		failures.append("persistent board: retry did not confirm the retained change.")
	board.free()


func _test_nondefault_initial_dimensions(failures: Array[String]) -> void:
	var storage: Variant = FIXTURES.create_isolated_storage("board_dimensions")
	var board: Control = MAIN_SCENE.instantiate()
	board.set("save_storage", storage)
	board.set("initial_board_width", 3)
	board.set("initial_board_height", 7)
	(Engine.get_main_loop() as SceneTree).root.add_child(board)
	if not _wait_for_state(board, "ready") or board.get("board").get("width") != 3 or board.get("board").get("height") != 7:
		failures.append("persistent board: confirmed initial dimensions were not displayed.")
	board.free()


func _test_initial_failure_and_retry(failures: Array[String]) -> void:
	var storage: Variant = FIXTURES.create_isolated_storage("board_initial_failure")
	storage.call("fail_next", "write")
	var board: Control = _open_board(storage, failures)
	if board == null:
		return
	if not _wait_for_state(board, "save_failed") or board.call("is_generator_enabled"):
		failures.append("persistent board: initial save failure did not block gameplay.")
	else:
		board.get("recovery_dialogs").call("_on_action", "retry_save")
		if not _wait_for_state(board, "ready"):
			failures.append("persistent board: initial save retry did not enable gameplay.")
	board.free()


func _test_board_actions_and_pending_quit(failures: Array[String]) -> void:
	var storage: Variant = FIXTURES.create_isolated_storage("board_actions")
	var board: Control = _open_board(storage, failures)
	if board == null:
		return
	if not _wait_for_state(board, "ready"):
		failures.append("persistent board: action test initial save failed.")
		board.free()
		return
	board.call("activate_generator")
	var input: Variant = board.get("board_input")
	input.call("begin_drag", Vector2i(1, 0))
	input.call("release_drag", Vector2i(2, 0))
	var cells: Array = board.get("session").call("board_data").get("cells", [])
	var seed_cells: Array = cells.filter(func(cell: Dictionary) -> bool: return cell.get("item_id") == "moonflower_seed")
	if cells.size() != 2 or seed_cells.size() != 1 or seed_cells[0].get("x") != 2:
		failures.append("persistent board: dragging bypassed the persistent session.")
	input.call("request_discard")
	input.call("confirm_discard", true)
	if board.get("session").call("board_data").get("cells", []).size() != 1:
		failures.append("persistent board: confirmed discard bypassed the persistent session.")
	board.call("_request_quit")
	var dialogs: Variant = board.get("recovery_dialogs")
	if not str(dialogs.get("message")).contains("may be lost"):
		failures.append("persistent board: pending quit did not show the loss warning.")
	dialogs.call("_on_action", "wait")
	if not _wait_for_saves(board):
		failures.append("persistent board: waiting did not drain pending actions.")
	board.free()


func _test_goal_and_badge_presentation(failures: Array[String]) -> void:
	var board: Control = _open_board(FIXTURES.create_isolated_storage("board_goals"), failures)
	if board == null:
		return
	if not _wait_for_state(board, "ready"):
		failures.append("persistent board: goal test initial save failed.")
		board.free()
		return
	if not board.get("goal_label").get("text").contains("Generate a seed"):
		failures.append("persistent board: initial goal is not shown.")
	board.call("activate_generator")
	if not board.get("goal_label").get("text").contains("Merge two seeds"):
		failures.append("persistent board: seed merge goal is not shown.")
	board.call("activate_generator")
	_drag(board, Vector2i(1, 0), Vector2i(2, 0))
	board.call("activate_generator")
	board.call("activate_generator")
	_drag(board, Vector2i(1, 0), Vector2i(3, 0))
	_drag(board, Vector2i(2, 0), Vector2i(3, 0))
	if (
		not board.get("goal_label").get("text").contains("BADGE EARNED")
		or not str(board.get("feedback_label").get("text")).contains("badge earned")
	):
		failures.append("persistent board: badge and celebration are not visible.")
	if not _wait_for_saves(board):
		failures.append("persistent board: goal test saves did not finish.")
	board.free()


func _drag(board: Control, source: Vector2i, target: Vector2i) -> void:
	var input: Variant = board.get("board_input")
	input.call("begin_drag", source)
	board.call("_handle_action_result", input.call("release_drag", target))


func _open_board(storage: Variant, failures: Array[String]) -> Control:
	var board: Control = MAIN_SCENE.instantiate()
	if not ("save_storage" in board):
		failures.append("persistent board: isolated save storage cannot be injected.")
		board.free()
		return null
	board.set("save_storage", storage)
	(Engine.get_main_loop() as SceneTree).root.add_child(board)
	return board


func _wait_for_state(board: Control, expected: String) -> bool:
	for _attempt: int in range(500):
		board.call("_process", 0.0)
		if board.get("session").get("state") == expected:
			return true
		OS.delay_msec(1)
	return false


func _wait_for_saves(board: Control) -> bool:
	for _attempt: int in range(500):
		board.call("_process", 0.0)
		if not bool(board.get("session").get("save_pending")):
			return true
		OS.delay_msec(1)
	return false
