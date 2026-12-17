extends SceneTree

# Renders the real HubView with staged upgrade states in isolated test storage.
# Run windowed. An optional absolute output directory may follow `--`.
const FX: Script = preload("res://tests/support/world_fixtures.gd")
const DEFAULT_OUTPUT: String = "res://art/pending-approval/018-nursery-hub-style/actual-captures"

var _session: GameSession
var _content: ContentRegistry
var _hub: HubView
var _viewport: SubViewport
var _output_dir: String


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("SCREEN CAPTURE FAILED: a windowed renderer is required.")
		quit(1)
		return
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() > 1:
		printerr("usage: -- [absolute-output-directory]")
		quit(2)
		return
	_output_dir = ProjectSettings.globalize_path(DEFAULT_OUTPUT) if args.is_empty() else args[0]
	if not _output_dir.is_absolute_path():
		printerr("SCREEN CAPTURE FAILED: output directory must be absolute.")
		quit(2)
		return
	var make_error: Error = DirAccess.make_dir_recursive_absolute(_output_dir)
	if make_error != OK:
		printerr("SCREEN CAPTURE FAILED: %s" % error_string(make_error))
		quit(1)
		return
	var failures: Array[String] = []
	var context: Dictionary = FX.ready_context("hub_capture", failures)
	if context.is_empty():
		printerr("SCREEN CAPTURE FAILED: %s" % "; ".join(failures))
		FX.FIXTURES.cleanup_created_storages()
		quit(1)
		return
	_session = context["session"]
	_content = context["content"]
	_viewport = SubViewport.new()
	_viewport.disable_3d = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_viewport)
	_hub = HubView.new()
	_viewport.add_child(_hub)
	_hub.setup(_session, _content)
	_hub.visible = true
	var upgrades: Array[Dictionary] = []
	for upgrade: Dictionary in _content.nursery.get_all_definitions():
		if str(upgrade.get("hub_id", "")) == "nursery":
			upgrades.append(upgrade)
	var all_ids: Array[String] = []
	for upgrade: Dictionary in upgrades:
		all_ids.append(str(upgrade["id"]))
	var named_states: Dictionary = {
		"new_game": [],
		"first_upgrade": ["clear_the_courtyard"],
		"three_installed": ["clear_the_courtyard", "mend_the_greenhouse", "mend_the_gateway"],
		"all_authored_hub_upgrades": all_ids
	}
	var ok: bool = true
	for capture_size: Vector2i in [Vector2i(360, 640), Vector2i(720, 1280)]:
		_viewport.size = capture_size
		_hub.size = Vector2(capture_size)
		for state_name: String in named_states:
			if not await _capture(state_name, named_states[state_name], capture_size):
				ok = false
				break
		if not ok:
			break
		for upgrade: Dictionary in upgrades:
			var earlier: Array[String] = []
			for other: Dictionary in upgrades:
				if other["feature_id"] == upgrade["feature_id"] \
						and int(other["feature_level"]) < int(upgrade["feature_level"]):
					earlier.append(str(other["id"]))
			var after: Array[String] = earlier.duplicate()
			after.append(str(upgrade["id"]))
			if not await _capture("%s_before" % upgrade["id"], earlier, capture_size) \
					or not await _capture("%s_after" % upgrade["id"], after, capture_size):
				ok = false
				break
		if not ok:
			break
	_session.finish_writer()
	_viewport.free()
	FX.FIXTURES.cleanup_created_storages()
	if ok:
		print("SCREEN CAPTURES OK: %s (staged upgrade states; no artwork approval implied)" % _output_dir)
	quit(0 if ok else 1)


func _capture(name: String, installed: Array, capture_size: Vector2i) -> bool:
	var nursery: NurseryState = _session.get("_nursery") as NurseryState
	var data: Dictionary = nursery.to_data()
	data["installed_upgrade_ids"] = installed.duplicate()
	data["completed_upgrade_ids"] = installed.duplicate()
	if not nursery.load_data(data):
		printerr("SCREEN CAPTURE FAILED: %s" % nursery.error_message)
		return false
	_hub.refresh()
	await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = _viewport.get_texture().get_image()
	if image == null or image.get_size() != capture_size:
		printerr("SCREEN CAPTURE FAILED: viewport image has incorrect dimensions.")
		return false
	var path: String = _output_dir.path_join("%s_%dx%d.png" % [name, capture_size.x, capture_size.y])
	if FileAccess.file_exists(path):
		printerr("SCREEN CAPTURE FAILED: refusing to overwrite %s" % path)
		return false
	var error: Error = image.save_png(path)
	if error != OK:
		printerr("SCREEN CAPTURE FAILED: %s" % error_string(error))
		return false
	return true
