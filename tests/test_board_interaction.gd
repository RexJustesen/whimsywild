extends RefCounted

const BOARD_INPUT_PATH: String = "res://scripts/ui/board_input.gd"
const BOARD_RULES_PATH: String = "res://scripts/game/board_rules.gd"
const BOARD_STATE_PATH: String = "res://scripts/game/board_state.gd"
const CATALOG_PATH: String = "res://scripts/game/item_catalog.gd"


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	var input_script: Script = load(BOARD_INPUT_PATH) as Script if ResourceLoader.exists(BOARD_INPUT_PATH) else null
	var rules_script: Script = load(BOARD_RULES_PATH) as Script if ResourceLoader.exists(BOARD_RULES_PATH) else null
	var board_script: Script = load(BOARD_STATE_PATH) as Script if ResourceLoader.exists(BOARD_STATE_PATH) else null
	var catalog_script: Script = load(CATALOG_PATH) as Script if ResourceLoader.exists(CATALOG_PATH) else null

	tests_run += 1
	_test_selection_requires_an_occupied_cell(input_script, rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_drag_cancel_restores_the_source(input_script, rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_outside_board_release_cancels(input_script, rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_focus_loss_cancels_drag(input_script, rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_discard_waits_for_confirmation(input_script, rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_cancelled_discard_keeps_item(input_script, rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_confirmed_discard_removes_selected_item(input_script, rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_mouse_drag_moves_through_normalized_path(input_script, rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_touch_drag_uses_the_same_rules(input_script, rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_emulated_mouse_after_touch_is_suppressed(input_script, rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_physical_mouse_after_touch_is_not_suppressed(input_script, rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_emulated_touch_does_not_duplicate_mouse(input_script, rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_tapping_a_generator_activates_it_only_when_wired(input_script, rules_script, board_script, catalog_script, failures)

	return {
		"tests_run": tests_run,
		"failures": failures
	}


func _test_tapping_a_generator_activates_it_only_when_wired(
	input_script: Script, rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var input: Variant = _new_input(input_script, rules_script, board_script, catalog_script, failures, "generator tap")
	if input == null:
		return
	var board: Variant = input.get("rules").get("board")
	var catalog: Variant = (load(CATALOG_PATH) as Script).new()
	catalog.call("load_from_file")
	board.call("set_item_at", 0, 0, "moonflower_generator", catalog)
	board.call("set_item_at", 3, 0, "moonflower_seed", catalog)
	input.call("begin_drag", Vector2i(0, 0))
	var unwired: Dictionary = input.call("release_drag", Vector2i(0, 0))
	if unwired.get("status") != "cancelled":
		failures.append("generator tap: without an activation handler a tap must simply cancel.")
	var activations: Array[Vector2i] = []
	input.set("activate_action", func(position: Vector2i) -> Dictionary:
		activations.append(position)
		return {"status": "generated", "position": position, "item_id": "moonflower_seed", "message": ""}
	)
	input.call("begin_drag", Vector2i(0, 0))
	var tapped: Dictionary = input.call("release_drag", Vector2i(0, 0))
	if tapped.get("status") != "generated" or activations != [Vector2i(0, 0)]:
		failures.append("generator tap: tapping the generator must call the activation handler once with its cell.")
	input.call("begin_drag", Vector2i(3, 0))
	var seed_tap: Dictionary = input.call("release_drag", Vector2i(3, 0))
	if seed_tap.get("status") != "cancelled" or activations.size() != 1:
		failures.append("generator tap: tapping an ordinary item must never activate anything.")
	input.call("begin_drag", Vector2i(0, 0))
	var dragged: Dictionary = input.call("release_drag", Vector2i(1, 0))
	if dragged.get("status") != "moved" or activations.size() != 1 or board.call("get_item_at", 1, 0) != "moonflower_generator":
		failures.append("generator tap: dragging the generator must move it without activating it.")


func _test_selection_requires_an_occupied_cell(
	input_script: Script, rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var input: Variant = _new_input(input_script, rules_script, board_script, catalog_script, failures, "selection")
	if input == null:
		return
	var board: Variant = input.get("rules").get("board")
	if bool(input.call("select_cell", Vector2i(0, 0))):
		failures.append("selection: an empty cell must not be selectable.")
		return
	_place_seed(board, failures, "selection")
	if not bool(input.call("select_cell", Vector2i(0, 0))):
		failures.append("selection: an occupied cell should be selectable.")


func _test_drag_cancel_restores_the_source(
	input_script: Script, rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var input: Variant = _new_input(input_script, rules_script, board_script, catalog_script, failures, "drag cancellation")
	if input == null:
		return
	var board: Variant = input.get("rules").get("board")
	_place_seed(board, failures, "drag cancellation")
	input.call("begin_drag", Vector2i(0, 0))
	var result: Dictionary = input.call("cancel_drag")
	if result.get("status") != "cancelled" or board.call("get_item_at", 0, 0) != "moonflower_seed":
		failures.append("drag cancellation: cancel must restore the source item without changing the board.")


func _test_outside_board_release_cancels(
	input_script: Script, rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var input: Variant = _new_input(input_script, rules_script, board_script, catalog_script, failures, "outside release")
	if input == null:
		return
	var board: Variant = input.get("rules").get("board")
	_place_seed(board, failures, "outside release")
	input.call("begin_drag", Vector2i(0, 0))
	var result: Dictionary = input.call("release_drag", null)
	if result.get("status") != "rejected" or not str(result.get("message", "")).contains("outside the board"):
		failures.append("outside release: dropping outside the board must show explicit rejection feedback.")
	if board.call("get_item_at", 0, 0) != "moonflower_seed":
		failures.append("outside release: an invalid outside drop must preserve the source.")


func _test_focus_loss_cancels_drag(
	input_script: Script, rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var input: Variant = _new_input(input_script, rules_script, board_script, catalog_script, failures, "focus loss")
	if input == null:
		return
	var board: Variant = input.get("rules").get("board")
	_place_seed(board, failures, "focus loss")
	input.call("begin_drag", Vector2i(0, 0))
	var result: Dictionary = input.call("handle_focus_lost")
	if result.get("status") != "cancelled" or board.call("get_item_at", 0, 0) != "moonflower_seed":
		failures.append("focus loss: an active drag must cancel and leave the source untouched.")


func _test_discard_waits_for_confirmation(
	input_script: Script, rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var input: Variant = _new_input(input_script, rules_script, board_script, catalog_script, failures, "discard confirmation")
	if input == null:
		return
	var board: Variant = input.get("rules").get("board")
	_place_seed(board, failures, "discard confirmation")
	input.call("select_cell", Vector2i(0, 0))
	var before: Dictionary = board.call("to_data")
	if not bool(input.call("request_discard")):
		failures.append("discard confirmation: selected item should open a confirmation request.")
		return
	if board.call("to_data") != before:
		failures.append("discard confirmation: requesting confirmation must not remove the item.")


func _test_cancelled_discard_keeps_item(
	input_script: Script, rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var input: Variant = _new_input(input_script, rules_script, board_script, catalog_script, failures, "cancel discard")
	if input == null:
		return
	var board: Variant = input.get("rules").get("board")
	_place_seed(board, failures, "cancel discard")
	input.call("select_cell", Vector2i(0, 0))
	input.call("request_discard")
	var result: Dictionary = input.call("confirm_discard", false)
	if result.get("status") != "discard_cancelled" or board.call("get_item_at", 0, 0) != "moonflower_seed":
		failures.append("cancel discard: declining confirmation must preserve the selected item.")


func _test_confirmed_discard_removes_selected_item(
	input_script: Script, rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var input: Variant = _new_input(input_script, rules_script, board_script, catalog_script, failures, "confirmed discard")
	if input == null:
		return
	var board: Variant = input.get("rules").get("board")
	_place_seed(board, failures, "confirmed discard")
	input.call("select_cell", Vector2i(0, 0))
	input.call("request_discard")
	var result: Dictionary = input.call("confirm_discard", true)
	if result.get("status") != "discarded" or board.call("get_item_at", 0, 0) != "":
		failures.append("confirmed discard: accepting confirmation must remove the selected item.")


func _test_mouse_drag_moves_through_normalized_path(
	input_script: Script, rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var input: Variant = _new_input(input_script, rules_script, board_script, catalog_script, failures, "mouse drag")
	if input == null:
		return
	var board: Variant = input.get("rules").get("board")
	_place_seed(board, failures, "mouse drag")
	input.call("configure_grid", Rect2(0, 0, 208, 104), 96.0, 8.0)
	var down: InputEventMouseButton = InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	var up: InputEventMouseButton = InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	input.call("handle_event", down, Vector2(40, 40))
	var result: Dictionary = input.call("handle_event", up, Vector2(150, 40))
	if result.get("status") != "moved" or board.call("get_item_at", 1, 0) != "moonflower_seed":
		failures.append("mouse drag: normalized pointer release should move the seed through board rules.")


func _test_touch_drag_uses_the_same_rules(
	input_script: Script, rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var input: Variant = _new_input(input_script, rules_script, board_script, catalog_script, failures, "touch drag")
	if input == null:
		return
	var board: Variant = input.get("rules").get("board")
	_place_seed(board, failures, "touch drag")
	input.call("configure_grid", Rect2(0, 0, 208, 104), 96.0, 8.0)
	var down: InputEventScreenTouch = InputEventScreenTouch.new()
	down.index = 3
	down.pressed = true
	var up: InputEventScreenTouch = InputEventScreenTouch.new()
	up.index = 3
	up.pressed = false
	input.call("handle_event", down, Vector2(40, 40))
	var result: Dictionary = input.call("handle_event", up, Vector2(150, 40))
	if result.get("status") != "moved" or board.call("get_item_at", 1, 0) != "moonflower_seed":
		failures.append("touch drag: touch release should use the same move rules as mouse input.")


func _test_emulated_mouse_after_touch_is_suppressed(
	input_script: Script, rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var input: Variant = _new_input(input_script, rules_script, board_script, catalog_script, failures, "touch emulation")
	if input == null:
		return
	var board: Variant = input.get("rules").get("board")
	_place_seed(board, failures, "touch emulation")
	input.call("configure_grid", Rect2(0, 0, 208, 104), 96.0, 8.0)
	var touch_down: InputEventScreenTouch = InputEventScreenTouch.new()
	touch_down.index = 0
	touch_down.pressed = true
	var touch_up: InputEventScreenTouch = InputEventScreenTouch.new()
	touch_up.index = 0
	touch_up.pressed = false
	input.call("handle_event", touch_down, Vector2(40, 40))
	input.call("handle_event", touch_up, Vector2(40, 40))
	var emulated_down: InputEventMouseButton = InputEventMouseButton.new()
	emulated_down.device = InputEvent.DEVICE_ID_EMULATION
	emulated_down.button_index = MOUSE_BUTTON_LEFT
	emulated_down.pressed = true
	var emulated_up: InputEventMouseButton = InputEventMouseButton.new()
	emulated_up.device = InputEvent.DEVICE_ID_EMULATION
	emulated_up.button_index = MOUSE_BUTTON_LEFT
	emulated_up.pressed = false
	var duplicate_result: Dictionary = input.call("handle_event", emulated_down, Vector2(40, 40))
	input.call("handle_event", emulated_up, Vector2(40, 40))
	if duplicate_result.get("handled", false) or board.call("get_item_at", 0, 0) != "moonflower_seed":
		failures.append("touch emulation: duplicate mouse events after touch must not start a second action.")


func _test_physical_mouse_after_touch_is_not_suppressed(
	input_script: Script, rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var input: Variant = _new_input(input_script, rules_script, board_script, catalog_script, failures, "physical mouse after touch")
	if input == null:
		return
	var board: Variant = input.get("rules").get("board")
	_place_seed(board, failures, "physical mouse after touch")
	input.call("configure_grid", Rect2(0, 0, 208, 104), 96.0, 8.0)
	var touch_down: InputEventScreenTouch = InputEventScreenTouch.new()
	touch_down.pressed = true
	var touch_up: InputEventScreenTouch = InputEventScreenTouch.new()
	touch_up.pressed = false
	input.call("handle_event", touch_down, Vector2(40, 40))
	input.call("handle_event", touch_up, Vector2(40, 40))
	var mouse_down: InputEventMouseButton = InputEventMouseButton.new()
	mouse_down.button_index = MOUSE_BUTTON_LEFT
	mouse_down.pressed = true
	var mouse_up: InputEventMouseButton = InputEventMouseButton.new()
	mouse_up.button_index = MOUSE_BUTTON_LEFT
	mouse_up.pressed = false
	input.call("handle_event", mouse_down, Vector2(40, 40))
	var result: Dictionary = input.call("handle_event", mouse_up, Vector2(150, 40))
	if result.get("status") != "moved" or board.call("get_item_at", 1, 0) != "moonflower_seed":
		failures.append("physical mouse after touch: a real mouse must remain usable immediately after touch.")


func _test_emulated_touch_does_not_duplicate_mouse(
	input_script: Script, rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var input: Variant = _new_input(input_script, rules_script, board_script, catalog_script, failures, "emulated touch")
	if input == null:
		return
	var board: Variant = input.get("rules").get("board")
	_place_seed(board, failures, "emulated touch")
	input.call("configure_grid", Rect2(0, 0, 208, 104), 96.0, 8.0)
	var touch_down: InputEventScreenTouch = InputEventScreenTouch.new()
	touch_down.device = InputEvent.DEVICE_ID_EMULATION
	touch_down.pressed = true
	var result: Dictionary = input.call("handle_event", touch_down, Vector2(40, 40))
	if result.get("handled", false):
		failures.append("emulated touch: synthetic touch must not start a duplicate drag.")


func _new_input(
	input_script: Script,
	rules_script: Script,
	board_script: Script,
	catalog_script: Script,
	failures: Array[String],
	test_name: String
) -> Variant:
	if input_script == null:
		failures.append("%s: BoardInput implementation is not present yet." % test_name)
		return null
	if rules_script == null or board_script == null or catalog_script == null:
		failures.append("%s: BoardInput dependencies are unavailable." % test_name)
		return null
	var catalog: Variant = catalog_script.new()
	if not bool(catalog.call("load_from_file")):
		failures.append("%s: could not load test catalog." % test_name)
		return null
	var board: Variant = board_script.new()
	var rules: Variant = rules_script.new(catalog, board)
	var input: Variant = input_script.new(rules)
	input.call("configure_grid", Rect2(0, 0, 520, 624), 96.0, 8.0)
	return input


func _place_seed(board: Variant, failures: Array[String], test_name: String) -> void:
	var catalog: Variant = (load(CATALOG_PATH) as Script).new()
	catalog.call("load_from_file")
	if not bool(board.call("set_item_at", 0, 0, "moonflower_seed", catalog)):
		failures.append("%s: could not place the seed fixture." % test_name)
