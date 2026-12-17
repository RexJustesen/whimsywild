extends RefCounted

const SHELL_FX: Script = preload("res://tests/support/shell_fixtures.gd")
const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")
const FIRST_SCENE_CHAIN: Array[String] = ["nursery_opening_01", "nursery_arrival_02", "nursery_first_visitor_03"]


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_shell_starts_on_the_hub_with_world_content(failures)
	tests_run += 1
	_test_screens_switch_through_the_buttons(failures)
	tests_run += 1
	_test_board_ignores_pointer_input_behind_other_screens(failures)
	tests_run += 1
	_test_locked_dimension_shows_its_reason_and_cannot_be_entered(failures)
	tests_run += 1
	_test_unlocked_dimension_switch_preserves_both_boards(failures)
	tests_run += 1
	_test_first_run_plays_the_opening_chain_from_data(failures)
	tests_run += 1
	_test_first_order_offers_its_scene_once(failures)
	tests_run += 1
	_test_active_scene_resumes_after_reopening(failures)
	tests_run += 1
	_test_reopening_shows_hub(failures)
	tests_run += 1
	_test_missing_content_leaves_a_working_board(failures)
	FIXTURES.cleanup_created_storages()
	return {"tests_run": tests_run, "failures": failures}


func _test_shell_starts_on_the_hub_with_world_content(failures: Array[String]) -> void:
	var shell: GameShell = SHELL_FX.ready_shell("shell_start", failures)
	if not shell.session.has_world_content() or shell.content == null:
		failures.append("shell: the session must have the world content.")
	shell._process(0.0)
	if shell.current_screen != GameShell.Screen.NURSERY or not shell.nursery_view.visible or shell.board_view.visible:
		failures.append("shell: it must start in the hub.")
	if shell.dimension_view.visible or not shell.dialogue_view.is_open():
		failures.append("shell: the opening dialogue must appear above the hub.")
	if shell.board_view.dimension_chip.text != "The Nursery" or shell.board_view.nursery_button == null or shell.board_view.gateway_button == null:
		failures.append("shell: the board header must show the Nursery name with Hub and Gateway buttons.")
	if shell.board_view.input_enabled:
		failures.append("shell: the hidden board must not accept input.")
	shell.free()


func _test_screens_switch_through_the_buttons(failures: Array[String]) -> void:
	var shell: GameShell = SHELL_FX.ready_shell("shell_switch", failures)
	shell.board_view.nursery_button.pressed.emit()
	if shell.current_screen != GameShell.Screen.NURSERY or not shell.nursery_view.visible or shell.board_view.visible:
		failures.append("shell: the board's Nursery button must show only the nursery.")
	shell.nursery_view.gateway_button.pressed.emit()
	if shell.current_screen != GameShell.Screen.DIMENSIONS or not shell.dimension_view.visible or shell.nursery_view.visible:
		failures.append("shell: the nursery's Gateway button must show only the gateway.")
	shell.dimension_view.nursery_button.pressed.emit()
	if shell.current_screen != GameShell.Screen.NURSERY:
		failures.append("shell: the gateway's Nursery button must return to the nursery.")
	shell.nursery_view.back_button.pressed.emit()
	if shell.current_screen != GameShell.Screen.BOARD or not shell.board_view.visible or shell.nursery_view.visible:
		failures.append("shell: Back to board must show only the board.")
	shell.board_view.gateway_button.pressed.emit()
	shell.dimension_view.back_button.pressed.emit()
	if shell.current_screen != GameShell.Screen.BOARD or shell.dimension_view.visible:
		failures.append("shell: the gateway's Back to board must show only the board.")
	shell.free()


func _test_board_ignores_pointer_input_behind_other_screens(failures: Array[String]) -> void:
	var shell: GameShell = SHELL_FX.ready_shell("shell_blocked", failures)
	var generator: Vector2i = SHELL_FX.cell_with(shell.session, "moonflower_generator")
	var before: Dictionary = shell.session.board_data()
	shell.show_screen(GameShell.Screen.NURSERY)
	SHELL_FX.drag(shell, "mouse", generator, generator)
	SHELL_FX.drag(shell, "touch", generator, generator)
	if shell.session.board_data() != before:
		failures.append("shell: a tap on the grid position must not reach the hidden board.")
	shell.show_screen(GameShell.Screen.BOARD)
	SHELL_FX.drag(shell, "mouse", generator, generator)
	if shell.session.board_data() == before:
		failures.append("shell: the board must take taps again once it is the current screen.")
	shell.free()


