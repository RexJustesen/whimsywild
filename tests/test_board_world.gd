extends RefCounted

const SHELL_FX: Script = preload("res://tests/support/shell_fixtures.gd")
const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")
const BOARD_SCENE: PackedScene = preload("res://scenes/board.tscn")
const ItemArtScript = preload("res://scripts/ui/item_art.gd")
const VERDANT_ASSET_ID: String = "environment_verdant_hollow_background"


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_header_chip_buttons_and_backdrop(failures)
	tests_run += 1
	_test_requester_is_shown_by_full_name(failures)
	tests_run += 1
	_test_crate_and_new_item_cells(failures)
	tests_run += 1
	_test_dropping_on_the_crate_reports_sent_full_and_unfinished(failures)
	tests_run += 1
	_test_world_layout_fits_the_design_space(failures)
	tests_run += 1
	_test_standalone_board_has_no_world_layer(failures)
	ItemArtScript.release_background()
	FIXTURES.cleanup_created_storages()
	return {"tests_run": tests_run, "failures": failures}


func _test_header_chip_buttons_and_backdrop(failures: Array[String]) -> void:
	ItemArtScript.release_background()
	var shell: GameShell = SHELL_FX.ready_shell("world_header", failures)
	var board: BoardView = shell.board_view
	if board.dimension_chip.text != "The Nursery":
		failures.append("world header: the chip must name the dimension (%s)." % board.dimension_chip.text)
	if board.nursery_button.text != "Hub" or board.gateway_button.text != "Gateway":
		failures.append("world header: the buttons must read Hub and Gateway.")
	if not board.world_backdrop.visible or board.world_picture.texture == null:
		failures.append("world header: the board must show the dimension's backdrop.")
	var veil: ColorRect = board.world_backdrop.get_node("Veil")
	if veil.color.a < 0.6 or veil.color.a >= 1.0:
		failures.append("world header: the backdrop must sit behind a mostly opaque cream veil (alpha %.2f)." % veil.color.a)
	if ",".join(ItemArtScript.loaded_backgrounds()) != "environment_nursery_neglected":
		failures.append("world header: only the active dimension's image may be held (%s)." % str(ItemArtScript.loaded_backgrounds()))
	for control: Control in [board.world_backdrop, board.world_picture, veil]:
		if control.mouse_filter != Control.MOUSE_FILTER_IGNORE:
			failures.append("world header: the backdrop must not catch pointer input.")
	(shell.session.get("_world") as WorldState).unlock_dimension("cloudmere_isles")
	shell.session.switch_dimension("cloudmere_isles")
	board.refresh_world()
	if board.dimension_chip.text != "Cloudmere Isles" or board.world_backdrop.visible:
		failures.append("world header: with no approved art the plain board look must remain.")
	if not ItemArtScript.loaded_backgrounds().is_empty():
		failures.append("world header: the dimension left behind must be released (%s)." % str(ItemArtScript.loaded_backgrounds()))
	shell.free()


func _test_requester_is_shown_by_full_name(failures: Array[String]) -> void:
	var shell: GameShell = SHELL_FX.ready_shell("world_requester", failures)
	var board: BoardView = shell.board_view
	var text: String = board.order_label.text
	if not text.begins_with("Magistrate Hortense Mossop\n") or not text.contains("Bloom x1") or not text.contains("Reward 4 Bronze"):
		failures.append("requester: the order must name its character and the request (%s)." % text)
	if text.contains("Visitor"):
		failures.append("requester: the placeholder role must not show when a character is named.")
	if board._requester_name({"requester_role": "Courier", "requester_character_id": ""}) != "Courier":
		failures.append("requester: without a character the role must be shown.")
	if board._requester_name({"requester_role": "Courier", "requester_character_id": "nobody"}) != "Courier":
		failures.append("requester: an unknown character must fall back to the role.")
	shell.free()


