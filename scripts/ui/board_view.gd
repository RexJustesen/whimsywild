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
const GeneratorCatalogScript = preload("res://scripts/game/generator_catalog.gd")
const OrderCatalogScript = preload("res://scripts/game/order_catalog.gd")
const ItemArtScript = preload("res://scripts/ui/item_art.gd")

const TILE_GAP: float = BoardLayoutScript.TILE_GAP
const MAX_TILE_SIZE: float = BoardLayoutScript.MAX_TILE_SIZE
const WORLD_VEIL_ALPHA: float = 0.78
const WORLD_ORDER_FONT_SIZE: int = 32
const WORLD_STATUS_FONT_SIZE: int = 36
const WORLD_GOAL_FONT_SIZE: int = 40
const WORLD_NAV_FONT_SIZE: int = 32
const CRATE_BORDER_COLOR: Color = Color("#5d9c98")

signal nursery_requested
signal gateway_requested
signal action_handled(result: Dictionary)

var catalog: ItemCatalog
var generator_catalog: GeneratorCatalog
var order_catalog: OrderCatalog
var board: BoardState
var rules: BoardRules
var board_input: BoardInput
var feedback: MergeFeedback
var fulfill_button: Button
var discard_button: Button
var marks_panel: Panel
var mark_labels: Dictionary = {}
var order_icon: TextureRect
var not_saved_label: Label
var goal_label: Label
var order_label: Label
var feedback_label: Label
var grid_container: GridContainer
var confirmation_dialog: ConfirmationDialog
var recovery_dialogs: RecoveryDialogs
var session: GameSession
var milestones: Milestones = MilestonesScript.new()
var board_layout: BoardLayout = BoardLayoutScript.new()
var save_storage: Object
# Set by the game shell (before or after the node enters the tree) to enable the world layer:
# dimension backdrop, Nursery and Gateway buttons, the outbound crate, and character names.
var world_content: ContentRegistry = null
# The shell turns this off while another screen or the dialogue is in front of the board.
var input_enabled: bool = true
var nav_row: Control
var dimension_chip: Label
var nursery_button: Button
var gateway_button: Button
var world_backdrop: Control
var world_picture: TextureRect
var initial_board_width: int = BoardState.DEFAULT_WIDTH
var initial_board_height: int = BoardState.DEFAULT_HEIGHT
var catalog_path: String = ItemCatalogScript.DEFAULT_DATA_PATH
var generator_catalog_path: String = GeneratorCatalogScript.DEFAULT_DATA_PATH
var order_catalog_path: String = OrderCatalogScript.DEFAULT_DATA_PATH
var _cell_buttons: Array[Button] = []
var _grid_rect: Rect2 = Rect2()
var _tile_size: float = MAX_TILE_SIZE
var _setup_error: String = ""
var _save_failure_shown: bool = false
var _panel_state: String = ""
var _panel_pending: bool = false
var _panel_balance: int = -1
var _panel_order: String = ""
var _bar_bronze: int = -1
var _bar_silver: int = -1
var _bar_gold: int = -1
var _chrome_dimension_id: String = ""
var _backdrop_asset_id: String = ""


func _ready() -> void:
	_build_background()
	_setup_game()
	_build_controls()
	_build_grid()
	if world_content != null:
		_build_world_chrome()
	_layout_controls()
	recovery_dialogs = RecoveryDialogsScript.new()
	recovery_dialogs.action_requested.connect(_on_recovery_action)
	add_child(recovery_dialogs)
	get_tree().auto_accept_quit = false
	if not _setup_error.is_empty():
		fulfill_button.disabled = true
		feedback.report_rejection(_setup_error)
	else:
		_open_session()
	call_deferred("_layout_controls")


func _process(delta: float) -> void:
	if session == null:
		return
	session.advance_time(delta)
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
		or not input_enabled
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
	board_input.activate_action = _session_activate
	generator_catalog = GeneratorCatalogScript.new()
	if not generator_catalog.load_from_file(catalog, generator_catalog_path):
		_setup_error = "Generator definitions could not be loaded: %s" % generator_catalog.error_message
		return
	order_catalog = OrderCatalogScript.new()
	if not order_catalog.load_from_file(catalog, order_catalog_path):
		_setup_error = "Order definitions could not be loaded: %s" % order_catalog.error_message
		return
	var store: SaveStore = SaveStoreScript.new()
	store.configure(save_storage, catalog)
	session = SessionScript.new()
	session.configure(catalog, store, generator_catalog, order_catalog)
	if world_content != null:
		session.configure_world_content(world_content)


