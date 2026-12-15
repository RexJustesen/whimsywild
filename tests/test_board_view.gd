extends RefCounted

const MAIN_SCENE_PATH: String = "res://scenes/board.tscn"
const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_scene_opens_with_default_board_and_save_notice(failures)
	tests_run += 1
	_test_successful_merge_updates_visible_and_audio_feedback(failures)
	tests_run += 1
	_test_full_board_and_confirmed_discard_are_connected(failures)
	tests_run += 1
	_test_discard_dialog_blocks_board_input(failures)
	tests_run += 1
	_test_invalid_catalog_is_reported(failures)
	tests_run += 1
	_test_tapping_generator_cell_activates_it(failures)
	tests_run += 1
	_test_order_panel_shows_request_and_fulfills_once(failures)
	tests_run += 1
	_test_status_labels_distinguish_saved_pending_and_failed(failures)
	tests_run += 1
	_test_feedback_text_differs_by_outcome_not_only_color(failures)
	tests_run += 1
	_test_sprites_are_valid_and_shown_in_cells_and_marks_bar(failures)
	FIXTURES.cleanup_created_storages()
	return {
		"tests_run": tests_run,
		"failures": failures
	}


func _test_sprites_are_valid_and_shown_in_cells_and_marks_bar(failures: Array[String]) -> void:
	var art: Script = load("res://scripts/ui/item_art.gd")
	for item_id: String in ["moonflower_generator", "moonflower_seed", "moonflower_sprout", "moonflower_bloom"]:
		var texture: Texture2D = art.call("item_texture", item_id)
		if texture == null or texture.get_size() != Vector2(192, 192):
			failures.append("sprites: %s needs a 192x192 sprite." % item_id)
		elif texture.get_image().get_pixel(0, 0).a > 0.0:
			failures.append("sprites: %s must have a transparent background." % item_id)
	for currency_id: String in ["bronze_marks", "silver_marks", "gold_marks"]:
		for kind: String in ["mark_icon", "mark_large"]:
			var mark: Texture2D = art.call(kind, currency_id)
			if mark == null or mark.get_image().get_pixel(0, 0).a > 0.0:
				failures.append("sprites: %s %s is missing or has an opaque background." % [currency_id, kind])
	if art.call("item_texture", "no_such_item") != null:
		failures.append("sprites: an unknown item must return null so the text fallback is used.")
	var instance: Control = _instantiate_main_scene(failures, "sprites")
	if instance == null:
		return
	var cells: Array = instance.get("_cell_buttons")
	var generator_cell: Button = cells[0]
	if generator_cell.icon == null or not generator_cell.text.is_empty():
		failures.append("sprites: the generator cell must show its sprite instead of clipped text.")
	instance.call("activate_generator")
	var seed_cell: Button = cells[1]
	if seed_cell.icon == null or seed_cell.tooltip_text != "Seed" or seed_cell.icon == generator_cell.icon:
		failures.append("sprites: a seed cell must show the seed sprite and keep a text name for accessibility.")
	var empty_cell: Button = cells[cells.size() - 1]
	if empty_cell.icon != null:
		failures.append("sprites: an empty cell must show no sprite.")
	if instance.get("mark_labels").size() != 3 or instance.get("marks_panel").get_child(0).get_child_count() != 3:
		failures.append("sprites: the marks bar must hold one icon and count per tier.")
	instance.free()


func _test_status_labels_distinguish_saved_pending_and_failed(failures: Array[String]) -> void:
	var instance: Control = _instantiate_main_scene(failures, "status labels")
	if instance == null:
		return
	var status: Label = instance.find_child("NotSavedWarning", true, false).get_child(0) as Label
	var order_label: Label = instance.get("order_label")
	var session: Variant = instance.get("session")
	if status.text != "PROGRESS SAVED LOCALLY" or not order_label.text.contains("Marks saved"):
		failures.append("status labels: a confirmed save must read saved (%s | %s)." % [status.text, order_label.text])
	instance.call("activate_generator")
	if status.text != "SAVING - NOT CONFIRMED" or not order_label.text.contains("Marks pending"):
		failures.append("status labels: an unconfirmed save must read pending, not saved (%s | %s)." % [status.text, order_label.text])
	for _attempt: int in range(500):
		instance.call("_process", 0.0)
		if not bool(session.get("save_pending")):
			break
		OS.delay_msec(1)
	if status.text != "PROGRESS SAVED LOCALLY":
		failures.append("status labels: a finished save must read saved again (%s)." % status.text)
	instance.get("save_storage").call("fail_next", "write")
	instance.call("activate_generator")
	for _attempt: int in range(500):
		instance.call("_process", 0.0)
		if session.get("state") == "save_failed":
			break
		OS.delay_msec(1)
	if (
		status.text != "SAVE FAILED - RETRY OR QUIT"
		or not order_label.text.contains("Marks pending")
		or not instance.get("fulfill_button").disabled
		or instance.call("is_generator_enabled")
	):
		failures.append("status labels: a failed save must read failed, keep the balance pending, and pause play (%s | %s)." % [status.text, order_label.text])
	instance.get("recovery_dialogs").call("_on_action", "retry_save")
	for _attempt: int in range(500):
		instance.call("_process", 0.0)
		if session.get("state") == "ready" and not bool(session.get("save_pending")):
			break
		OS.delay_msec(1)
	if status.text != "PROGRESS SAVED LOCALLY":
		failures.append("status labels: a successful retry must read saved (%s)." % status.text)
	instance.free()


