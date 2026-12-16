extends RefCounted

const WORLD_FX: Script = preload("res://tests/support/world_fixtures.gd")
const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")
const OPENING_SCENE_ID: String = "nursery_opening_01"


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_scene_advances_line_by_line_and_closes(failures)
	tests_run += 1
	_test_every_authored_line_is_shown_from_data_and_fits(failures)
	tests_run += 1
	_test_unapproved_portraits_fall_back_to_a_name_chip(failures)
	tests_run += 1
	_test_taps_buttons_and_closed_overlay(failures)
	tests_run += 1
	_test_begin_scene_refusals_are_reported(failures)
	FIXTURES.cleanup_created_storages()
	return {"tests_run": tests_run, "failures": failures}


func _open_view(label: String, failures: Array[String]) -> Dictionary:
	var context: Dictionary = WORLD_FX.ready_context(label, failures)
	if context.is_empty():
		return {}
	var story: StoryState = context["session"].get("_story") as StoryState
	story.load_data({
		"active_scene_id": "", "active_line_index": 0,
		"completed_scene_ids": [], "completed_chapter_ids": [],
		"seen_character_ids": [], "pending_trigger_ids": ["verdant_ch1_last_open_door"]
	})
	var view: DialogueView = DialogueView.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(view)
	view.set_anchors_preset(Control.PRESET_TOP_LEFT)
	view.size = Vector2(720, 1280)
	view.setup(context["session"], context["content"])
	context["view"] = view
	return context


# The (speaker name, text) of every line from a scene, following next_scene_id links.
func _expected_chain(content: ContentRegistry, first_scene_id: String) -> Array[Dictionary]:
	var lines: Array[Dictionary] = []
	var scene_id: String = first_scene_id
	while not scene_id.is_empty():
		var scene: Dictionary = content.dialogue.get_scene(scene_id)
		for line: Dictionary in scene["dialogue_lines"]:
			lines.append({
				"scene_id": scene_id, "text": str(line["text"]),
				"speaker": str(content.characters.get_definition(str(line["speaker_id"]))["full_name"])
			})
		var next_value: Variant = scene.get("next_scene_id")
		scene_id = "" if next_value == null else str(next_value)
	return lines


func _test_scene_advances_line_by_line_and_closes(failures: Array[String]) -> void:
	var context: Dictionary = _open_view("dialogue_advance", failures)
	if context.is_empty():
		return
	var view: DialogueView = context["view"]
	var session: GameSession = context["session"]
	var content: ContentRegistry = context["content"]
	var closed: Array[int] = [0]
	var completed: Array[String] = []
	view.closed.connect(func() -> void: closed[0] += 1)
	view.scene_completed.connect(func(scene_id: String) -> void: completed.append(scene_id))
	if view.is_open() or view.visible:
		failures.append("dialogue: the overlay must be hidden until a scene starts.")
	var started: Dictionary = view.begin_scene(OPENING_SCENE_ID)
	if started.get("status") != "saving" or not view.is_open() or not view.visible:
		failures.append("dialogue: begin_scene must start the scene and show the overlay (%s)." % str(started))
	var expected: Array[Dictionary] = _expected_chain(content, OPENING_SCENE_ID)
	for index: int in range(expected.size()):
		if not view.is_open():
			failures.append("dialogue: the overlay closed early at line %d." % index)
			break
		if view.speaker_label.text != expected[index]["speaker"] or view.line_label.text != expected[index]["text"]:
			failures.append("dialogue: line %d shows '%s: %s' instead of the authored line." % [index, view.speaker_label.text, view.line_label.text])
		var last: bool = index == expected.size() - 1 or expected[index + 1]["scene_id"] != expected[index]["scene_id"]
		if view.next_button.text != ("Done" if last else "Next"):
			failures.append("dialogue: the button must read Done only on a scene's last line (line %d)." % index)
		var advanced: Dictionary = view.advance()
		if advanced.get("status") != "saving":
			failures.append("dialogue: advancing line %d was refused: %s" % [index, str(advanced)])
			break
		WORLD_FX.drain(session)
	if view.is_open() or view.visible or closed[0] != 1:
		failures.append("dialogue: completing the chain must close the overlay once (closed %d)." % closed[0])
	if completed != ["nursery_opening_01", "nursery_arrival_02", "nursery_first_visitor_03", "nursery_first_journey_04"]:
		failures.append("dialogue: scene_completed must fire per scene in chain order (%s)." % str(completed))
	if not str(session.story_data()["active_scene_id"]).is_empty():
		failures.append("dialogue: no scene may stay active after the chain.")
	if view.advance().get("status") != "rejected":
		failures.append("dialogue: advancing a closed overlay must be refused.")
	view.free()


