extends Control
class_name BoardView

const BoardStateScript = preload("res://scripts/game/board_state.gd")
const ItemCatalogScript = preload("res://scripts/game/item_catalog.gd")
const BoardRulesScript = preload("res://scripts/game/board_rules.gd")
const BoardInputScript = preload("res://scripts/ui/board_input.gd")
const MergeFeedbackScript = preload("res://scripts/ui/merge_feedback.gd")
const SessionScript = preload("res://scripts/game/session.gd")
const SaveStoreScript = preload("res://scripts/persistence/save_store.gd")
const RecoveryDialogsScript = preload("res://scripts/ui/recovery_dialogs.gd")
const MilestonesScript = preload("res://scripts/ui/milestones.gd")
const BoardLayoutScript = preload("res://scripts/ui/board_layout.gd")

const TILE_GAP: float = BoardLayoutScript.TILE_GAP
const MAX_TILE_SIZE: float = BoardLayoutScript.MAX_TILE_SIZE

var catalog: ItemCatalog
var board: BoardState
var rules: BoardRules
var board_input: BoardInput
var feedback: MergeFeedback
var generator_button: Button
var discard_button: Button
var title_label: Label
var not_saved_label: Label
var goal_label: Label
var feedback_label: Label
var grid_container: GridContainer
var confirmation_dialog: ConfirmationDialog
var recovery_dialogs: RecoveryDialogs
var session: GameSession
var milestones: Milestones = MilestonesScript.new()
var board_layout: BoardLayout = BoardLayoutScript.new()
var save_storage: Object
var initial_board_width: int = BoardState.DEFAULT_WIDTH
var initial_board_height: int = BoardState.DEFAULT_HEIGHT
var catalog_path: String = ItemCatalogScript.DEFAULT_DATA_PATH
var _cell_buttons: Array[Button] = []
var _grid_rect: Rect2 = Rect2()
var _tile_size: float = MAX_TILE_SIZE
var _setup_error: String = ""
var _save_failure_shown: bool = false


func _ready() -> void:
	_build_background()
	_setup_game()
	_build_controls()
	_build_grid()
	_layout_controls()
	recovery_dialogs = RecoveryDialogsScript.new()
	recovery_dialogs.action_requested.connect(_on_recovery_action)
	add_child(recovery_dialogs)
	get_tree().auto_accept_quit = false
	if not _setup_error.is_empty():
		generator_button.disabled = true
		feedback.report_rejection(_setup_error)
	else:
		_open_session()
	call_deferred("_layout_controls")


func _process(_delta: float) -> void:
	if session == null:
		return
	var previous_state: String = session.state
	if session.save_pending and session.state != "save_failed":
		var result: Dictionary = session.process_next_save()
		if result.get("status") == "save_failed":
			_show_save_failure(str(result.get("error", "Could not save progress.")))
	if session.state == "save_failed" and not _save_failure_shown:
		_show_save_failure(session.last_save_error)
	if previous_state != "ready" and session.state == "ready":
		_sync_board()
	_update_save_status()


func _exit_tree() -> void:
	if session != null:
		session.finish_writer()
	if get_tree() != null:
		get_tree().auto_accept_quit = true


func _input(event: InputEvent) -> void:
	if (
		board_input == null or session == null or session.state != "ready" or not _setup_error.is_empty()
		or (confirmation_dialog != null and confirmation_dialog.visible)
		or (recovery_dialogs != null and recovery_dialogs.current_dialog != null
			and recovery_dialogs.current_dialog.visible)
	):
		return
	var pointer_event: bool = event is InputEventMouseButton or event is InputEventScreenTouch
	if not pointer_event:
		return
	var pointer_position: Vector2 = (get_global_transform_with_canvas().affine_inverse() * event.position)
	var result: Dictionary = board_input.handle_event(event, pointer_position)
	if not result.get("handled", false):
		return
	if result.get("status", "") == "selected":
		_refresh_grid()
		_update_discard_button()
	else:
		_handle_action_result(result)
	get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_request_quit()
	elif what == NOTIFICATION_RESIZED and grid_container != null:
		_layout_controls()
	elif (
		what == NOTIFICATION_APPLICATION_FOCUS_OUT
		or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT
	) and board_input != null and board_input.drag_source != BoardInputScript.INVALID_CELL:
		var result: Dictionary = board_input.handle_focus_lost()
		_handle_action_result(result)


