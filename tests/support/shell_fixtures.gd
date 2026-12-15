extends RefCounted

# Shared setup for the shell and screen suites: a GameShell over the real authored content with
# isolated storage, and helpers that drive its session the way a player would.

const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")
const SHELL_SCENE: PackedScene = preload("res://scenes/main.tscn")
const DESIGN_SIZE: Vector2 = Vector2(720.0, 1280.0)


# A shell whose new game is saved and ready. The shell's own first-run flow has not run yet:
# nothing happens until shell._process is called.
static func ready_shell(label: String, failures: Array[String], view_size: Vector2 = DESIGN_SIZE) -> GameShell:
	var shell: GameShell = SHELL_SCENE.instantiate() as GameShell
	shell.save_storage = FIXTURES.create_isolated_storage(label)
	(Engine.get_main_loop() as SceneTree).root.add_child(shell)
	shell.set_anchors_preset(Control.PRESET_TOP_LEFT)
	shell.size = view_size
	shell.position = Vector2.ZERO
	if not settle(shell):
		failures.append("%s: the new game was not confirmed (state %s)." % [label, shell.session.state if shell.session != null else "none"])
	return shell


# Runs the board's frame step until every queued snapshot is written.
static func settle(shell: GameShell) -> bool:
	for _attempt: int in range(5000):
		shell.board_view.call("_process", 0.0)
		var session: GameSession = shell.session
		if session.state == "ready" and session.pending_count == 0 and not session.save_pending:
			return true
		OS.delay_msec(1)
	return false


# Plays the dialogue overlay to its end, line by line. Returns the scene ids it showed in order.
static func play_dialogue(shell: GameShell) -> Array[String]:
	var shown: Array[String] = []
	for _step: int in range(200):
		if not shell.dialogue_view.is_open():
			break
		var scene_id: String = str(shell.session.story_data()["active_scene_id"])
		if shown.is_empty() or shown[shown.size() - 1] != scene_id:
			shown.append(scene_id)
		shell.dialogue_view.advance()
		settle(shell)
	return shown


static func board_cells(session: GameSession) -> Array:
	return session.board_data()["cells"]


static func cell_with(session: GameSession, item_id: String) -> Vector2i:
	for cell: Dictionary in board_cells(session):
		if str(cell["item_id"]) == item_id:
			return Vector2i(int(cell["x"]), int(cell["y"]))
	return Vector2i(-1, -1)


# Puts an item on the active board and refreshes the board view, for setting up situations.
static func put_item(shell: GameShell, item_id: String, position: Vector2i) -> void:
	var world: WorldState = shell.session.get("_world") as WorldState
	world.active_board().set_item_at(position.x, position.y, item_id, shell.content.items)
	shell.board_view.call("_sync_board")


static func grant(shell: GameShell, currency_id: String, amount: int) -> void:
	(shell.session.get("_economy") as EconomyState).grant(currency_id, amount)


static func empty_cell(shell: GameShell) -> Vector2i:
	return (shell.session.get("_world") as WorldState).active_board().first_empty_position()


# Screen-space position of a board cell's centre, as the pointer would report it.
static func cell_center(shell: GameShell, cell: Vector2i) -> Vector2:
	var board: BoardView = shell.board_view
	var grid: Rect2 = board.get("_grid_rect")
	var tile: float = float(board.get("_tile_size"))
	var stride: float = tile + board.board_input.cell_gap
	return grid.position + Vector2(stride * float(cell.x) + tile * 0.5, stride * float(cell.y) + tile * 0.5)


static func mouse_event(position: Vector2, pressed: bool) -> InputEventMouseButton:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	event.position = position
	return event


static func touch_event(position: Vector2, pressed: bool) -> InputEventScreenTouch:
	var event: InputEventScreenTouch = InputEventScreenTouch.new()
	event.index = 1
	event.pressed = pressed
	event.position = position
	return event


# Drags one board cell onto another with a pointer ("mouse" or "touch") through the board's input.
static func drag(shell: GameShell, kind: String, source: Vector2i, target: Vector2i) -> void:
	var down: Vector2 = cell_center(shell, source)
	var up: Vector2 = cell_center(shell, target)
	var press: InputEvent = mouse_event(down, true) if kind == "mouse" else touch_event(down, true)
	var release: InputEvent = mouse_event(up, false) if kind == "mouse" else touch_event(up, false)
	shell.board_view.call("_input", press)
	shell.board_view.call("_input", release)
