extends RefCounted

const MAIN_SCENE_PATH: String = "res://scenes/main.tscn"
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
	FIXTURES.cleanup_created_storages()
	return {
		"tests_run": tests_run,
		"failures": failures
	}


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
	board.call("set_item_at", 0, 0, "moonflower_seed", catalog)
	board.call("set_item_at", 1, 0, "moonflower_seed", catalog)
	var result: Dictionary = rules.call("drop", Vector2i(0, 0), Vector2i(1, 0))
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
		instance.get("generator_button").emit_signal("pressed")
	instance.get("generator_button").emit_signal("pressed")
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
	instance.get("generator_button").emit_signal("pressed")
	instance.get("generator_button").emit_signal("pressed")
	var board: Variant = instance.get("board")
	var board_input: Variant = instance.get("board_input")
	board_input.call("select_cell", Vector2i(0, 0))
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
	var button: Button = instance.get("generator_button")
	var label: Label = instance.get("feedback_label")
	if not button.disabled or not label.text.contains("catalog could not be loaded"):
		failures.append("invalid catalog: show the load error and disable generation.")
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
