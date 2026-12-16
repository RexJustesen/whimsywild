extends SceneTree
# Measures the time from an accepted action to the next drawn frame (the first visible
# response) for generation, move, merge, and rejection at the 360 x 640 reference window.
#
# Run windowed (not --headless) so frames are really drawn:
#   Godot --path <project> --script res://tools/measure_response.gd
# These are synthetic samples: the pointer-driven code path is invoked directly, so
# operating-system input latency is not included. Saves go to an isolated test profile.

const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")
const MAIN_SCENE: PackedScene = preload("res://scenes/main.tscn")
const ATTEMPTS: int = 20
const THRESHOLD_MS: float = 100.0
const REQUIRED_FRACTION: float = 0.95

var _board: Control
var _shell: Control


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(360, 640))
	await process_frame
	await process_frame
	_shell = MAIN_SCENE.instantiate()
	_shell.set("save_storage", FIXTURES.create_isolated_storage("response_timing"))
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
	var results: Dictionary = {
		"generate": await _measure_generation(),
		"move": await _measure_moves(),
		"merge": await _measure_merges(),
		"reject": await _measure_rejections()
	}
	var all_passed: bool = true
	print("Window %s (reference 360x640), renderer %s" % [str(DisplayServer.window_get_size()), str(ProjectSettings.get_setting("rendering/renderer/rendering_method"))])
	for action: String in results:
		var samples: Array[float] = results[action]
		var within: int = 0
		var worst: float = 0.0
		for sample: float in samples:
			if sample <= THRESHOLD_MS:
				within += 1
			worst = maxf(worst, sample)
		var passed: bool = samples.size() == ATTEMPTS and float(within) / float(ATTEMPTS) >= REQUIRED_FRACTION
		all_passed = all_passed and passed
		print("%s: %d/%d within %.0f ms, worst %.2f ms -> %s" % [action, within, ATTEMPTS, THRESHOLD_MS, worst, "PASS" if passed else "FAIL"])
		print("  samples (ms): %s" % ", ".join(samples.map(func(value: float) -> String: return "%.2f" % value)))
	FIXTURES.cleanup_created_storages()
	_shell.free()
	quit(0 if all_passed else 1)


func _measure_generation() -> Array[float]:
	var samples: Array[float] = []
	for _index: int in range(ATTEMPTS):
		samples.append(await _timed(func() -> void: _board.call("activate_generator")))
		await _settle()
	await _clear_board()
	return samples


func _measure_moves() -> Array[float]:
	_board.call("activate_generator")
	await _settle()
	var samples: Array[float] = []
	var from_cell: Vector2i = Vector2i(1, 0)
	var to_cell: Vector2i = Vector2i(1, 1)
	for _index: int in range(ATTEMPTS):
		var source: Vector2i = from_cell
		var target: Vector2i = to_cell
		samples.append(await _timed(func() -> void: _drag(source, target)))
		await _settle()
		from_cell = target
		to_cell = source
	await _clear_board()
	return samples


func _measure_merges() -> Array[float]:
	var samples: Array[float] = []
	for _index: int in range(ATTEMPTS):
		_board.call("activate_generator")
		_board.call("activate_generator")
		await _settle()
		samples.append(await _timed(func() -> void: _drag(Vector2i(1, 0), Vector2i(2, 0))))
		await _settle()
		_discard(Vector2i(2, 0))
		await _settle()
	await _clear_board()
	return samples


func _measure_rejections() -> Array[float]:
	_board.call("activate_generator")
	await _settle()
	var samples: Array[float] = []
	for _index: int in range(ATTEMPTS):
		samples.append(await _timed(func() -> void: _drag(Vector2i(1, 0), Vector2i(0, 0))))
		await _settle()
	await _clear_board()
	return samples


func _timed(action: Callable) -> float:
	var started: int = Time.get_ticks_usec()
	action.call()
	await RenderingServer.frame_post_draw
	return float(Time.get_ticks_usec() - started) / 1000.0


func _drag(source: Vector2i, target: Vector2i) -> void:
	var input: Variant = _board.get("board_input")
	input.call("begin_drag", source)
	_board.call("_handle_action_result", input.call("release_drag", target))


func _discard(position: Vector2i) -> void:
	var input: Variant = _board.get("board_input")
	input.call("select_cell", position)
	input.call("request_discard")
	_board.call("_handle_action_result", input.call("confirm_discard", true))


# Removes every non-generator item so each measurement starts from a similar board.
func _clear_board() -> void:
	var board_state: Variant = _board.get("board")
	for position: Vector2i in board_state.call("find_item_positions", "moonflower_seed"):
		_discard(position)
	for position: Vector2i in board_state.call("find_item_positions", "moonflower_sprout"):
		_discard(position)
	await _settle()


# Waits until every queued save has been confirmed, so queue capacity never skews a sample.
func _settle() -> void:
	for _attempt: int in range(600):
		await process_frame
		var session: Variant = _board.get("session")
		if session.get("state") == "ready" and not bool(session.get("save_pending")):
			return