func _setup_game() -> void:
	feedback = MergeFeedbackScript.new()
	feedback.feedback_changed.connect(_on_feedback_changed)
	add_child(feedback)
	catalog = ItemCatalogScript.new()
	if not catalog.load_from_file(catalog_path):
		_setup_error = "Moonflower catalog could not be loaded: %s" % catalog.error_message
		return
	board = BoardStateScript.new()
	rules = BoardRulesScript.new(catalog, board)
	board_input = BoardInputScript.new(rules)
	board_input.drop_action = _session_drop
	board_input.discard_action = _session_discard
	var store: SaveStore = SaveStoreScript.new()
	store.configure(save_storage, catalog)
	session = SessionScript.new()
	session.configure(catalog, store)


func configure_board_dimensions(columns: int, rows: int) -> bool:
	if session != null and session.state != "no_save":
		return false
	if board == null or not board.configure(columns, rows):
		return false
	board_input.handle_focus_lost()
	board_input.selected_position = BoardInputScript.INVALID_CELL
	if grid_container != null:
		for cell: Node in grid_container.get_children():
			grid_container.remove_child(cell)
			cell.queue_free()
		_cell_buttons.clear()
		grid_container.columns = board.width
		for _index: int in range(board.width * board.height):
			_add_cell_button()
		_layout_controls()
		_refresh_grid()
	return true


func _open_session() -> void:
	var result: Dictionary = session.load_game()
	match str(result.get("status", "")):
		"no_save":
			var started: Dictionary = session.start_new_game(false, initial_board_width, initial_board_height)
			if not bool(started.get("ok", false)):
				if session.state == "save_failed":
					_show_save_failure(str(started.get("error", "Initial save failed.")))
				else:
					recovery_dialogs.show_load_error(str(started.get("error", "Could not start a new game.")))
		"ready":
			_sync_board()
		"recovery_choice":
			recovery_dialogs.show_candidates(session.candidates, str(result.get("error", "")))
		_:
			recovery_dialogs.show_load_error(str(result.get("error", result.get("message", "Could not load progress."))))
	_update_save_status()


func _sync_board() -> bool:
	var old_size: Vector2i = Vector2i(board.width, board.height)
	if not board.load_data(session.board_data(), catalog):
		_setup_error = "Could not display the saved board: %s" % board.error_message
		feedback.report_rejection(_setup_error)
		return false
	if old_size != Vector2i(board.width, board.height):
		for cell: Node in grid_container.get_children():
			grid_container.remove_child(cell)
			cell.queue_free()
		_cell_buttons.clear()
		grid_container.columns = board.width
		for _index: int in range(board.width * board.height):
			_add_cell_button()
		_layout_controls()
	_refresh_grid()
	return true


func _session_drop(source: Vector2i, target: Vector2i) -> Dictionary:
	return _session_action(session.drop(source, target))


func _session_discard(position: Vector2i) -> Dictionary:
	return _session_action(session.discard(position, true))


func _session_action(result: Dictionary) -> Dictionary:
	if result.get("status") == "saving":
		if not _sync_board():
			return {"status": "rejected", "message": _setup_error}
		_update_save_status()
		return result.get("action", {})
	if result.get("status") == "save_failed":
		_show_save_failure(session.last_save_error)
	return result


func _update_save_status() -> void:
	if session == null or not_saved_label == null:
		return
	generator_button.disabled = session.state != "ready" or not _setup_error.is_empty()
	if session.state == "save_failed":
		not_saved_label.text = "SAVE FAILED - RETRY OR QUIT"
	elif session.save_pending:
		not_saved_label.text = "SAVING - NOT CONFIRMED"
	elif session.state == "ready":
		not_saved_label.text = "PROGRESS SAVED LOCALLY"
	else:
		not_saved_label.text = "PROGRESS NOT YET AVAILABLE"
	if session.state in ["ready", "save_failed", "save_retrying"]:
		goal_label.text = milestones.describe(session.progress_data())
	_update_discard_button()


func _show_save_failure(details: String) -> void:
	if not _save_failure_shown:
		_save_failure_shown = true
		recovery_dialogs.show_save_error(details)


