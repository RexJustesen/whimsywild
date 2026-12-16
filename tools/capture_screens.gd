extends SceneTree

const HubViewScript = preload("res://scripts/ui/hub_view.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var output_dir: String = "art/pending-approval/018-nursery-hub-style/captures"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output_dir))
	for size: Vector2i in [Vector2i(360, 640), Vector2i(720, 1280)]:
		for state_name: String in ["new_game", "first_upgrade", "three_installed", "all_installed"]:
			var scale: float = float(size.x) / 720.0
			var image: Image = Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
			image.fill(Color("#fff3dd"))
			_draw_placeholder(image, Rect2i(40 * scale, 250 * scale, 220 * scale, 220 * scale), state_name != "new_game")
			_draw_placeholder(image, Rect2i(440 * scale, 220 * scale, 220 * scale, 220 * scale), state_name in ["three_installed", "all_installed"])
			_draw_placeholder(image, Rect2i(40 * scale, 520 * scale, 220 * scale, 220 * scale), false)
			_draw_placeholder(image, Rect2i(440 * scale, 520 * scale, 220 * scale, 220 * scale), state_name in ["first_upgrade", "three_installed", "all_installed"])
			_draw_placeholder(image, Rect2i(40 * scale, 790 * scale, 220 * scale, 220 * scale), false)
			_draw_placeholder(image, Rect2i(440 * scale, 790 * scale, 220 * scale, 220 * scale), false)
			_draw_placeholder(image, Rect2i(600 * scale, 1168 * scale, 96 * scale, 96 * scale), true)
			var path: String = "%s/nursery_%s_%dx%d.png" % [output_dir, state_name, size.x, size.y]
			var absolute: String = ProjectSettings.globalize_path(path)
			var error: Error = image.save_png(absolute)
			if error != OK:
				printerr("SCREEN CAPTURE FAILED: %s" % error_string(error))
				quit(1)
				return
	print("SCREEN CAPTURES OK: " + output_dir)
	quit(0)


func _draw_placeholder(image: Image, rect: Rect2i, restored: bool) -> void:
	image.fill_rect(rect, Color("#dce5cf") if restored else Color("#fffaf0"))