func _test_feedback_text_differs_by_outcome_not_only_color(failures: Array[String]) -> void:
	var instance: Control = _instantiate_main_scene(failures, "feedback text")
	if instance == null:
		return
	var feedback_label: Label = instance.get("feedback_label")
	var seen: Dictionary = {}
	instance.call("activate_generator")
	instance.call("activate_generator")
	seen["generated"] = feedback_label.text
	_drag(instance, Vector2i(1, 0), Vector2i(3, 0))
	seen["moved"] = feedback_label.text
	_drag(instance, Vector2i(2, 0), Vector2i(0, 0))
	seen["rejected"] = feedback_label.text
	_drag(instance, Vector2i(2, 0), Vector2i(3, 0))
	seen["merged"] = feedback_label.text
	instance.get("fulfill_button").emit_signal("pressed")
	seen["blocked request"] = feedback_label.text
	var input: Variant = instance.get("board_input")
	input.call("begin_drag", Vector2i(3, 0))
	instance.call("_handle_action_result", input.call("cancel_drag"))
	seen["cancelled"] = feedback_label.text
	var session: Variant = instance.get("session")
	for _attempt: int in range(500):
		instance.call("_process", 0.0)
		if not bool(session.get("save_pending")):
			break
		OS.delay_msec(1)
	for _index: int in range(30):
		instance.call("activate_generator")
	seen["board full"] = feedback_label.text
	var expected_fragments: Dictionary = {
		"generated": "generated",
		"moved": "moved",
		"rejected": "NOT MERGED",
		"merged": "MERGE!",
		"blocked request": "NOT YET",
		"cancelled": "cancelled",
		"board full": "BOARD FULL"
	}
	for outcome: String in expected_fragments:
		if not str(seen[outcome]).containsn(str(expected_fragments[outcome])):
			failures.append("feedback text: '%s' must announce itself in words, got '%s'." % [outcome, seen[outcome]])
	var unique: Dictionary = {}
	for outcome: String in seen:
		unique[str(seen[outcome])] = true
	if unique.size() != seen.size():
		failures.append("feedback text: every outcome must read differently.")
	instance.free()


func _test_tapping_generator_cell_activates_it(failures: Array[String]) -> void:
	var instance: Control = _instantiate_main_scene(failures, "generator tap")
	if instance == null:
		return
	var board: Variant = instance.get("board")
	if board.call("get_item_at", 0, 0) != "moonflower_generator":
		failures.append("generator tap: a new game must place the generator on the board.")
	var grid: Rect2 = instance.get("_grid_rect")
	var size: float = float(instance.get("_tile_size"))
	var press: InputEventMouseButton = InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = instance.get_global_transform_with_canvas() * (grid.position + Vector2(size / 2.0, size / 2.0))
	var release: InputEventMouseButton = InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.position = press.position
	instance.call("_input", press)
	instance.call("_input", release)
	if board.call("get_item_at", 1, 0) != "moonflower_seed" or board.call("get_item_at", 0, 0) != "moonflower_generator":
		failures.append("generator tap: tapping the generator must add one seed and keep the generator.")
	if instance.get("feedback").get("last_kind") != "message":
		failures.append("generator tap: activation must announce the new item.")
	instance.free()