func _request_quit() -> void:
	if session == null:
		get_tree().quit()
		return
	var warning: Dictionary = session.quit_warning()
	if bool(warning.get("warn", false)):
		if session.state == "save_failed":
			_save_failure_shown = false
			_show_save_failure("Saving failed.")
		else:
			recovery_dialogs.show_pending_quit()
	else:
		session.finish_writer()
		get_tree().quit()


func _on_recovery_action(action: String, value: String) -> void:
	match action:
		"candidate":
			var chosen: Dictionary = session.choose_candidate(value)
			if bool(chosen.get("ok", false)):
				_sync_board()
			else:
				recovery_dialogs.show_load_error(str(chosen.get("error", "Could not restore the chosen state.")))
		"retry_save":
			_save_failure_shown = false
			if not session.retry_save():
				_show_save_failure("The failed save could not be retried.")
		"retry_load":
			_open_session()
		"new_game":
			recovery_dialogs.show_new_game_confirmation()
		"confirm_new_game":
			var started: Dictionary = session.start_new_game(true, initial_board_width, initial_board_height)
			if not bool(started.get("ok", false)):
				if session.state == "save_failed":
					_show_save_failure(str(started.get("error", "Initial save failed.")))
				else:
					recovery_dialogs.show_load_error(str(started.get("error", "Could not start a new game.")))
		"quit":
			session.finish_writer()
			get_tree().quit()
	_update_save_status()


func _build_background() -> void:
	var background: ColorRect = ColorRect.new()
	background.color = Color("#dff0e8")
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)


func _build_controls() -> void:
	title_label = _new_label("Moonflower Merge", 52, Color("#183c42"), HORIZONTAL_ALIGNMENT_CENTER)
	add_child(title_label)

	not_saved_label = _new_label(
		"TEMPORARY SESSION — PROGRESS IS NOT SAVED",
		42,
		Color("#ffffff"),
		HORIZONTAL_ALIGNMENT_CENTER
	)
	not_saved_label.add_theme_color_override("font_shadow_color", Color("#291f43"))
	not_saved_label.add_theme_constant_override("shadow_offset_x", 1)
	not_saved_label.add_theme_constant_override("shadow_offset_y", 2)
	var warning_panel: Panel = Panel.new()
	warning_panel.name = "NotSavedWarning"
	warning_panel.add_theme_stylebox_override("panel", _panel_style(Color("#8d365b"), Color("#4f1838"), 3))
	warning_panel.add_child(not_saved_label)
	not_saved_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(warning_panel)
	not_saved_label = warning_panel.get_child(0) as Label

	goal_label = _new_label(
		"1/3: Generate a seed.",
		44,
		Color("#183c42"),
		HORIZONTAL_ALIGNMENT_CENTER
	)
	goal_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	add_child(goal_label)

	generator_button = _new_button("GENERATE SEED", 42)
	generator_button.pressed.connect(_on_generate_pressed)
	add_child(generator_button)

	discard_button = _new_button("DISCARD SELECTED", 42)
	discard_button.disabled = true
	discard_button.pressed.connect(_on_discard_pressed)
	add_child(discard_button)

	feedback_label = _new_label("Select an item or generate a seed to begin.", 40, Color("#183c42"))
	feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var feedback_panel: Panel = Panel.new()
	feedback_panel.name = "FeedbackBanner"
	feedback_panel.add_theme_stylebox_override("panel", _panel_style(Color("#fffaf0"), Color("#49675f"), 2))
	feedback_panel.add_child(feedback_label)
	feedback_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(feedback_panel)
	feedback_label = feedback_panel.get_child(0) as Label

	confirmation_dialog = ConfirmationDialog.new()
	confirmation_dialog.title = "Discard this Moonflower?"
	confirmation_dialog.dialog_text = "This item will be removed from the board."
	confirmation_dialog.ok_button_text = "Discard"
	confirmation_dialog.confirmed.connect(_on_discard_confirmed)
	confirmation_dialog.canceled.connect(_on_discard_cancelled)
	add_child(confirmation_dialog)