func _test_locked_dimension_shows_its_reason_and_cannot_be_entered(failures: Array[String]) -> void:
	var shell: GameShell = SHELL_FX.ready_shell("shell_locked", failures)
	shell.show_screen(GameShell.Screen.DIMENSIONS)
	var button: Button = shell.dimension_view.travel_buttons["cloudmere_isles"]
	var detail: Label = shell.dimension_view.cards["cloudmere_isles"].get_node("Detail")
	if not button.disabled or button.text != "Locked":
		failures.append("gateway: a locked dimension must offer a disabled Locked button.")
	if not detail.text.contains("Needs upgrade: Wake the Wayroot Heart"):
		failures.append("gateway: the locked reason must name the upgrade (%s)." % detail.text)
	var needed: Node = shell.dimension_view.cards["cloudmere_isles"].get_node_or_null("MarksNeeded")
	if needed == null:
		failures.append("gateway: a locked dimension must show the Marks it needs.")
	var refused: Dictionary = shell.dimension_view.travel_to("cloudmere_isles")
	if refused.get("status") != "locked" or shell.session.active_dimension_id() != "nursery":
		failures.append("gateway: travelling to a locked dimension must be refused (%s)." % str(refused.get("status")))
	if shell.dimension_view.message_label.text.is_empty() or shell.current_screen != GameShell.Screen.DIMENSIONS:
		failures.append("gateway: a refused trip must explain itself and stay on the gateway.")
	var current: Button = shell.dimension_view.travel_buttons["nursery"]
	if not current.disabled or current.text != "Here":
		failures.append("gateway: the current dimension must read Here and be disabled.")
	shell.free()


func _test_unlocked_dimension_switch_preserves_both_boards(failures: Array[String]) -> void:
	var shell: GameShell = SHELL_FX.ready_shell("shell_switch_boards", failures)
	(shell.session.get("_world") as WorldState).unlock_dimension("cloudmere_isles")
	shell.board_view.activate_generator()
	SHELL_FX.settle(shell)
	var nursery: Dictionary = shell.session.board_data()
	shell.show_screen(GameShell.Screen.DIMENSIONS)
	var button: Button = shell.dimension_view.travel_buttons["cloudmere_isles"]
	if button.disabled or button.text != "Travel":
		failures.append("gateway: an unlocked dimension must offer an enabled Travel button.")
	button.pressed.emit()
	SHELL_FX.settle(shell)
	if shell.session.active_dimension_id() != "cloudmere_isles" \
			or shell.current_screen != GameShell.Screen.NURSERY \
			or shell.nursery_view.hub_id != "cloudmere_isles":
		failures.append("gateway: Travel must open the selected dimension's hub.")
	if not shell.nursery_view.placeholder_label.visible \
			or shell.nursery_view.placeholder_label.text != "This dimension's hub is still in progress." \
			or not shell.nursery_view.gateway_button.visible:
		failures.append("gateway: a placeholder hub must explain its status and offer travel.")
	if shell.board_view.dimension_chip.text != "Cloudmere Isles":
		failures.append("shell: the board header must show the new dimension (%s)." % shell.board_view.dimension_chip.text)
	if shell.board_view.board.to_data() != shell.session.board_data():
		failures.append("shell: the board view must show the new dimension's board.")
	if shell.session.board_data() == nursery:
		failures.append("shell: the new dimension must have its own board.")
	var cloudmere: Dictionary = shell.session.board_data()
	shell.nursery_view.board_icon.pressed.emit()
	if shell.current_screen != GameShell.Screen.BOARD:
		failures.append("gateway: the placeholder's board icon must open its board.")
	shell.board_view.nursery_button.pressed.emit()
	shell.nursery_view.gateway_button.pressed.emit()
	if shell.current_screen != GameShell.Screen.DIMENSIONS:
		failures.append("gateway: the placeholder's travel control must open the gateway.")
	shell.dimension_view.travel_buttons["nursery"].pressed.emit()
	SHELL_FX.settle(shell)
	if shell.current_screen != GameShell.Screen.NURSERY or shell.nursery_view.hub_id != "nursery" \
			or shell.nursery_view.placeholder_label.visible or shell.nursery_view.gateway_button.visible:
		failures.append("gateway: returning must show the Nursery without placeholder controls.")
	if shell.session.board_data() != nursery or shell.board_view.board.to_data() != nursery:
		failures.append("shell: coming back must show the board exactly as it was left.")
	var slices: Dictionary = shell.session.world_data()["dimensions"]
	if slices["cloudmere_isles"]["board"] != cloudmere:
		failures.append("shell: the other dimension's board must be unchanged by the round trip.")
	shell.free()


