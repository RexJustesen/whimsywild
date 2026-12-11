extends RefCounted

const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")
const MAIN_SCENE: PackedScene = preload("res://scenes/main.tscn")


func run() -> Dictionary:
	var failures: Array[String] = []
	var boards: Array[Control] = []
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
		board.get("generator_button").emit_signal("pressed")
		var input: Variant = board.get("board_input")
		input.call("configure_grid", Rect2(0, 0, 1040, 1040), 96.0, 8.0)
		var down: Variant
		var up: Variant
		if kind == "mouse":
			down = InputEventMouseButton.new()
			up = InputEventMouseButton.new()
			down.button_index = MOUSE_BUTTON_LEFT
			up.button_index = MOUSE_BUTTON_LEFT
		else:
			down = InputEventScreenTouch.new()
			up = InputEventScreenTouch.new()
			down.index = 1
			up.index = 1
		down.pressed = true
		up.pressed = false
		input.call("handle_event", down, Vector2(48, 48))
		var result: Dictionary = input.call("handle_event", up, Vector2(152, 48))
		if result.get("status") != "moved":
			failures.append("input parity: %s could not move an item." % kind)
		if kind == "touch":
			var emulated: InputEventMouseButton = InputEventMouseButton.new()
			emulated.device = InputEvent.DEVICE_ID_EMULATION
			emulated.button_index = MOUSE_BUTTON_LEFT
			emulated.pressed = true
			if input.call("handle_event", emulated, Vector2(152, 48)).get("handled", false):
				failures.append("input parity: emulated mouse duplicated touch input.")
	if boards[0].get("session").call("board_data") != boards[1].get("session").call("board_data"):
		failures.append("input parity: mouse and touch produced different persistent states.")
	for board: Control in boards:
		board.free()
	FIXTURES.cleanup_created_storages()
	return {"tests_run": 4, "failures": failures}