# Enables the world layer. Call before the board enters the tree so a brand-new game starts with
# the world content; calling it later switches the layer on for the running session.
func attach_world_content(content: ContentRegistry) -> void:
	world_content = content
	if session != null:
		session.configure_world_content(content)
		if nav_row == null:
			_build_world_chrome()
		_layout_controls()
		refresh_world()


# Redraws everything that depends on the active dimension after the session changed it.
func refresh_world() -> void:
	if session == null or session.state != "ready":
		return
	_sync_board()
	_update_world_chrome()
	_update_save_status()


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


func _session_activate(position: Vector2i) -> Dictionary:
	return _session_action(session.activate_generator(position))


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
	_update_world_chrome()
	_update_order_panel()
	_update_discard_button()


# Shows the active request and the soft-currency balance. The balance is labelled
# "saved" only when no snapshot is waiting to be confirmed. This runs every frame, so it
# rebuilds the text only when one of its inputs actually changed.
func _update_order_panel() -> void:
	if order_label == null or fulfill_button == null:
		return
	var playable: bool = (
		session != null and order_catalog != null and _setup_error.is_empty()
		and session.state in ["ready", "save_failed", "save_retrying"]
	)
	if not playable:
		_panel_state = ""
		order_label.text = "Request unavailable"
		order_icon.visible = false
		fulfill_button.disabled = true
		return
	_update_marks_bar()
	var pending: bool = session.state != "ready" or session.save_pending
	var balance: int = session.balance()
	var order_id: String = session.active_order_id()
	if (
		session.state == _panel_state and pending == _panel_pending
		and balance == _panel_balance and order_id == _panel_order
	):
		return
	_panel_state = session.state
	_panel_pending = pending
	_panel_balance = balance
	_panel_order = order_id
	var saved_text: String = "Marks pending" if pending else "Marks saved"
	if order_id.is_empty():
		order_label.text = "All requests complete\n%s" % saved_text
		order_icon.visible = false
		fulfill_button.disabled = true
		return
	var definition: Dictionary = order_catalog.get_definition(order_id)
	var reward_currency: String = str(definition.get("reward_currency_id", EconomyState.DEFAULT_CURRENCY))
	order_icon.texture = ItemArtScript.mark_large(reward_currency)
	order_icon.tooltip_text = EconomyState.display_name(reward_currency)
	order_icon.visible = order_icon.texture != null
	if world_content != null:
		order_label.text = "%s\n%s | Reward %d %s" % [
			_requester_name(definition),
			_describe_required_items(definition.get("required_items", {})),
			int(definition.get("reward_amount", 0)),
			EconomyState.short_name(reward_currency)
		]
		fulfill_button.disabled = session.state != "ready"
		return
	order_label.text = "%s: %s\nReward %d %s | %s" % [
		str(definition.get("requester_role", "Visitor")),
		_describe_required_items(definition.get("required_items", {})),
		int(definition.get("reward_amount", 0)),
		EconomyState.short_name(reward_currency),
		saved_text
	]
	fulfill_button.disabled = session.state != "ready"


# Balances are cheap integer reads; the text is rebuilt only when one of them changes.
func _update_marks_bar() -> void:
	if mark_labels.is_empty() or session == null:
		return
	var bronze: int = session.balance("bronze_marks")
	var silver: int = session.balance("silver_marks")
	var gold: int = session.balance("gold_marks")
	if bronze == _bar_bronze and silver == _bar_silver and gold == _bar_gold:
		return
	_bar_bronze = bronze
	_bar_silver = silver
	_bar_gold = gold
	_set_mark_label("bronze_marks", bronze)
	_set_mark_label("silver_marks", silver)
	_set_mark_label("gold_marks", gold)


# Test and tooling hook: the three tier counts in bar order, e.g. "4 0 0".
func marks_text() -> String:
	var parts: Array[String] = []
	for currency_id: String in EconomyState.KNOWN_CURRENCIES:
		parts.append((mark_labels[currency_id] as Label).text)
	return " ".join(parts)


# Without the icon file the tier name is shown instead, so a tier is never colour-only.
func _set_mark_label(currency_id: String, amount: int) -> void:
	var label: Label = mark_labels[currency_id]
	var prefix: String = "" if ItemArtScript.mark_icon(currency_id) != null else EconomyState.short_name(currency_id) + " "
	label.text = "%s%s" % [prefix, EconomyState.compact(amount)]


