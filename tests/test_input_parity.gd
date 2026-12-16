extends RefCounted

const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")
const WORLD_FX: Script = preload("res://tests/support/world_fixtures.gd")
const MAIN_SCENE: PackedScene = preload("res://scenes/board.tscn")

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
	_test_crate_drop_parity(failures)
	_test_dialogue_pointer_parity(failures)
	FIXTURES.cleanup_created_storages()
	return {"tests_run": 6, "failures": failures}


# Dropping finished and unfinished items on the outbound crate gives the same results and the same
# saved state whether the pointer is a mouse or a touch.
func _test_crate_drop_parity(failures: Array[String]) -> void:
	var outcomes: Dictionary = {}
	var states: Dictionary = {}
	var content: ContentRegistry = ContentRegistry.new()
	if not content.load_from_file():
		failures.append("crate parity: the authored content did not load.")
		return
	for kind: String in ["mouse", "touch"]:
		var board: Control = MAIN_SCENE.instantiate()
		board.set("save_storage", FIXTURES.create_isolated_storage("crate_parity_" + kind))
		board.call("attach_world_content", content)
		(Engine.get_main_loop() as SceneTree).root.add_child(board)
		for _attempt: int in range(500):
			board.call("_process", 0.0)
			if board.get("session").get("state") == "ready":
				break
			OS.delay_msec(1)
		var session: GameSession = board.get("session")
		var crate: Vector2i = (session.get("_world") as WorldState).active_board().find_item_positions("outbound_crate")[0]
		var input: Variant = board.get("board_input")
		input.call("configure_grid", Rect2(0, 0, 1040, 1040), 96.0, 8.0)
		var statuses: Array = []
		for item_id: String in ["moonflower_bloom", "moonflower_seed", "moonflower_bloom"]:
			# Every accepted action replaces the session's world state, so it is fetched again each time.
			var world: WorldState = session.get("_world") as WorldState
			var source: Vector2i = world.active_board().first_empty_position()
			world.active_board().set_item_at(source.x, source.y, item_id, content.items)
			board.call("_sync_board")
			statuses.append(_drag_cells(kind, input, source, crate).get("status"))
			if item_id == "moonflower_bloom" and statuses.size() == 1:
				var after: WorldState = session.get("_world") as WorldState
				for _fill: int in range(3):
					after.tray().add_item("moonflower_bloom", "verdant_hollow")
		outcomes[kind] = statuses
		states[kind] = [session.board_data(), session.world_data()["nursery_tray"]]
		board.free()
	if outcomes["mouse"] != outcomes["touch"] or outcomes["mouse"] != ["sent_to_tray", "not_finished", "tray_full"]:
		failures.append("crate parity: mouse %s and touch %s must both send, refuse the seed, and report a full tray." % [outcomes.get("mouse"), outcomes.get("touch")])
	if states["mouse"] != states["touch"]:
		failures.append("crate parity: mouse and touch left different boards or trays.")


func _drag_cells(kind: String, input: Variant, source: Vector2i, target: Vector2i) -> Dictionary:
	var down: Vector2 = Vector2(CELL_CENTER + CELL_STRIDE * float(source.x), CELL_CENTER + CELL_STRIDE * float(source.y))
	var up: Vector2 = Vector2(CELL_CENTER + CELL_STRIDE * float(target.x), CELL_CENTER + CELL_STRIDE * float(target.y))
	input.call("handle_event", _event(kind, true), down)
	return input.call("handle_event", _event(kind, false), up)


# One press advances the dialogue by one line for a mouse and for a touch; releases, other buttons,
# cancelled touches, and mouse events emulated from touch do nothing.
func _test_dialogue_pointer_parity(failures: Array[String]) -> void:
	var lines: Dictionary = {}
	for kind: String in ["mouse", "touch"]:
		var context: Dictionary = WORLD_FX.ready_context("dialogue_parity_" + kind, failures)
		if context.is_empty():
			return
		var view: DialogueView = DialogueView.new()
		(Engine.get_main_loop() as SceneTree).root.add_child(view)
		view.setup(context["session"], context["content"])
		if not context["session"].story_data()["active_scene_id"].is_empty():
			view.open_active_scene()
		else:
			view.begin_scene("nursery_opening_01")
		var visited: Array = []
		for step: int in range(3):
			var handled: bool = view.handle_pointer(_event(kind, true))
			var released: bool = view.handle_pointer(_event(kind, false))
			WORLD_FX.drain(context["session"])
			visited.append([handled, released, int(context["session"].story_data()["active_line_index"]), str(context["session"].story_data()["active_scene_id"])])
		lines[kind] = visited
		view.free()
	if lines["mouse"] != lines["touch"]:
		failures.append("dialogue parity: mouse %s and touch %s must advance identically." % [str(lines["mouse"]), str(lines["touch"])])
	if lines["mouse"] != [[true, false, 1, "nursery_opening_01"], [true, false, 2, "nursery_opening_01"], [true, false, 0, "nursery_arrival_02"]]:
		failures.append("dialogue parity: each press must advance exactly one line (%s)." % str(lines["mouse"]))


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