func _test_reopening_shows_hub(failures: Array[String]) -> void:
	var shell: GameShell = SHELL_FX.ready_shell("shell_reopen_hub", failures)
	shell._process(0.0)
	SHELL_FX.play_dialogue(shell)
	var storage: Object = shell.save_storage
	shell.free()
	var reopened: GameShell = SHELL_FX.SHELL_SCENE.instantiate() as GameShell
	reopened.save_storage = storage
	(Engine.get_main_loop() as SceneTree).root.add_child(reopened)
	if reopened.session.state == "recovery_choice":
		reopened._process(0.0)
		if not reopened.board_view.visible or reopened.nursery_view.visible \
				or reopened.board_view.recovery_dialogs.current_dialog == null \
				or not reopened.board_view.recovery_dialogs.current_dialog.visible:
			failures.append("reopen hub: the recovery choice must remain visible before selecting a save.")
		var best_id: String = ""
		var best_generation: int = -1
		for candidate: Dictionary in reopened.session.candidates:
			if int(candidate["snapshot"]["generation"]) > best_generation:
				best_generation = int(candidate["snapshot"]["generation"])
				best_id = str(candidate["id"])
		reopened.board_view.call("_on_recovery_action", "candidate", best_id)
	if not SHELL_FX.settle(reopened):
		failures.append("reopen hub: the saved game did not become ready.")
	else:
		reopened._process(0.0)
		if reopened.current_screen != GameShell.Screen.NURSERY or not reopened.nursery_view.visible \
				or reopened.board_view.visible or reopened.nursery_view.hub_id != "nursery":
			failures.append("reopen hub: the saved Nursery must open on its hub.")
	reopened.free()


func _test_first_run_plays_the_opening_chain_from_data(failures: Array[String]) -> void:
	var shell: GameShell = SHELL_FX.ready_shell("shell_first_run", failures)
	shell._process(0.0)
	if not shell.dialogue_view.is_open() or shell.session.story_data()["active_scene_id"] != FIRST_SCENE_CHAIN[0]:
		failures.append("first run: a brand-new game must open the first scene of the pending chapter.")
	if shell.current_screen != GameShell.Screen.NURSERY or shell.board_view.input_enabled:
		failures.append("first run: the opening plays in the nursery with the board blocked.")
	var shown: Array[String] = SHELL_FX.play_dialogue(shell)
	if shown.size() < FIRST_SCENE_CHAIN.size() or shown.slice(0, FIRST_SCENE_CHAIN.size()) != FIRST_SCENE_CHAIN:
		failures.append("first run: the scene chain must follow next_scene_id (%s)." % str(shown))
	var story: Dictionary = shell.session.story_data()
	for scene_id: String in FIRST_SCENE_CHAIN:
		if not (story["completed_scene_ids"] as Array).has(scene_id):
			failures.append("first run: %s must be completed." % scene_id)
	if shell.dialogue_view.is_open() or not str(story["active_scene_id"]).is_empty():
		failures.append("first run: the overlay must close when the chain ends.")
	shell._process(0.0)
	if shell.dialogue_view.is_open():
		failures.append("first run: the opening must not start a second time.")
	shell.free()