func _test_crate_and_new_item_cells(failures: Array[String]) -> void:
	var shell: GameShell = SHELL_FX.ready_shell("world_cells", failures)
	var board: BoardView = shell.board_view
	var crate: Vector2i = SHELL_FX.cell_with(shell.session, "outbound_crate")
	if crate == Vector2i(-1, -1):
		failures.append("crate cell: a new world board must hold the outbound crate.")
		shell.free()
		return
	var cells: Array = board.get("_cell_buttons")
	var crate_cell: Button = cells[crate.y * board.board.width + crate.x]
	var fill: StyleBoxFlat = crate_cell.get_theme_stylebox("normal") as StyleBoxFlat
	var crate_has_art: bool = ItemArtScript.item_texture("outbound_crate") != null
	if crate_has_art:
		if crate_cell.icon == null or not crate_cell.text.is_empty():
			failures.append("crate cell: an approved crate sprite must be shown.")
	elif crate_cell.icon != null or crate_cell.text != "Crate" or crate_cell.tooltip_text != "Crate":
		failures.append("crate cell: with no approved art the cell must read Crate (%s)." % crate_cell.text)
	if fill.border_color != board.CRATE_BORDER_COLOR or fill.border_width_left < 5:
		failures.append("crate cell: the crate must have a visible teal border.")
	var spot: Vector2i = SHELL_FX.empty_cell(shell)
	SHELL_FX.put_item(shell, "lanternshroom_cap", spot)
	var lantern: Button = cells[spot.y * board.board.width + spot.x]
	if lantern.icon == null or not lantern.text.is_empty():
		failures.append("new items: an approved Lanternshroom sprite must be shown instead of text.")
	var artless: String = ""
	for definition: Dictionary in shell.content.items.get_all_definitions():
		if ItemArtScript.item_texture(str(definition["id"])) == null and not shell.content.items.is_crate(str(definition["id"])):
			artless = str(definition["id"])
			break
	if not artless.is_empty():
		var plain: Vector2i = SHELL_FX.empty_cell(shell)
		SHELL_FX.put_item(shell, artless, plain)
		var plain_cell: Button = cells[plain.y * board.board.width + plain.x]
		if plain_cell.icon != null or plain_cell.text.is_empty():
			failures.append("new items: an item without art must show a readable name (%s)." % artless)
	# Names that would overflow a 96 px cell at the normal size shrink to fit instead of clipping.
	var probe: Button = cells[0]
	for word: String in ["Garland", "Pinhead", "Lantern", "Seed"]:
		probe.text = word
		board._fit_cell_font(probe)
		var font: Font = probe.get_theme_font("font")
		var scale: float = (font as FontVariation).variation_transform.x.x
		var width: float = font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, probe.get_theme_font_size("font_size")).x * scale
		if width > 94.0 or probe.get_theme_font_size("font_size") < 36:
			failures.append("new items: '%s' must fit its 96 px cell at a readable size (%.0f px at %d)." % [word, width, probe.get_theme_font_size("font_size")])
	probe.text = "Seed"
	board._fit_cell_font(probe)
	if probe.get_theme_font_size("font_size") != 42:
		failures.append("new items: a short name must keep the normal 42 px size.")
	shell.free()