func _build_grid() -> void:
	grid_container = GridContainer.new()
	grid_container.name = "MoonflowerBoard"
	grid_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grid_container.add_theme_constant_override("h_separation", int(TILE_GAP))
	grid_container.add_theme_constant_override("v_separation", int(TILE_GAP))
	grid_container.clip_contents = false
	add_child(grid_container)
	if board == null:
		return
	grid_container.columns = board.width
	for _index: int in range(board.width * board.height):
		_add_cell_button()
	_refresh_grid()


func _add_cell_button() -> void:
	var cell: Button = _new_button("", 42)
	var compact_font: FontVariation = FontVariation.new()
	compact_font.base_font = ThemeDB.fallback_font
	compact_font.variation_transform = Transform2D(Vector2(0.75, 0), Vector2(0, 1), Vector2.ZERO)
	compact_font.spacing_glyph = -5
	cell.add_theme_font_override("font", compact_font)
	cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.focus_mode = Control.FOCUS_NONE
	cell.clip_text = true
	grid_container.add_child(cell)
	_cell_buttons.append(cell)


func _layout_controls() -> void:
	if title_label == null or grid_container == null:
		return
	var rows: int = board.height if board != null else 6
	var columns: int = board.width if board != null else 5
	var geometry: Dictionary = board_layout.calculate(size, columns, rows)
	_set_control_rect(title_label, geometry["title"])
	_set_control_rect(not_saved_label.get_parent() as Control, geometry["status"])
	_set_control_rect(goal_label, geometry["goal"])
	_set_control_rect(generator_button, geometry["generator"])
	_grid_rect = geometry["grid"]
	_tile_size = float(geometry["cell_size"])
	_set_control_rect(grid_container, _grid_rect)
	grid_container.add_theme_constant_override("h_separation", roundi(float(geometry["cell_gap"])))
	grid_container.add_theme_constant_override("v_separation", roundi(float(geometry["cell_gap"])))
	if board_input != null:
		board_input.configure_grid(_grid_rect, _tile_size, float(geometry["cell_gap"]))
	for cell: Button in _cell_buttons:
		cell.custom_minimum_size = Vector2(_tile_size, _tile_size)
	_set_control_rect(discard_button, geometry["discard"])
	_set_control_rect(feedback_label.get_parent() as Control, geometry["feedback"])


func _set_control_rect(control: Control, rect: Rect2) -> void:
	control.position = rect.position
	control.size = rect.size


func _refresh_grid() -> void:
	if board == null or grid_container == null:
		return
	for y: int in range(board.height):
		for x: int in range(board.width):
			var index: int = y * board.width + x
			if index >= _cell_buttons.size():
				continue
			var item_id: String = board.get_item_at(x, y)
			var cell: Button = _cell_buttons[index]
			cell.text = _cell_text(item_id)
			var background: Color = _cell_color(item_id)
			var border_color: Color = Color("#315e54")
			var border_width: int = 2
			if board_input != null and board_input.selected_position == Vector2i(x, y):
				border_color = Color("#34224d")
				border_width = 6
			cell.add_theme_stylebox_override(
				"normal",
				_cell_style(background, border_color, border_width)
			)
			cell.add_theme_stylebox_override(
				"hover",
				_cell_style(background.lightened(0.08), border_color, border_width)
			)
			cell.add_theme_stylebox_override(
				"pressed",
				_cell_style(background.darkened(0.08), border_color, border_width)
			)
	_update_discard_button()


func _cell_text(item_id: String) -> String:
	match item_id:
		"moonflower_seed":
			return "Seed"
		"moonflower_sprout":
			return "Sprout"
		"moonflower_bloom":
			return "Bloom"
		_:
			return ""


func _cell_color(item_id: String) -> Color:
	match item_id:
		"moonflower_seed":
			return Color("#f7d8a8")
		"moonflower_sprout":
			return Color("#b8e3c2")
		"moonflower_bloom":
			return Color("#e6c6ef")
		_:
			return Color("#fffaf0")


func _update_discard_button() -> void:
	if discard_button == null:
		return
	discard_button.disabled = (
		board_input == null
		or session == null or session.state != "ready" or not _setup_error.is_empty()
		or board_input.selected_position == BoardInputScript.INVALID_CELL
		or board.get_item_at(
			board_input.selected_position.x,
			board_input.selected_position.y
		).is_empty()
	)


