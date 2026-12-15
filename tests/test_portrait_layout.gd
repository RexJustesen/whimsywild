extends RefCounted

const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")
const SHELL_FX: Script = preload("res://tests/support/shell_fixtures.gd")
const AUDIT: Script = preload("res://tests/support/ui_audit.gd")
const MAIN_SCENE: PackedScene = preload("res://scenes/board.tscn")


func run() -> Dictionary:
	var failures: Array[String] = []
	for width: int in range(3, 7):
		for height: int in range(3, 8):
			var board: Control = MAIN_SCENE.instantiate()
			board.set("save_storage", FIXTURES.create_isolated_storage("layout_%d_%d" % [width, height]))
			board.set("initial_board_width", width)
			board.set("initial_board_height", height)
			(Engine.get_main_loop() as SceneTree).root.add_child(board)
			for _attempt: int in range(500):
				board.call("_process", 0.0)
				if board.get("session").get("state") == "ready":
					break
				OS.delay_msec(1)
			board.set_anchors_preset(Control.PRESET_TOP_LEFT)
			board.size = Vector2(720, 1280)
			board.call("_layout_controls")
			var grid: Rect2 = board.get("_grid_rect")
			var bounds: Rect2 = Rect2(0, 0, 720, 1280)
			if (
				board.get("session").get("state") != "ready"
				or not bounds.encloses(grid)
				or float(board.get("_tile_size")) < 96.0
			):
				failures.append("portrait %dx%d: grid or 48-pixel targets are invalid." % [width, height])
			for control_name: String in ["fulfill_button", "discard_button"]:
				var button: Button = board.get(control_name)
				if not bounds.encloses(button.get_rect()) or button.size.x < 96 or button.size.y < 96:
					failures.append("portrait %dx%d: %s is clipped or too small." % [width, height, control_name])
			var order_panel: Control = board.get("order_label").get_parent()
			var goal_rect: Rect2 = board.get("goal_label").get_rect()
			var marks_panel: Control = board.get("marks_panel")
			var marks_rect: Rect2 = marks_panel.get_rect()
			var status_rect: Rect2 = board.get("not_saved_label").get_parent().get_rect()
			var order_text_height: float = board.get("order_label").get_combined_minimum_size().y
			for worst_case: Label in board.get("mark_labels").values():
				worst_case.text = "9999"
			var marks_text_size: Vector2 = marks_panel.get_child(0).get_combined_minimum_size()
			if (
				not bounds.encloses(order_panel.get_rect())
				or not bounds.encloses(marks_rect)
				or goal_rect.intersects(order_panel.get_rect())
				or grid.intersects(order_panel.get_rect())
				or marks_rect.intersects(status_rect)
				or status_rect.intersects(goal_rect)
				or order_text_height > order_panel.size.y
				or marks_text_size.x > marks_panel.size.x
				or marks_text_size.y > marks_panel.size.y
			):
				failures.append("portrait %dx%d: the marks bar, order panel, or header is clipped, overlaps, or its text does not fit." % [width, height])
			var fulfill_rect: Rect2 = board.get("fulfill_button").get_rect()
			var discard_rect: Rect2 = board.get("discard_button").get_rect()
			if fulfill_rect.intersects(discard_rect) or grid.intersects(fulfill_rect):
				failures.append("portrait %dx%d: fulfill overlaps discard or the board." % [width, height])
			var feedback_panel: Control = board.get("feedback_label").get_parent()
			if not bounds.encloses(feedback_panel.get_rect()) or grid.intersects(board.get("discard_button").get_rect()):
				failures.append("portrait %dx%d: feedback or discard overlaps the board or viewport." % [width, height])
			board.free()
	var sample: Control = MAIN_SCENE.instantiate()
	sample.set("save_storage", FIXTURES.create_isolated_storage("layout_text"))
	(Engine.get_main_loop() as SceneTree).root.add_child(sample)
	var cell: Button = sample.get("_cell_buttons")[0]
	var font: Font = cell.get_theme_font("font")
	var font_size: int = cell.get_theme_font_size("font_size")
	var horizontal_scale: float = 1.0
	if font is FontVariation:
		horizontal_scale = (font as FontVariation).variation_transform.x.x
	var style: StyleBox = cell.get_theme_stylebox("normal")
	var available: float = 96.0 - style.get_content_margin(SIDE_LEFT) - style.get_content_margin(SIDE_RIGHT)
	for label: String in ["Seed", "Sprout", "Bloom", "Gen"]:
		var rendered_width: float = font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x * horizontal_scale
		if font_size < 42 or rendered_width > available:
			failures.append("portrait text: %s does not fit at the measured reference font size." % label)
		cell.text = label
		var minimum: Vector2 = cell.get_combined_minimum_size()
		if minimum.x > 96.0 or minimum.y > 96.0:
			failures.append("portrait text: %s expands the cell beyond its input target." % label)
	_check_text_legibility(sample, failures)
	sample.free()
	_check_world_screens(failures)
	FIXTURES.cleanup_created_storages()
	return {"tests_run": 69, "failures": failures}


