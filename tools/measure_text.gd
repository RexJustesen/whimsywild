extends SceneTree
# Captures the real rendered game at the 360 x 640 reference window and measures text.
#
# Run windowed (not --headless) so the board is actually drawn:
#   Godot --path <project> --script res://tools/measure_text.gd
#
# Screenshots are written to the operating-system temp folder as ww_shot_<step>.png.
# For each text element it prints the ink height in pixels: the number of pixel rows between
# the first and last row that differs strongly from the element's own background, per text
# line. All-caps lines (the button labels) measure cap height; mixed-case lines also include
# ascenders and descenders. Saves go to an isolated test profile, never a real save.

const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")
const MAIN_SCENE: PackedScene = preload("res://scenes/main.tscn")
const MINIMUM_INK_HEIGHT: int = 14

var _board: Control
var _shell: Control
var _failed: bool = false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(360, 640))
	await process_frame
	await process_frame
	_shell = MAIN_SCENE.instantiate()
	_shell.set("save_storage", FIXTURES.create_isolated_storage("text_measure"))
	_shell.size = Vector2(360, 640)
	_shell.position = Vector2.ZERO
	root.add_child(_shell)
	await process_frame
	_board = _shell.get("board_view")
	if _board == null:
		printerr("MEASURE FAILED: game shell did not create BoardView.")
		quit(1)
		return
	await _settle()
	await _shot("1_initial", true)
	for _index: int in range(4):
		_board.call("activate_generator")
	await _settle()
	await _shot("1b_seeds", false)
	_drag(Vector2i(1, 0), Vector2i(2, 0))
	_drag(Vector2i(3, 0), Vector2i(4, 0))
	await _settle()
	await _shot("2_sprouts", false)
	_drag(Vector2i(2, 0), Vector2i(4, 0))
	await _settle()
	await _shot("3_bloom_ready", true)
	_board.get("fulfill_button").emit_signal("pressed")
	await _shot("4_fulfilled_pending", false)
	await _settle()
	await _shot("5_fulfilled_saved", true)
	FIXTURES.cleanup_created_storages()
	_shell.free()
	quit(1 if _failed else 0)


func _shot(step: String, measure: bool) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	var path: String = OS.get_environment("TEMP").path_join("ww_shot_%s.png" % step)
	image.save_png(path)
	print("[%s] saved %s %s" % [step, path, str(image.get_size())])
	if measure:
		_measure_text(image)


func _measure_text(image: Image) -> void:
	var scale: float = float(image.get_width()) / 720.0
	var targets: Array[Dictionary] = [
		{"name": "marks", "control": _board.get("mark_labels")["bronze_marks"], "inset": 0.0},
		{"name": "status", "control": _board.get("not_saved_label").get_parent()},
		{"name": "goal", "control": _board.get("goal_label")},
		{"name": "order", "control": _board.get("order_label").get_parent(), "trim_right": 76.0},
		{"name": "FULFILL", "control": _board.get("fulfill_button")},
		{"name": "DISCARD", "control": _board.get("discard_button")},
		{"name": "feedback", "control": _board.get("feedback_label").get_parent()}
	]
	for target: Dictionary in targets:
		var control: Control = target["control"]
		var rect: Rect2 = Rect2(control.global_position * scale, control.size * scale).grow(-float(target.get("inset", 5.0)))
		# The reward icon sits at the right edge of the order panel; measure the text only.
		rect.size.x -= float(target.get("trim_right", 0.0)) * scale
		var background: Color = image.get_pixel(int(rect.position.x) + 1, int(rect.position.y) + 1)
		var lines: Array[int] = []
		var start: int = -1
		var previous: int = -1
		for y: int in range(int(rect.position.y), int(rect.end.y)):
			var has_ink: bool = false
			for x: int in range(int(rect.position.x), int(rect.end.x)):
				if absf(image.get_pixel(x, y).get_luminance() - background.get_luminance()) > 0.3:
					has_ink = true
					break
			if not has_ink:
				continue
			if start < 0:
				start = y
			elif y != previous + 1:
				lines.append(previous - start + 1)
				start = y
			previous = y
		if start >= 0:
			lines.append(previous - start + 1)
		var small: Array[int] = lines.filter(func(height: int) -> bool: return height < MINIMUM_INK_HEIGHT)
		if not small.is_empty() or lines.is_empty():
			_failed = true
		print("  ink height px | %-9s lines %s -> %s" % [target["name"], str(lines), "PASS" if small.is_empty() and not lines.is_empty() else "FAIL"])


func _drag(source: Vector2i, target: Vector2i) -> void:
	var input: Variant = _board.get("board_input")
	input.call("begin_drag", source)
	_board.call("_handle_action_result", input.call("release_drag", target))


func _settle() -> void:
	for _attempt: int in range(600):
		await process_frame
		var session: Variant = _board.get("session")
		if session.get("state") == "ready" and not bool(session.get("save_pending")):
			return
