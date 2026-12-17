extends SceneTree
# Cross-process close/reopen check for the Nursery hub and Moonflower loop.
#
#   Godot --headless --path <project> --script res://tools/cross_process_reopen.gd -- play   <storage-dir>
#   Godot --headless --path <project> --script res://tools/cross_process_reopen.gd -- verify <storage-dir>
#
# "play" finishes the opening, fulfills the first order, installs the courtyard through its
# area sheet, plays the board, returns to the hub, records the state, and exits.
# "verify" runs in a NEW process, reopens
# the same storage (choosing the newest candidate if the conservative recovery prompt
# appears), and requires the exact same board, generator, order, balance, and progress.
# The storage directory must be an empty, disposable folder; it is never a real player save.

const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")
const MAIN_SCENE: PackedScene = preload("res://scenes/main.tscn")

var _shell: Control
var _board: Control


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() != 2 or not ["play", "verify"].has(args[0]):
		printerr("usage: -- play|verify <storage-dir>")
		quit(2)
		return
	var storage: Variant = FIXTURES.IsolatedStorage.new()
	storage.call("configure", args[1])
	_shell = MAIN_SCENE.instantiate()
	_shell.set("save_storage", storage)
	root.add_child(_shell)
	for _attempt: int in range(120):
		await process_frame
		if _shell.get("board_view") != null and _shell.get("dialogue_view") != null:
			break
	_board = _shell.get("board_view")
	if _board == null:
		printerr("FAIL: the game shell did not create its board view.")
		quit(1)
		return
	var code: int = 0
	if args[0] == "play":
		code = await _play(args[1])
	else:
		code = await _verify(args[1])
	var session: Variant = _board.get("session")
	if session != null:
		session.call("finish_writer")
	_shell.free()
	quit(code)


func _play(directory: String) -> int:
	if not await _wait_for_state("ready"):
		printerr("FAIL: the new game did not become ready.")
		return 1
	# A brand-new game opens the first story scene by itself; play it to the end.
	if not await _finish_dialogue():
		printerr("FAIL: the opening scene did not finish.")
		return 1
	var hub: HubView = _shell.get("nursery_view")
	if int(_shell.get("current_screen")) != GameShell.Screen.NURSERY:
		printerr("FAIL: opening did not leave the player in the Nursery hub.")
		return 1
	hub.board_icon.pressed.emit()
	await process_frame
	if int(_shell.get("current_screen")) != GameShell.Screen.BOARD:
		printerr("FAIL: the hub board icon did not open the board.")
		return 1
	for _index: int in range(4):
		_board.call("activate_generator")
	var seeds: Array[Vector2i] = _seed_cells()
	if seeds.size() != 4:
		printerr("FAIL: expected 4 seeds on the board, found %d." % seeds.size())
		return 1
	_drag(seeds[0], seeds[1])
	_drag(seeds[2], seeds[3])
	_drag(seeds[1], seeds[3])
	_board.get("fulfill_button").emit_signal("pressed")
	if not await _wait_for_saves():
		printerr("FAIL: saves were not confirmed.")
		return 1
	# The first fulfilled order starts its own story scene.
	if not await _finish_dialogue():
		printerr("FAIL: the first-order scene did not finish.")
		return 1
	if not await _wait_for_saves():
		printerr("FAIL: saves were not confirmed after the story.")
		return 1
	_board.get("nursery_button").emit_signal("pressed")
	if int(_shell.get("current_screen")) != GameShell.Screen.NURSERY:
		printerr("FAIL: the board did not return to the hub.")
		return 1
	(hub.area_buttons["courtyard"] as Button).pressed.emit()
	if not hub.area_sheet.visible or hub.area_sheet.confirm_button.disabled:
		printerr("FAIL: the courtyard area sheet did not offer the earned upgrade.")
		return 1
	hub.area_sheet.confirm_button.pressed.emit()
	if not await _wait_for_saves():
		printerr("FAIL: the courtyard upgrade was not saved.")
		return 1
	var session: GameSession = _board.get("session")
	if not (session.nursery_data()["installed_upgrade_ids"] as Array).has("clear_the_courtyard") \
			or session.hub_view("nursery")["areas"][0]["state"] != "restored":
		printerr("FAIL: installing the courtyard did not restore its hub area.")
		return 1
	hub.board_icon.pressed.emit()
	if int(_shell.get("current_screen")) != GameShell.Screen.BOARD \
			or _board.call("activate_generator").get("status") != "generated":
		printerr("FAIL: the board could not be played after installing the upgrade.")
		return 1
	if not await _wait_for_saves():
		printerr("FAIL: board play after the upgrade was not saved.")
		return 1
	_board.get("nursery_button").emit_signal("pressed")
	if int(_shell.get("current_screen")) != GameShell.Screen.NURSERY:
		printerr("FAIL: the board did not return to the hub after play.")
		return 1
	var snapshot: String = _state_text()
	var file: FileAccess = FileAccess.open(directory.path_join("expected_state.txt"), FileAccess.WRITE)
	if file == null:
		printerr("FAIL: could not record the expected state.")
		return 1
	file.store_string(snapshot)
	file.close()
	print("PLAY OK: balance %d, order text %s" % [_board.get("session").call("balance"), str(_board.get("order_label").get("text")).replace("\n", " / ")])
	return 0