# The world screens at the 720 x 1280 design size and at the 360 x 640 reference view: 48 logical px
# targets, text of at least 32 design px that fits, 4.5:1 contrast, nothing outside the view.
func _check_world_screens(failures: Array[String]) -> void:
	for view_size: Vector2 in [Vector2(720, 1280), Vector2(360, 640)]:
		var tag: String = "%dx%d" % [int(view_size.x), int(view_size.y)]
		var shell: GameShell = SHELL_FX.ready_shell("layout_world_%d" % int(view_size.x), failures, view_size)
		if view_size.x >= 720:
			AUDIT.audit(shell.board_view, "world board " + tag, view_size, failures, ["MoonflowerBoard", "WorldBackdrop"])
		shell.show_screen(GameShell.Screen.NURSERY)
		AUDIT.audit(shell.nursery_view, "nursery " + tag, view_size, failures)
		shell.nursery_view.set_upgrades_open(true)
		AUDIT.audit(shell.nursery_view, "nursery upgrades " + tag, view_size, failures)
		shell.nursery_view.show_story_offer("nursery_upgrade_01", "Clear the Courtyard is done. A new scene is ready to watch.")
		AUDIT.audit(shell.nursery_view.offer_panel, "nursery story offer " + tag, view_size, failures)
		shell.show_screen(GameShell.Screen.DIMENSIONS)
		AUDIT.audit(shell.dimension_view, "gateway " + tag, view_size, failures)
		shell.show_screen(GameShell.Screen.BOARD)
		shell._process(0.0)
		AUDIT.audit(shell.dialogue_view, "dialogue " + tag, view_size, failures)
		shell.free()


# Contrast is computed from the colors the controls actually use: 4.5:1 for normal text,
# 3:1 for large text (at least 24 reference pixels, i.e. 48 design pixels at the 360 px view).
func _check_text_legibility(board: Control, failures: Array[String]) -> void:
	var cell: Button = board.get("_cell_buttons")[0]
	var checks: Array[Dictionary] = [
		{"name": "order text", "control": board.get("order_label"), "fill": _panel_fill(board.get("order_label").get_parent())},
		{"name": "marks bar text", "control": board.get("mark_labels")["bronze_marks"], "fill": _panel_fill(board.get("marks_panel"))},
		{"name": "goal text", "control": board.get("goal_label"), "fill": Color("#dff0e8")},
		{"name": "feedback text", "control": board.get("feedback_label"), "fill": _panel_fill(board.get("feedback_label").get_parent())},
		{"name": "save status text", "control": board.get("not_saved_label"), "fill": _panel_fill(board.get("not_saved_label").get_parent())},
		{"name": "fulfill button", "control": board.get("fulfill_button"), "fill": _button_fill(board.get("fulfill_button"), "normal")},
		{"name": "fulfill button disabled", "control": board.get("fulfill_button"), "fill": _button_fill(board.get("fulfill_button"), "disabled"), "color_name": "font_disabled_color"},
		{"name": "discard button", "control": board.get("discard_button"), "fill": _button_fill(board.get("discard_button"), "normal")},
		{"name": "cell text", "control": cell, "fill": Color("#a8dce6")}
	]
	for check: Dictionary in checks:
		var control: Control = check["control"]
		var color_name: String = str(check.get("color_name", "font_color"))
		var text_color: Color = control.get_theme_color(color_name)
		var font_size: int = control.get_theme_font_size("font_size")
		var ratio: float = _contrast(text_color, check["fill"])
		var required: float = 3.0 if font_size >= 48 else 4.5
		if ratio < required:
			failures.append("legibility: %s contrast %.2f:1 is below %.1f:1." % [check["name"], ratio, required])
		if font_size < 40:
			failures.append("legibility: %s uses a %d px design font; at least 40 is required for the 360 px reference view." % [check["name"], font_size])
	for feedback_color: String in ["#4b235d", "#71302f", "#183c42"]:
		if _contrast(Color(feedback_color), _panel_fill(board.get("feedback_label").get_parent())) < 4.5:
			failures.append("legibility: feedback color %s is below 4.5:1." % feedback_color)


func _panel_fill(panel: Control) -> Color:
	var style: StyleBox = panel.get_theme_stylebox("panel")
	return (style as StyleBoxFlat).bg_color


func _button_fill(button: Button, style_name: String) -> Color:
	return (button.get_theme_stylebox(style_name) as StyleBoxFlat).bg_color


func _contrast(foreground: Color, background: Color) -> float:
	var lighter: float = maxf(_luminance(foreground), _luminance(background))
	var darker: float = minf(_luminance(foreground), _luminance(background))
	return (lighter + 0.05) / (darker + 0.05)


func _luminance(color: Color) -> float:
	var channels: Array[float] = []
	for value: float in [color.r, color.g, color.b]:
		channels.append(value / 12.92 if value <= 0.03928 else pow((value + 0.055) / 1.055, 2.4))
	return 0.2126 * channels[0] + 0.7152 * channels[1] + 0.0722 * channels[2]
