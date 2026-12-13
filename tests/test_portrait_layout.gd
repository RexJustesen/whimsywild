extends RefCounted

const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")
const MAIN_SCENE: PackedScene = preload("res://scenes/main.tscn")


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
			for control_name: String in ["generator_button", "discard_button"]:
				var button: Button = board.get(control_name)
				if not bounds.encloses(button.get_rect()) or button.size.x < 96 or button.size.y < 96:
					failures.append("portrait %dx%d: %s is clipped or too small." % [width, height, control_name])
			if board.get("goal_label").get_rect().intersects(board.get("generator_button").get_rect()):
				failures.append("portrait %dx%d: goal %s overlaps generator %s." % [width, height, board.get("goal_label").get_rect(), board.get("generator_button").get_rect()])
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
	for label: String in ["Seed", "Sprout", "Bloom"]:
		var rendered_width: float = font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x * horizontal_scale
		if font_size < 42 or rendered_width > available:
			failures.append("portrait text: %s does not fit at the measured reference font size." % label)
		cell.text = label
		var minimum: Vector2 = cell.get_combined_minimum_size()
		if minimum.x > 96.0 or minimum.y > 96.0:
			failures.append("portrait text: %s expands the cell beyond its input target." % label)
	sample.free()
	FIXTURES.cleanup_created_storages()
	return {"tests_run": 66, "failures": failures}