func _verify(directory: String) -> int:
	var file: FileAccess = FileAccess.open(directory.path_join("expected_state.txt"), FileAccess.READ)
	if file == null:
		printerr("FAIL: no recorded state to compare with.")
		return 1
	var expected: String = file.get_as_text()
	file.close()
	var session: Variant = _board.get("session")
	for _attempt: int in range(600):
		_board.call("_process", 0.0)
		if ["ready", "recovery_choice", "load_failed"].has(str(session.get("state"))):
			break
		await process_frame
	if session.get("state") == "recovery_choice":
		var newest: String = ""
		var newest_generation: int = -1
		for candidate: Dictionary in session.get("candidates"):
			var generation: int = int(candidate["snapshot"]["generation"])
			if generation > newest_generation:
				newest_generation = generation
				newest = str(candidate["id"])
		_board.get("recovery_dialogs").call("_on_action", "candidate:" + newest)
		print("note: recovery prompt appeared; selected the newest candidate (%s)." % newest)
	if not await _wait_for_state("ready"):
		printerr("FAIL: the reopened game is not ready (state %s)." % str(session.get("state")))
		return 1
	_shell.call("_process", 0.0)
	var hub: HubView = _shell.get("nursery_view")
	if int(_shell.get("current_screen")) != GameShell.Screen.NURSERY \
			or hub.hub_id != "nursery" \
			or hub.session.hub_view("nursery")["areas"][0]["state"] != "restored":
		printerr("FAIL: reopening did not show the restored Nursery hub.")
		return 1
	var actual: String = _state_text()
	if actual != expected:
		printerr("FAIL: reopened state differs.\n expected %s\n actual   %s" % [expected, actual])
		return 1
	var order_text: String = _board.get("order_label").get("text")
	if not order_text.contains("All requests complete") and not order_text.contains("Sprout x2, Bloom x1"):
		printerr("FAIL: the next request is not shown after reopening (%s)." % order_text)
		return 1
	if int(session.call("balance")) != 0 \
			or not (session.call("nursery_data")["installed_upgrade_ids"] as Array).has("clear_the_courtyard"):
		printerr("FAIL: the spent balance or installed upgrade is not restored (%s)." % order_text)
		return 1
	hub.board_icon.pressed.emit()
	if int(_shell.get("current_screen")) != GameShell.Screen.BOARD \
			or _board.call("activate_generator").get("status") != "generated":
		printerr("FAIL: the restored generator no longer works.")
		return 1
	if not await _wait_for_saves():
		printerr("FAIL: the restored generator action was not saved.")
		return 1
	print("VERIFY OK: restored hub, board, generator, order, balance, and progress.")
	return 0


func _state_text() -> String:
	var session: Variant = _board.get("session")
	return JSON.stringify({
		"board": session.call("board_data"),
		"progress": session.call("progress_data"),
		"generator": session.call("generator_data"),
		"orders": session.call("order_data"),
		"economy": session.call("economy_data"),
		"world": session.call("world_data"),
		"story": session.call("story_data"),
		"quests": session.call("quest_data"),
		"nursery": session.call("nursery_data"),
		"hubs": session.call("hubs_data"),
		"collections": session.call("collection_data")
	}, "", true)


# Cells holding a seed, in reading order; the generator and crate share the board, so cells are found rather than assumed.
func _seed_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for cell: Dictionary in _board.get("session").call("board_data")["cells"]:
		if str(cell["item_id"]) == "moonflower_seed":
			cells.append(Vector2i(int(cell["x"]), int(cell["y"])))
	return cells


func _drag(source: Vector2i, target: Vector2i) -> void:
	var input: Variant = _board.get("board_input")
	input.call("begin_drag", source)
	_board.call("_handle_action_result", input.call("release_drag", target))


# Lets the shell start any automatic scene, then advances every line until the overlay closes.
func _finish_dialogue() -> bool:
	var dialogue: Variant = _shell.get("dialogue_view")
	var session: Variant = _board.get("session")
	for _attempt: int in range(1200):
		_board.call("_process", 0.0)
		_shell.call("_process", 0.0)
		if not bool(dialogue.call("is_open")):
			return str(session.call("story_data")["active_scene_id"]).is_empty()
		if not bool(session.get("save_pending")):
			dialogue.call("advance")
		await process_frame
	return false


func _wait_for_state(expected: String) -> bool:
	for _attempt: int in range(1200):
		_board.call("_process", 0.0)
		if _board.get("session").get("state") == expected:
			return true
		await process_frame
	return false


func _wait_for_saves() -> bool:
	for _attempt: int in range(1200):
		_board.call("_process", 0.0)
		if not bool(_board.get("session").get("save_pending")):
			return true
		await process_frame
	return false