func _test_every_authored_line_is_shown_from_data_and_fits(failures: Array[String]) -> void:
	var context: Dictionary = _open_view("dialogue_all_lines", failures)
	if context.is_empty():
		return
	var view: DialogueView = context["view"]
	var session: GameSession = context["session"]
	var content: ContentRegistry = context["content"]
	var story: StoryState = session.get("_story") as StoryState
	var font: Font = view.line_label.get_theme_font("font")
	var font_size: int = view.line_label.get_theme_font_size("font_size")
	if font_size < 32 or view.speaker_label.get_theme_font_size("font_size") < 32 or view.hint_label.get_theme_font_size("font_size") < 32:
		failures.append("dialogue: dialogue text must be at least 32 design px (line %d)." % font_size)
	var shown: int = 0
	for scene: Dictionary in content.dialogue.get_all_scenes():
		var lines: Array = scene["dialogue_lines"]
		for index: int in range(lines.size()):
			var data: Dictionary = story.to_data()
			data["active_scene_id"] = str(scene["id"])
			data["active_line_index"] = index
			story.load_data(data)
			view.close()
			view.open_active_scene()
			var line: Dictionary = lines[index]
			var speaker: String = str(content.characters.get_definition(str(line["speaker_id"]))["full_name"])
			if view.line_label.text != str(line["text"]) or view.speaker_label.text != speaker:
				failures.append("dialogue: %s line %d does not show its authored text and speaker." % [scene["id"], index])
			var needed: float = font.get_multiline_string_size(view.line_label.text, HORIZONTAL_ALIGNMENT_LEFT, view.line_label.size.x, font_size).y
			if needed > view.line_label.size.y:
				failures.append("dialogue: %s line %d needs %.0f px but the text area is %.0f." % [scene["id"], index, needed, view.line_label.size.y])
			var chip_right: float = view.speaker_chip.position.x + view.speaker_chip.size.x
			if chip_right > 720.0 - 28.0:
				failures.append("dialogue: the %s speaker chip leaves the screen." % speaker)
			shown += 1
	if shown < 40:
		failures.append("dialogue: expected to check every authored line, only %d were checked." % shown)
	view.free()


func _test_unapproved_portraits_fall_back_to_a_name_chip(failures: Array[String]) -> void:
	var context: Dictionary = _open_view("dialogue_portraits", failures)
	if context.is_empty():
		return
	var view: DialogueView = context["view"]
	var session: GameSession = context["session"]
	var content: ContentRegistry = context["content"]
	var story: StoryState = session.get("_story") as StoryState
	var data: Dictionary = story.to_data()
	data["active_scene_id"] = OPENING_SCENE_ID
	story.load_data(data)
	view.open_active_scene()
	if view.portrait_rect.visible or view.portrait_rect.texture != null:
		failures.append("dialogue: a speaker without an approved portrait must not show one.")
	if not view.speaker_chip.visible or view.speaker_label.text.is_empty():
		failures.append("dialogue: the name chip must stand in for the portrait.")
	var wick_line: Dictionary = {}
	for scene: Dictionary in content.dialogue.get_all_scenes():
		for line: Dictionary in scene["dialogue_lines"]:
			if str(line["speaker_id"]) == "wick_candlewhisk" and wick_line.is_empty():
				wick_line = {"scene_id": str(scene["id"]), "index": (scene["dialogue_lines"] as Array).find(line)}
	data["active_scene_id"] = wick_line["scene_id"]
	data["active_line_index"] = wick_line["index"]
	story.load_data(data)
	view.close()
	view.open_active_scene()
	if not view.portrait_rect.visible or view.portrait_rect.texture == null:
		failures.append("dialogue: Wick's approved portrait must be shown on his lines.")
	view.free()