func _test_order_panel_shows_request_and_fulfills_once(failures: Array[String]) -> void:
	var instance: Control = _instantiate_main_scene(failures, "order panel")
	if instance == null:
		return
	var order_label: Label = instance.get("order_label")
	for expected: String in ["Visitor", "Bloom x1", "Reward 4 Bronze", "Marks saved"]:
		if not order_label.text.contains(expected):
			failures.append("order panel: request text is missing '%s' (%s)." % [expected, order_label.text])
	if instance.call("marks_text") != "0 0 0":
		failures.append("order panel: the marks bar must show every tier (%s)." % instance.call("marks_text"))
	if instance.get("order_icon").texture == null or not instance.get("order_icon").visible:
		failures.append("order panel: the active request must show its reward mark icon.")
	var session: Variant = instance.get("session")
	var feedback_label: Label = instance.get("feedback_label")
	instance.get("fulfill_button").emit_signal("pressed")
	if session.call("balance") != 0 or not feedback_label.text.contains("1 more Bloom"):
		failures.append("order panel: fulfilling without a bloom must explain what is missing and change nothing.")
	for _index: int in range(4):
		instance.call("activate_generator")
	_drag(instance, Vector2i(1, 0), Vector2i(2, 0))
	_drag(instance, Vector2i(3, 0), Vector2i(4, 0))
	_drag(instance, Vector2i(2, 0), Vector2i(4, 0))
	var board: Variant = instance.get("board")
	if board.call("get_item_at", 4, 0) != "moonflower_bloom":
		failures.append("order panel: four seeds should have produced a bloom.")
		instance.free()
		return
	instance.get("fulfill_button").emit_signal("pressed")
	if (
		session.call("balance") != 4
		or board.call("get_item_at", 4, 0) != ""
		or board.call("get_item_at", 0, 0) != "moonflower_generator"
		or not feedback_label.text.contains("REQUEST COMPLETE")
		or not feedback_label.text.contains("4 Bronze Marks")
		or not order_label.text.contains("Sprout x2, Bloom x1")
		or not order_label.text.contains("Reward 3 Silver")
		or not order_label.text.contains("Marks pending")
		or instance.call("marks_text") != "4 0 0"
	):
		failures.append("order panel: fulfillment must remove the bloom, grant 4 bronze marks, show the next request, and report the pending save (%s | %s)." % [order_label.text, instance.call("marks_text")])
	instance.get("fulfill_button").emit_signal("pressed")
	if session.call("balance") != 4 or not feedback_label.text.contains("2 more Sprout"):
		failures.append("order panel: the next request must wait for its own items and grant nothing early (%s)." % feedback_label.text)
	for _attempt: int in range(500):
		instance.call("_process", 0.0)
		if not bool(session.get("save_pending")):
			break
		OS.delay_msec(1)
	if not order_label.text.contains("Marks saved"):
		failures.append("order panel: the balance must read saved only after the snapshot is confirmed (%s)." % order_label.text)
	instance.free()


func _drag(instance: Control, source: Vector2i, target: Vector2i) -> void:
	var input: Variant = instance.get("board_input")
	input.call("begin_drag", source)
	instance.call("_handle_action_result", input.call("release_drag", target))


func _test_scene_opens_with_default_board_and_save_notice(failures: Array[String]) -> void:
	var instance: Control = _instantiate_main_scene(failures, "default scene")
	if instance == null:
		return
	var board: Variant = instance.get("board")
	if board == null or board.get("width") != 5 or board.get("height") != 6:
		failures.append("default scene: expected a 5-by-6 board.")
	var warning: Panel = instance.find_child("NotSavedWarning", true, false) as Panel
	if warning == null or not str(warning.get_child(0).get("text")).contains("SAVED LOCALLY"):
		failures.append("default scene: confirmed initial save must be visible.")
	if instance.get("feedback") == null or instance.get("board_input") == null:
		failures.append("default scene: board feedback and shared input controls must be connected.")
	instance.free()


func _test_successful_merge_updates_visible_and_audio_feedback(failures: Array[String]) -> void:
	var instance: Control = _instantiate_main_scene(failures, "merge feedback")
	if instance == null:
		return
	var board: Variant = instance.get("board")
	var catalog: Variant = instance.get("catalog")
	var rules: Variant = instance.get("rules")
	board.call("set_item_at", 1, 0, "moonflower_seed", catalog)
	board.call("set_item_at", 2, 0, "moonflower_seed", catalog)
	var result: Dictionary = rules.call("drop", Vector2i(1, 0), Vector2i(2, 0))
	instance.call("_handle_action_result", result)
	var feedback: Variant = instance.get("feedback")
	var feedback_label: Label = instance.get("feedback_label")
	if feedback.get("last_kind") != "merge" or not feedback_label.text.contains("MERGE"):
		failures.append("merge feedback: successful merge must update an explicit visible announcement.")
	var audio_player: Variant = feedback.get("audio_player")
	if audio_player == null or not bool(audio_player.get("playing")):
		failures.append("merge feedback: successful merge must start the generated placeholder sound.")
	if audio_player != null:
		audio_player.stop()
	instance.free()