func _describe_required_items(required_items: Dictionary) -> String:
	var parts: Array[String] = []
	for item_id: String in required_items:
		parts.append("%s x%d" % [_cell_text(item_id), int(required_items[item_id])])
	return ", ".join(parts)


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
	marks_panel = Panel.new()
	marks_panel.name = "MarksBar"
	marks_panel.add_theme_stylebox_override("panel", _panel_style(Color("#fff3dd"), Color("#e9ba5c"), 3))
	var marks_row: HBoxContainer = HBoxContainer.new()
	marks_row.name = "MarksRow"
	marks_row.alignment = BoxContainer.ALIGNMENT_CENTER
	marks_row.add_theme_constant_override("separation", 36)
	marks_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marks_panel.add_child(marks_row)
	marks_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for currency_id: String in EconomyState.KNOWN_CURRENCIES:
		var slot: HBoxContainer = HBoxContainer.new()
		slot.add_theme_constant_override("separation", 10)
		slot.alignment = BoxContainer.ALIGNMENT_CENTER
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var icon: TextureRect = TextureRect.new()
		icon.texture = ItemArtScript.mark_icon(currency_id)
		icon.custom_minimum_size = Vector2(54, 54)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.tooltip_text = EconomyState.display_name(currency_id)
		icon.visible = icon.texture != null
		slot.add_child(icon)
		var count: Label = _new_label("0", 40, Color("#183c42"))
		count.autowrap_mode = TextServer.AUTOWRAP_OFF
		slot.add_child(count)
		marks_row.add_child(slot)
		mark_labels[currency_id] = count
	add_child(marks_panel)
	for currency_id: String in EconomyState.KNOWN_CURRENCIES:
		_set_mark_label(currency_id, 0)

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

	order_label = _new_label("Request unavailable", 40, Color("#183c42"))
	order_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	var order_panel: Panel = Panel.new()
	order_panel.name = "OrderPanel"
	order_panel.add_theme_stylebox_override("panel", _panel_style(Color("#fff3dd"), Color("#c97858"), 3))
	order_panel.add_child(order_label)
	order_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	order_label.offset_left = 14.0
	order_label.offset_right = -6.0
	order_icon = TextureRect.new()
	order_icon.name = "RewardIcon"
	order_icon.custom_minimum_size = Vector2(56, 56)
	order_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	order_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	order_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	order_icon.visible = false
	order_panel.add_child(order_icon)
	order_icon.anchor_left = 1.0
	order_icon.anchor_right = 1.0
	order_icon.anchor_top = 0.0
	order_icon.anchor_bottom = 0.0
	order_icon.offset_left = -68.0
	order_icon.offset_right = -12.0
	order_icon.offset_top = 4.0
	order_icon.offset_bottom = 60.0
	add_child(order_panel)
	order_label = order_panel.get_child(0) as Label

	fulfill_button = _new_button("FULFILL", 42)
	fulfill_button.disabled = true
	fulfill_button.pressed.connect(_on_fulfill_pressed)
	add_child(fulfill_button)

	discard_button = _new_button("DISCARD", 42)
	discard_button.disabled = true
	discard_button.pressed.connect(_on_discard_pressed)
	add_child(discard_button)

	feedback_label = _new_label("Tap the generator to grow seeds.", 40, Color("#183c42"))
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
	cell.expand_icon = true
	cell.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cell.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	grid_container.add_child(cell)
	_cell_buttons.append(cell)


func _layout_controls() -> void:
	if marks_panel == null or grid_container == null:
		return
	var rows: int = board.height if board != null else 6
	var columns: int = board.width if board != null else 5
	var geometry: Dictionary = board_layout.calculate(size, columns, rows, world_content != null)
	if nav_row != null and geometry.has("nav"):
		_set_control_rect(nav_row, geometry["nav"])
		_layout_nav_row()
	_set_control_rect(marks_panel, geometry["marks"])
	_set_control_rect(not_saved_label.get_parent() as Control, geometry["status"])
	_set_control_rect(goal_label, geometry["goal"])
	_set_control_rect(order_label.get_parent() as Control, geometry["order"])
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
	_set_control_rect(fulfill_button, geometry["fulfill"])
	_set_control_rect(feedback_label.get_parent() as Control, geometry["feedback"])


func _set_control_rect(control: Control, rect: Rect2) -> void:
	control.position = rect.position
	control.size = rect.size