func _test_first_order_offers_its_scene_once(failures: Array[String]) -> void:
	var shell: GameShell = SHELL_FX.ready_shell("shell_order_scene", failures)
	shell._process(0.0)
	SHELL_FX.play_dialogue(shell)
	shell.show_screen(GameShell.Screen.BOARD)
	var cell: Vector2i = SHELL_FX.empty_cell(shell)
	SHELL_FX.put_item(shell, "moonflower_bloom", cell)
	shell.board_view.call("_on_fulfill_pressed")
	SHELL_FX.settle(shell)
	if shell.session.balance("bronze_marks") < 4:
		failures.append("order scene: the first order must have paid its Marks.")
	shell._process(0.0)
	if not shell.dialogue_view.is_open() or shell.session.story_data()["active_scene_id"] != "nursery_order_06":
		failures.append("order scene: fulfilling the first order must open nursery_order_06.")
	if shell.board_view.input_enabled:
		failures.append("order scene: the board must not take input while the dialogue is open.")
	SHELL_FX.play_dialogue(shell)
	if not (shell.session.story_data()["completed_scene_ids"] as Array).has("nursery_order_06") or shell.dialogue_view.is_open():
		failures.append("order scene: the scene must complete and close.")
	shell._process(0.0)
	if shell.dialogue_view.is_open():
		failures.append("order scene: it must be offered only once.")
	shell.free()


func _test_active_scene_resumes_after_reopening(failures: Array[String]) -> void:
	var shell: GameShell = SHELL_FX.ready_shell("shell_resume", failures)
	shell._process(0.0)
	shell.dialogue_view.advance()
	SHELL_FX.settle(shell)
	var storage: Object = shell.save_storage
	var line_index: int = int(shell.session.story_data()["active_line_index"])
	shell.free()
	var reopened: GameShell = (SHELL_FX.SHELL_SCENE.instantiate() as GameShell)
	reopened.save_storage = storage
	(Engine.get_main_loop() as SceneTree).root.add_child(reopened)
	if reopened.session.state == "recovery_choice":
		var best_id: String = ""
		var best_generation: int = -1
		for candidate: Dictionary in reopened.session.candidates:
			if int(candidate["snapshot"]["generation"]) > best_generation:
				best_generation = int(candidate["snapshot"]["generation"])
				best_id = str(candidate["id"])
		reopened.board_view.call("_on_recovery_action", "candidate", best_id)
	SHELL_FX.settle(reopened)
	reopened._process(0.0)
	if not reopened.dialogue_view.is_open() or int(reopened.session.story_data()["active_line_index"]) != line_index:
		failures.append("resume: a saved game in the middle of a scene must reopen on the same line (state %s, open %s, line %s vs %d, active %s)." % [reopened.session.state, str(reopened.dialogue_view.is_open()), str(reopened.session.story_data()["active_line_index"]), line_index, str(reopened.session.story_data()["active_scene_id"])])
	var line: Dictionary = reopened.dialogue_view.current_line()
	if line.is_empty() or int(line["line_index"]) != line_index:
		failures.append("resume: the overlay must show the saved line.")
	reopened.free()


func _test_missing_content_leaves_a_working_board(failures: Array[String]) -> void:
	var shell: GameShell = (SHELL_FX.SHELL_SCENE.instantiate() as GameShell)
	shell.save_storage = FIXTURES.create_isolated_storage("shell_no_content")
	shell.content_path = "res://tests/missing_content_manifest.json"
	(Engine.get_main_loop() as SceneTree).root.add_child(shell)
	for _attempt: int in range(500):
		shell.board_view.call("_process", 0.0)
		if shell.session.state == "ready":
			break
		OS.delay_msec(1)
	if shell.content != null or shell.content_error.is_empty() or shell.nursery_view != null:
		failures.append("missing content: the shell must record the error and build no world screens.")
	if shell.session.state != "ready" or shell.session.has_world_content() or shell.board_view.nav_row != null:
		failures.append("missing content: the board must still start as the plain Moonflower board.")
	if not shell.board_view.feedback_label.text.contains("World content could not be loaded"):
		failures.append("missing content: the player must be told why (%s)." % shell.board_view.feedback_label.text)
	shell.show_screen(GameShell.Screen.NURSERY)
	shell._process(0.0)
	if shell.current_screen != GameShell.Screen.BOARD or not shell.board_view.visible:
		failures.append("missing content: switching screens must be ignored without world content.")
	shell.free()