func _test_dropping_on_the_crate_reports_sent_full_and_unfinished(failures: Array[String]) -> void:
	var shell: GameShell = SHELL_FX.ready_shell("world_crate_drop", failures)
	var board: BoardView = shell.board_view
	var session: GameSession = shell.session
	var crate: Vector2i = SHELL_FX.cell_with(session, "outbound_crate")
	var bloom_cell: Vector2i = SHELL_FX.empty_cell(shell)
	SHELL_FX.put_item(shell, "moonflower_bloom", bloom_cell)
	SHELL_FX.drag(shell, "mouse", bloom_cell, crate)
	SHELL_FX.settle(shell)
	var tray: Array = session.world_data()["nursery_tray"]["slots"]
	if tray.size() != 1 or str(tray[0]["item_id"]) != "moonflower_bloom":
		failures.append("crate drop: a finished bloom dropped on the crate must reach the tray (%s)." % str(tray))
	if not board.feedback_label.text.begins_with("SENT"):
		failures.append("crate drop: the feedback must say SENT (%s)." % board.feedback_label.text)
	if board.feedback.last_kind != "sent" or SHELL_FX.cell_with(session, "moonflower_bloom") != Vector2i(-1, -1):
		failures.append("crate drop: the bloom must leave the board.")
	var seed_cell: Vector2i = SHELL_FX.empty_cell(shell)
	SHELL_FX.put_item(shell, "moonflower_seed", seed_cell)
	SHELL_FX.drag(shell, "mouse", seed_cell, crate)
	if not board.feedback_label.text.contains("Keep merging") or (session.world_data()["nursery_tray"]["slots"] as Array).size() != 1:
		failures.append("crate drop: an unfinished item must be refused with advice (%s)." % board.feedback_label.text)
	var world: WorldState = session.get("_world") as WorldState
	for _index: int in range(3):
		world.tray().add_item("moonflower_bloom", "verdant_hollow")
	var second: Vector2i = SHELL_FX.empty_cell(shell)
	SHELL_FX.put_item(shell, "moonflower_bloom", second)
	SHELL_FX.drag(shell, "mouse", second, crate)
	if not board.feedback_label.text.begins_with("TRAY FULL") or SHELL_FX.cell_with(session, "moonflower_bloom") == Vector2i(-1, -1):
		failures.append("crate drop: a full tray must say TRAY FULL and keep the item (%s)." % board.feedback_label.text)
	shell.free()


func _test_world_layout_fits_the_design_space(failures: Array[String]) -> void:
	var layout: BoardLayout = BoardLayout.new()
	var bounds: Rect2 = Rect2(Vector2.ZERO, BoardLayout.DESIGN_SIZE)
	for rows: int in range(3, 8):
		var geometry: Dictionary = layout.calculate(BoardLayout.DESIGN_SIZE, 5, rows, true)
		var names: Array[String] = ["marks", "nav", "status", "goal", "order", "grid", "discard", "fulfill", "feedback"]
		for index: int in range(names.size()):
			var rect: Rect2 = geometry[names[index]]
			if not bounds.encloses(rect):
				failures.append("world layout %d rows: %s leaves the design space." % [rows, names[index]])
			for other_index: int in range(index + 1, names.size()):
				if rect.intersects(geometry[names[other_index]]):
					failures.append("world layout %d rows: %s overlaps %s." % [rows, names[index], names[other_index]])
		if (geometry["nav"] as Rect2).size.y < 96.0 or (geometry["discard"] as Rect2).size.y < 96.0:
			failures.append("world layout %d rows: buttons must be at least 96 design px tall." % rows)
		if rows <= 6 and float(geometry["cell_size"]) < 96.0:
			failures.append("world layout %d rows: cells must stay 96 design px." % rows)
		if float(geometry["cell_size"]) < 80.0:
			failures.append("world layout %d rows: cells shrank below 80 design px." % rows)
	var plain: Dictionary = layout.calculate(BoardLayout.DESIGN_SIZE, 5, 6)
	if plain.has("nav") or (plain["grid"] as Rect2).position.y != 380.0:
		failures.append("world layout: the standalone layout must not change.")


func _test_standalone_board_has_no_world_layer(failures: Array[String]) -> void:
	var board: BoardView = BOARD_SCENE.instantiate() as BoardView
	board.save_storage = FIXTURES.create_isolated_storage("world_standalone")
	(Engine.get_main_loop() as SceneTree).root.add_child(board)
	for _attempt: int in range(500):
		board.call("_process", 0.0)
		if board.session.state == "ready":
			break
		OS.delay_msec(1)
	if board.nav_row != null or board.world_backdrop != null or board.session.has_world_content():
		failures.append("standalone: the board must have no world layer without attach_world_content.")
	if not board.order_label.text.begins_with("Visitor:") or SHELL_FX.cell_with(board.session, "outbound_crate") != Vector2i(-1, -1):
		failures.append("standalone: the board must keep its plain order text and have no crate (%s)." % board.order_label.text)
	board.attach_world_content(_content())
	if board.nav_row == null or not board.session.has_world_content():
		failures.append("standalone: attach_world_content must switch the world layer on afterwards.")
	board.free()


func _content() -> ContentRegistry:
	var content: ContentRegistry = ContentRegistry.new()
	content.load_from_file()
	return content