func _test_full_board_and_confirmed_discard_are_connected(failures: Array[String]) -> void:
	var instance: Control = _instantiate_main_scene(failures, "board controls")
	if instance == null:
		return
	var board: Variant = instance.get("board")
	for _index: int in range(30):
		instance.call("activate_generator")
	instance.call("activate_generator")
	var feedback: Variant = instance.get("feedback")
	var feedback_label: Label = instance.get("feedback_label")
	if feedback.get("last_kind") != "board_full" or not feedback_label.text.contains("BOARD FULL"):
		failures.append("board controls: generator must show visible full-board feedback.")

	var board_input: Variant = instance.get("board_input")
	board_input.call("select_cell", Vector2i(1, 1))
	instance.call("_refresh_grid")
	instance.get("discard_button").emit_signal("pressed")
	var confirmation: ConfirmationDialog = instance.get("confirmation_dialog")
	confirmation.emit_signal("confirmed")
	if board.call("get_item_at", 1, 1) != "" or feedback.get("last_kind") != "message":
		failures.append("board controls: confirmed discard must remove the selected item.")
	instance.free()


func _test_discard_dialog_blocks_board_input(failures: Array[String]) -> void:
	var instance: Control = _instantiate_main_scene(failures, "discard dialog input")
	if instance == null:
		return
	instance.call("activate_generator")
	instance.call("activate_generator")
	var board: Variant = instance.get("board")
	var board_input: Variant = instance.get("board_input")
	board_input.call("select_cell", Vector2i(1, 0))
	instance.call("_on_discard_pressed")
	var before: Dictionary = board.call("to_data")
	var grid: Rect2 = instance.get("_grid_rect")
	var size: float = float(instance.get("_tile_size"))
	var down: InputEventMouseButton = InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.position = instance.get_global_transform_with_canvas() * (grid.position + Vector2(size / 2.0, size / 2.0))
	var up: InputEventMouseButton = InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = instance.get_global_transform_with_canvas() * (grid.position + Vector2(size * 1.5 + 8.0, size / 2.0))
	instance.call("_input", down)
	instance.call("_input", up)
	if board.call("to_data") != before:
		failures.append("discard dialog input: board must not change while confirmation is open.")
	instance.free()


func _test_invalid_catalog_is_reported(failures: Array[String]) -> void:
	var packed_scene: PackedScene = load(MAIN_SCENE_PATH) as PackedScene
	var instance: Control = packed_scene.instantiate() as Control
	if not ("catalog_path" in instance):
		failures.append("invalid catalog: scene must allow an isolated invalid catalog fixture.")
		instance.free()
		return
	instance.set("catalog_path", "res://tests/missing_moonflower_catalog.json")
	instance.set("save_storage", FIXTURES.create_isolated_storage("board_invalid_catalog"))
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	tree.root.add_child(instance)
	var button: Button = instance.get("fulfill_button")
	var label: Label = instance.get("feedback_label")
	if not button.disabled or not label.text.contains("catalog could not be loaded"):
		failures.append("invalid catalog: show the load error and disable play controls.")
	instance.free()


func _instantiate_main_scene(failures: Array[String], test_name: String) -> Control:
	if not ResourceLoader.exists(MAIN_SCENE_PATH):
		failures.append("%s: main scene is missing." % test_name)
		return null
	var packed_scene: PackedScene = load(MAIN_SCENE_PATH) as PackedScene
	if packed_scene == null:
		failures.append("%s: main scene could not be loaded." % test_name)
		return null
	var instance: Control = packed_scene.instantiate() as Control
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if instance == null or tree == null:
		failures.append("%s: could not instantiate the scene in the SceneTree." % test_name)
		return null
	instance.set("save_storage", FIXTURES.create_isolated_storage(test_name))
	tree.root.add_child(instance)
	for _attempt: int in range(500):
		instance.call("_process", 0.0)
		if instance.get("session").get("state") == "ready":
			return instance
		OS.delay_msec(1)
	failures.append("%s: initial save did not complete." % test_name)
	instance.free()
	return null