func _test_taps_buttons_and_closed_overlay(failures: Array[String]) -> void:
	var context: Dictionary = _open_view("dialogue_taps", failures)
	if context.is_empty():
		return
	var view: DialogueView = context["view"]
	var session: GameSession = context["session"]
	view.begin_scene(OPENING_SCENE_ID)
	var line_of: Callable = func() -> int: return int(session.story_data()["active_line_index"])
	var mouse_down: InputEventMouseButton = InputEventMouseButton.new()
	mouse_down.button_index = MOUSE_BUTTON_LEFT
	mouse_down.pressed = true
	var mouse_up: InputEventMouseButton = InputEventMouseButton.new()
	mouse_up.button_index = MOUSE_BUTTON_LEFT
	mouse_up.pressed = false
	var right_click: InputEventMouseButton = InputEventMouseButton.new()
	right_click.button_index = MOUSE_BUTTON_RIGHT
	right_click.pressed = true
	var emulated: InputEventMouseButton = InputEventMouseButton.new()
	emulated.device = InputEvent.DEVICE_ID_EMULATION
	emulated.button_index = MOUSE_BUTTON_LEFT
	emulated.pressed = true
	for ignored: InputEvent in [mouse_up, right_click, emulated]:
		if view.handle_pointer(ignored) or line_of.call() != 0:
			failures.append("dialogue taps: a release, right click, or emulated mouse event must not advance.")
	if not view.handle_pointer(mouse_down) or line_of.call() != 1:
		failures.append("dialogue taps: a left press must advance one line.")
	WORLD_FX.drain(session)
	var touch: InputEventScreenTouch = InputEventScreenTouch.new()
	touch.pressed = true
	if not view.handle_pointer(touch) or line_of.call() != 2:
		failures.append("dialogue taps: a touch press must advance one line.")
	WORLD_FX.drain(session)
	var touch_cancel: InputEventScreenTouch = InputEventScreenTouch.new()
	touch_cancel.pressed = true
	touch_cancel.canceled = true
	if view.handle_pointer(touch_cancel):
		failures.append("dialogue taps: a cancelled touch must not advance.")
	view.next_button.pressed.emit()
	if view.is_open() and line_of.call() == 2:
		failures.append("dialogue taps: the Next button must advance.")
	WORLD_FX.drain(session)
	view.close()
	if view.handle_pointer(mouse_down):
		failures.append("dialogue taps: a closed overlay must not react to taps.")
	view.free()


func _test_begin_scene_refusals_are_reported(failures: Array[String]) -> void:
	var context: Dictionary = _open_view("dialogue_refusals", failures)
	if context.is_empty():
		return
	var view: DialogueView = context["view"]
	var locked: Dictionary = view.begin_scene("verdant_junie_intro_08")
	if locked.get("status") != "locked" or view.is_open() or str(locked.get("message", "")).is_empty():
		failures.append("dialogue refusals: a scene behind unmet prerequisites must be refused with a reason (%s)." % str(locked))
	var unknown: Dictionary = view.begin_scene("no_such_scene")
	if unknown.get("status") != "rejected" or view.is_open():
		failures.append("dialogue refusals: an unknown scene must be rejected.")
	view.begin_scene(OPENING_SCENE_ID)
	var second: Dictionary = view.begin_scene("nursery_order_06")
	if second.get("status") != "rejected" or str(view.session.story_data()["active_scene_id"]) != OPENING_SCENE_ID:
		failures.append("dialogue refusals: a second scene must not start over an active one.")
	view.free()