func _handle_action_result(result: Dictionary) -> void:
	var status: String = str(result.get("status", ""))
	var message: String = str(result.get("message", ""))
	match status:
		"merged":
			var item_id: String = str(result.get("item_id", ""))
			var definition: Dictionary = catalog.get_definition(item_id) if catalog != null else {}
			var display_name: String = str(definition.get("display_name", "Moonflower"))
			if bool(result.get("badge_awarded", false)):
				display_name = "Bloom - badge earned!"
			feedback.report_merge(display_name)
		"rejected":
			feedback.report_rejection(message)
		"queue_full":
			feedback.report_message("Saving in progress; please wait.")
		"not_ready", "invalid":
			feedback.report_rejection(message)
		"board_full":
			feedback.report_board_full(message)
		"moved", "generated", "discarded":
			feedback.report_message(message)
		"cancelled":
			feedback.report_message("Drag cancelled — item remains in its source cell.")
		"discard_cancelled":
			feedback.report_message("Discard cancelled — item remains on the board.")
	_refresh_grid()


func _on_generate_pressed() -> void:
	if rules == null:
		feedback.report_rejection("The Moonflower catalog is unavailable.")
		return
	_handle_action_result(_session_action(session.generate_seed()))


func _on_discard_pressed() -> void:
	if board_input != null and board_input.request_discard():
		confirmation_dialog.popup_centered()
	else:
		feedback.report_rejection("Select an occupied cell before discarding.")


func _on_discard_confirmed() -> void:
	if board_input != null:
		_handle_action_result(board_input.confirm_discard(true))


func _on_discard_cancelled() -> void:
	if board_input != null and board_input.discard_confirmation_pending:
		_handle_action_result(board_input.confirm_discard(false))


func _on_feedback_changed(kind: String, message: String, _revision: int) -> void:
	if feedback_label == null:
		return
	feedback_label.text = message
	match kind:
		"merge":
			feedback_label.add_theme_color_override("font_color", Color("#4b235d"))
			_pulse_feedback()
		"rejected", "board_full":
			feedback_label.add_theme_color_override("font_color", Color("#71302f"))
			_pulse_feedback()
		_:
			feedback_label.add_theme_color_override("font_color", Color("#183c42"))


func _pulse_feedback() -> void:
	var panel: Control = feedback_label.get_parent() as Control
	panel.pivot_offset = panel.size * 0.5
	var tween: Tween = create_tween()
	tween.tween_property(panel, "scale", Vector2(1.035, 1.035), 0.09)
	tween.tween_property(panel, "scale", Vector2.ONE, 0.12)


func _new_label(
	text_value: String,
	font_size: int,
	font_color: Color,
	alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
) -> Label:
	var label: Label = Label.new()
	label.text = text_value
	label.horizontal_alignment = alignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", font_color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _new_button(text_value: String, font_size: int) -> Button:
	var button: Button = Button.new()
	button.text = text_value
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", Color("#183c42"))
	button.add_theme_color_override("font_hover_color", Color("#183c42"))
	button.add_theme_color_override("font_pressed_color", Color("#183c42"))
	button.add_theme_color_override("font_disabled_color", Color("#4b5952"))
	button.add_theme_stylebox_override("normal", _panel_style(Color("#c8e8d9"), Color("#49675f"), 3))
	button.add_theme_stylebox_override("hover", _panel_style(Color("#d8f1e4"), Color("#315e54"), 4))
	button.add_theme_stylebox_override("pressed", _panel_style(Color("#a9d8c3"), Color("#315e54"), 4))
	button.add_theme_stylebox_override("disabled", _panel_style(Color("#e1e5df"), Color("#87938c"), 2))
	button.focus_mode = Control.FOCUS_NONE
	return button


func _panel_style(fill: Color, outline: Color, outline_width: int) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = outline
	style.set_border_width_all(outline_width)
	style.set_corner_radius_all(10)
	style.content_margin_left = 8.0
	style.content_margin_right = 8.0
	style.content_margin_top = 4.0
	style.content_margin_bottom = 4.0
	return style


func _cell_style(fill: Color, outline: Color, outline_width: int) -> StyleBoxFlat:
	var style: StyleBoxFlat = _panel_style(fill, outline, outline_width)
	style.content_margin_left = 1.0
	style.content_margin_right = 1.0
	return style