func _build_world_chrome() -> void:
	world_backdrop = Control.new()
	world_backdrop.name = "WorldBackdrop"
	world_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	world_picture = TextureRect.new()
	world_picture.name = "Picture"
	world_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	world_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	world_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world_picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	world_backdrop.add_child(world_picture)
	var veil: ColorRect = ColorRect.new()
	veil.name = "Veil"
	veil.color = Color(1.0, 0.953, 0.867, WORLD_VEIL_ALPHA)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	world_backdrop.add_child(veil)
	world_backdrop.visible = false
	add_child(world_backdrop)
	move_child(world_backdrop, 1)

	nav_row = Control.new()
	nav_row.name = "NavRow"
	nav_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var chip: Panel = Panel.new()
	chip.name = "DimensionChip"
	chip.add_theme_stylebox_override("panel", _panel_style(Color("#fff3dd"), Color("#5d9c98"), 3))
	dimension_chip = _new_label("", WORLD_NAV_FONT_SIZE, Color("#493244"), HORIZONTAL_ALIGNMENT_CENTER)
	chip.add_child(dimension_chip)
	dimension_chip.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	nav_row.add_child(chip)
	nursery_button = _new_button("Hub", WORLD_NAV_FONT_SIZE)
	nursery_button.name = "HubButton"
	nursery_button.pressed.connect(func() -> void: nursery_requested.emit())
	nav_row.add_child(nursery_button)
	gateway_button = _new_button("Gateway", WORLD_NAV_FONT_SIZE)
	gateway_button.name = "GatewayButton"
	gateway_button.pressed.connect(func() -> void: gateway_requested.emit())
	nav_row.add_child(gateway_button)
	add_child(nav_row)
	order_label.add_theme_font_size_override("font_size", WORLD_ORDER_FONT_SIZE)
	not_saved_label.add_theme_font_size_override("font_size", WORLD_STATUS_FONT_SIZE)
	goal_label.add_theme_font_size_override("font_size", WORLD_GOAL_FONT_SIZE)
	_panel_state = ""
	_update_world_chrome()


func _layout_nav_row() -> void:
	var gap: float = nav_row.size.y * 0.1
	var button_width: float = nav_row.size.x * 0.27
	var chip: Control = dimension_chip.get_parent() as Control
	var chip_width: float = nav_row.size.x - 2.0 * button_width - 2.0 * gap
	_set_control_rect(chip, Rect2(0.0, 0.0, chip_width, nav_row.size.y))
	_set_control_rect(nursery_button, Rect2(chip_width + gap, 0.0, button_width, nav_row.size.y))
	_set_control_rect(gateway_button, Rect2(chip_width + button_width + 2.0 * gap, 0.0, button_width, nav_row.size.y))


# Shows the active dimension's name and calm backdrop. Only that dimension's image is loaded;
# the previous one is released when the player travels.
func _update_world_chrome() -> void:
	if world_content == null or nav_row == null or session == null:
		return
	var dimension_id: String = session.active_dimension_id()
	if dimension_id == _chrome_dimension_id:
		return
	_chrome_dimension_id = dimension_id
	var definition: Dictionary = world_content.dimensions.get_definition(dimension_id)
	dimension_chip.text = str(definition.get("display_name", dimension_id))
	var asset_id: String = str(definition.get("environment_asset_id", ""))
	if dimension_id == "nursery" and world_content.hubs.has_hub("nursery"):
		var nursery_hub: Dictionary = world_content.hubs.get_definition("nursery")
		dimension_chip.text = str(nursery_hub.get("display_name", "The Nursery"))
		asset_id = str(nursery_hub.get("backdrop_asset_id", ""))
		dimension_chip.tooltip_text = "Tray: %d slots" % session.tray_capacity()
		var waiting: Dictionary = session.waiting_orders("nursery")
		if bool(waiting.get("waiting", false)):
			dimension_chip.tooltip_text += "\nWaiting for the reception desk"
	if not _backdrop_asset_id.is_empty():
		ItemArtScript.release_background(_backdrop_asset_id)
	_backdrop_asset_id = asset_id
	if dimension_id == "nursery":
		world_picture.texture = ItemArtScript.hub_backdrop_texture("nursery")
	else:
		world_picture.texture = ItemArtScript.background_texture(_backdrop_asset_id)
	world_backdrop.visible = world_picture.texture != null


