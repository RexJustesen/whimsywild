extends SceneTree
# Captures the real rendered shell screens, in a real window, as PNGs. Run one size per process:
#   Godot --path <project> --script res://tests/support/capture_screens.gd -- <window_width> <output_dir>
# The window is <width> x <width * 16 / 9>. The game keeps its own isolated test profile, never a
# real save, and the profile is removed afterwards.

const SHELL_FX: Script = preload("res://tests/support/shell_fixtures.gd")
const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")

var _width: int = 360
var _output_dir: String = ""
var _shell: GameShell


func _initialize() -> void:
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	if arguments.size() >= 1:
		_width = int(arguments[0])
	if arguments.size() >= 2:
		_output_dir = arguments[1]
	call_deferred("_run")


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(_width, _width * 16 / 9))
	await process_frame
	await process_frame
	_shell = SHELL_FX.SHELL_SCENE.instantiate() as GameShell
	_shell.save_storage = FIXTURES.create_isolated_storage("capture_%d" % _width)
	root.add_child(_shell)
	await _settle()
	await _frames(3)
	await _shot("01_dialogue_first_line")
	_shell.dialogue_view.advance()
	await _settle()
	await _frames(2)
	await _shot("02_dialogue_second_line")
	for _step: int in range(60):
		if not _shell.dialogue_view.is_open():
			break
		_shell.dialogue_view.advance()
		await _settle()
	await _frames(2)
	SHELL_FX.grant(_shell, "bronze_marks", 4)
	SHELL_FX.grant(_shell, "silver_marks", 1)
	var tray: NurseryTrayState = (_shell.session.get("_world") as WorldState).tray()
	tray.add_item("moonflower_bloom", "verdant_hollow")
	tray.add_item("lanternshroom_cap", "verdant_hollow")
	_shell.nursery_view.refresh()
	await _frames(2)
	await _shot("03_nursery")
	_shell.nursery_view.set_upgrades_open(true)
	await _frames(2)
	await _shot("04_nursery_upgrades")
	_shell.show_screen(GameShell.Screen.DIMENSIONS)
	await _frames(2)
	await _shot("05_gateway")
	_shell.show_screen(GameShell.Screen.BOARD)
	_shell.board_view.activate_generator()
	await _settle()
	var spot: Vector2i = SHELL_FX.empty_cell(_shell)
	SHELL_FX.put_item(_shell, "lanternshroom_cap", spot)
	spot = SHELL_FX.empty_cell(_shell)
	SHELL_FX.put_item(_shell, "whistlevine_tendril", spot)
	spot = SHELL_FX.empty_cell(_shell)
	SHELL_FX.put_item(_shell, "moonflower_bloom", spot)
	await _frames(2)
	await _shot("06_board")
	SHELL_FX.drag(_shell, "mouse", spot, SHELL_FX.cell_with(_shell.session, "outbound_crate"))
	await _settle()
	await _frames(2)
	await _shot("07_board_sent")
	_shell.free()
	FIXTURES.cleanup_created_storages()
	quit(0)


func _settle() -> void:
	for _attempt: int in range(600):
		await process_frame
		var session: GameSession = _shell.session
		if session.state == "ready" and session.pending_count == 0 and not session.save_pending:
			return


func _frames(count: int) -> void:
	for _index: int in range(count):
		await process_frame


func _shot(step: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	var path: String = _output_dir.path_join("%s_%d.png" % [step, _width])
	image.save_png(path)
	print("[%s] saved %s %s" % [step, path, str(image.get_size())])
