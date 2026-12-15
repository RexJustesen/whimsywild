extends RefCounted

const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")
const MAIN_SCENE: PackedScene = preload("res://scenes/main.tscn")

const CELL_STRIDE: float = 104.0
const CELL_CENTER: float = 48.0


func run() -> Dictionary:
	var failures: Array[String] = []
	var boards: Array[Control] = []
	var outcomes: Dictionary = {}
	for kind: String in ["mouse", "touch"]:
		var board: Control = MAIN_SCENE.instantiate()
		board.set("save_storage", FIXTURES.create_isolated_storage("parity_" + kind))
		(Engine.get_main_loop() as SceneTree).root.add_child(board)
		boards.append(board)
		for _attempt: int in range(500):
			board.call("_process", 0.0)
			if board.get("session").get("state") == "ready":
				break
			OS.delay_msec(1)
		var input: Variant = board.get("board_input")
		input.call("configure_grid", Rect2(0, 0, 1040, 1040), 96.0, 8.0)
		outcomes[kind] = _run_sequence(kind, board, input, failures)
		if kind == "touch":
			var emulated: InputEventMouseButton = InputEventMouseButton.new()
			emulated.device = InputEvent.DEVICE_ID_EMULATION
			emulated.button_index = MOUSE_BUTTON_LEFT
			emulated.pressed = true
			if input.call("handle_event", emulated, _cell(1)).get("handled", false):
				failures.append("input parity: emulated mouse duplicated touch input.")
	if outcomes["mouse"] != outcomes["touch"]:
		failures.append("input parity: mouse %s and touch %s produced different outcomes." % [outcomes["mouse"], outcomes["touch"]])
	var expected: Array = ["generated", "moved", "generated", "merged", "rejected", "generated", "rejected", "cancelled"]
	for kind: String in ["mouse", "touch"]:
		if outcomes[kind] != expected:
			failures.append("input parity: %s outcomes were %s, expected %s." % [kind, outcomes[kind], expected])
	if boards[0].get("session").call("board_data") != boards[1].get("session").call("board_data"):
		failures.append("input parity: mouse and touch produced different persistent states.")
	for board: Control in boards:
		board.free()
	FIXTURES.cleanup_created_storages()
	return {"tests_run": 4, "failures": failures}


# Move, generator tap, merge, invalid drops, and cancellation through one pointer type.
func _run_sequence(kind: String, board: Control, input: Variant, failures: Array[String]) -> Array:
	var statuses: Array = []
	statuses.append(_tap(kind, input, 0).get("status"))
	statuses.append(_drag(kind, input, 1, 2).get("status"))
	statuses.append(_tap(kind, input, 0).get("status"))
	statuses.append(_drag(kind, input, 1, 2).get("status"))
	statuses.append(_drag(kind, input, 2, 0).get("status"))
	statuses.append(_tap(kind, input, 0).get("status"))
	statuses.append(_drag(kind, input, 1, 2).get("status"))
	statuses.append(_cancelled_drag(kind, input).get("status"))
	var live: Variant = board.get("session")
	var cells: Array = live.call("board_data").get("cells", [])
	if cells.size() != 3:
		failures.append("input parity: %s left %d items; expected generator, seed, and sprout." % [kind, cells.size()])
	return statuses


func _cell(column: int) -> Vector2:
	return Vector2(CELL_CENTER + CELL_STRIDE * float(column), CELL_CENTER)


func _event(kind: String, pressed: bool) -> Variant:
	var event: Variant
	if kind == "mouse":
		event = InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
	else:
		event = InputEventScreenTouch.new()
		event.index = 1
	event.pressed = pressed
	return event


func _tap(kind: String, input: Variant, column: int) -> Dictionary:
	return _drag(kind, input, column, column)


func _drag(kind: String, input: Variant, from_column: int, to_column: int) -> Dictionary:
	input.call("handle_event", _event(kind, true), _cell(from_column))
	return input.call("handle_event", _event(kind, false), _cell(to_column))


func _cancelled_drag(kind: String, input: Variant) -> Dictionary:
	input.call("handle_event", _event(kind, true), _cell(1))
	if kind == "touch":
		var canceled: InputEventScreenTouch = InputEventScreenTouch.new()
		canceled.index = 1
		canceled.canceled = true
		return input.call("handle_event", canceled, _cell(1))
	return input.call("handle_focus_lost")