# The requester's full name when the order names a character, otherwise its role.
func _requester_name(definition: Dictionary) -> String:
	var character_id: String = str(definition.get("requester_character_id", ""))
	if world_content != null and not character_id.is_empty():
		var character: Dictionary = world_content.characters.get_definition(character_id)
		if not character.is_empty():
			return str(character["full_name"])
	return str(definition.get("requester_role", "Visitor"))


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
			var texture: Texture2D = ItemArtScript.item_texture(item_id) if not item_id.is_empty() else null
			cell.icon = texture
			cell.text = "" if texture != null else _cell_text(item_id)
			_fit_cell_font(cell)
			cell.tooltip_text = _cell_text(item_id)
			var background: Color = _cell_color(item_id) if texture == null else Color("#fffaf0")
			var border_color: Color = Color("#315e54")
			var border_width: int = 2
			if catalog != null and catalog.is_generator(item_id):
				border_color = Color("#1f5f6b")
				border_width = 5
			if catalog != null and catalog.is_crate(item_id):
				background = Color("#fff3dd")
				border_color = CRATE_BORDER_COLOR
				border_width = 6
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


func _fit_cell_font(cell: Button) -> void:
	var base_size: int = 42
	var font: Font = cell.get_theme_font("font")
	var horizontal_scale: float = (font as FontVariation).variation_transform.x.x if font is FontVariation else 1.0
	var available: float = 94.0
	var width: float = font.get_string_size(cell.text, HORIZONTAL_ALIGNMENT_LEFT, -1, base_size).x * horizontal_scale
	var fitted: int = base_size if width <= available else int(floor(float(base_size) * available / width))
	cell.add_theme_font_size_override("font_size", fitted)


func _cell_text(item_id: String) -> String:
	match item_id:
		"moonflower_seed":
			return "Seed"
		"moonflower_sprout":
			return "Sprout"
		"moonflower_bloom":
			return "Bloom"
		"moonflower_generator":
			return "Gen"
		_:
			if catalog == null or not catalog.has_item(item_id):
				return ""
			var words: PackedStringArray = str(catalog.get_definition(item_id).get("display_name", "")).split(" ", false)
			return words[words.size() - 1] if not words.is_empty() else ""


func _cell_color(item_id: String) -> Color:
	match item_id:
		"moonflower_seed":
			return Color("#f7d8a8")
		"moonflower_sprout":
			return Color("#b8e3c2")
		"moonflower_bloom":
			return Color("#e6c6ef")
		"moonflower_generator":
			return Color("#a8dce6")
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
		or catalog.is_generator(board.get_item_at(
			board_input.selected_position.x,
			board_input.selected_position.y
		))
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
		"fulfilled":
			feedback.report_fulfilled(message)
		"missing_items":
			feedback.report_request_blocked(_describe_missing(result.get("missing", {})))
		"already_completed":
			feedback.report_message(message)
		"sent_to_tray":
			var sent_item: Dictionary = catalog.get_definition(str(result.get("item_id", ""))) if catalog != null else {}
			feedback.report_sent("%s is in the nursery tray." % str(sent_item.get("display_name", "The item")))
		"tray_full":
			feedback.report_tray_full(message)
		"not_finished", "no_crate":
			feedback.report_rejection(message)
		"cancelled":
			feedback.report_message("Drag cancelled — item remains in its source cell.")
		"discard_cancelled":
			feedback.report_message("Discard cancelled — item remains on the board.")
	_refresh_grid()
	_update_order_panel()
	action_handled.emit(result)


func _describe_missing(missing: Dictionary) -> String:
	var parts: Array[String] = []
	for item_id: String in missing:
		parts.append("%d more %s" % [int(missing[item_id]), _cell_text(item_id)])
	return "Request needs %s." % ", ".join(parts) if not parts.is_empty() else "Request not ready."


# Taps the board's generator, exactly as a pointer tap on its cell does.
func activate_generator() -> Dictionary:
	if session == null or rules == null:
		feedback.report_rejection("The Moonflower catalog is unavailable.")
		return {"status": "rejected", "message": "The Moonflower catalog is unavailable."}
	var result: Dictionary = _session_action(session.activate_generator())
	_handle_action_result(result)
	return result


func is_generator_enabled() -> bool:
	return session != null and session.state == "ready" and _setup_error.is_empty()


func _on_fulfill_pressed() -> void:
	if session == null:
		feedback.report_rejection("The request is unavailable.")
		return
	var active_order_id: String = session.active_order_id()
	if active_order_id.is_empty():
		feedback.report_message("All requests are complete.")
		return
	_handle_action_result(_session_action(session.fulfill_order(active_order_id, true)))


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
		"merge", "fulfilled":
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
