extends RefCounted

const WORLD_FX: Script = preload("res://tests/support/world_fixtures.gd")
const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")
const ItemArtScript = preload("res://scripts/ui/item_art.gd")
const VERDANT_ASSET_ID: String = "environment_verdant_hollow_background"


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_every_dimension_is_listed_with_its_state_and_colour(failures)
	tests_run += 1
	_test_locked_cards_show_requirements_and_marks_needed(failures)
	tests_run += 1
	_test_only_the_current_dimensions_art_is_loaded(failures)
	tests_run += 1
	_test_travel_switches_unlocked_dimensions_and_refuses_locked_ones(failures)
	ItemArtScript.release_background()
	FIXTURES.cleanup_created_storages()
	return {"tests_run": tests_run, "failures": failures}


func _open_view(label: String, failures: Array[String]) -> Dictionary:
	var context: Dictionary = WORLD_FX.ready_context(label, failures)
	if context.is_empty():
		return {}
	var view: DimensionView = DimensionView.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(view)
	view.set_anchors_preset(Control.PRESET_TOP_LEFT)
	view.size = Vector2(720, 1280)
	view.setup(context["session"], context["content"])
	view.visible = true
	context["view"] = view
	return context


func _test_every_dimension_is_listed_with_its_state_and_colour(failures: Array[String]) -> void:
	var context: Dictionary = _open_view("dimension_list", failures)
	if context.is_empty():
		return
	var view: DimensionView = context["view"]
	var session: GameSession = context["session"]
	var content: ContentRegistry = context["content"]
	var ids: Array[String] = content.dimensions.dimension_ids()
	if ids.size() != 6 or view.card_list.get_child_count() != 7:
		failures.append("gateway list: the Nursery plus six dimensions must be listed (%d)." % view.card_list.get_child_count())
	var nursery_card: Node = view.card_list.get_child(0)
	if (nursery_card.get_node("Name") as Label).text != "The Nursery":
		failures.append("gateway list: the Nursery hub card must be listed first.")
	for index: int in range(ids.size()):
		var definition: Dictionary = content.dimensions.get_definition(ids[index])
		var card: Node = view.card_list.get_child(index + 1)
		if (card.get_node("Name") as Label).text != str(definition["display_name"]):
			failures.append("gateway list: card %d must be %s." % [index, ids[index]])
		var swatch_fill: Color = ((card.get_node("Swatch") as Panel).get_theme_stylebox("panel") as StyleBoxFlat).bg_color
		if swatch_fill != Color(str(definition["palette"][0])):
			failures.append("gateway list: %s must use its first palette colour." % ids[index])
		var status: Dictionary = session.dimension_unlock_status(ids[index])
		var button: Button = view.travel_buttons[ids[index]]
		var state: String = (card.get_node("State") as Label).text
		if ids[index] == session.active_dimension_id():
			if state != "You are here" or button.text != "Here" or not button.disabled:
				failures.append("gateway list: the current dimension must read You are here / Here.")
		elif bool(status["unlocked"]):
			if state != "Unlocked" or button.text != "Travel" or button.disabled:
				failures.append("gateway list: %s must offer Travel." % ids[index])
		elif state != "Locked" or button.text != "Locked" or not button.disabled:
			failures.append("gateway list: %s must read Locked." % ids[index])
		if bool(status["unlocked"]) and (card.get_node("Detail") as Label).text != str(definition["subtitle"]):
			failures.append("gateway list: %s must show its subtitle." % ids[index])
	view.free()


func _test_locked_cards_show_requirements_and_marks_needed(failures: Array[String]) -> void:
	var context: Dictionary = _open_view("dimension_locked", failures)
	if context.is_empty():
		return
	var view: DimensionView = context["view"]
	var session: GameSession = context["session"]
	var content: ContentRegistry = context["content"]
	var checked: int = 0
	for dimension_id: String in content.dimensions.dimension_ids():
		var status: Dictionary = session.dimension_unlock_status(dimension_id)
		if bool(status["unlocked"]):
			continue
		checked += 1
		var card: Node = view.cards[dimension_id]
		var detail: String = (card.get_node("Detail") as Label).text
		var missing: Array = status["missing"]
		if missing.is_empty():
			continue
		if missing.is_empty() or detail != "\n".join(PackedStringArray(missing)):
			failures.append("gateway locked: %s must show the engine's requirement lines (%s)." % [dimension_id, detail])
		if not detail.contains("Needs"):
			failures.append("gateway locked: %s requirements must be plain text (%s)." % [dimension_id, detail])
		if card.get_node_or_null("MarksNeeded") == null:
			failures.append("gateway locked: %s must show the Marks its upgrade needs." % dimension_id)
	if checked != 6:
		failures.append("gateway locked: Verdant plus five later dimensions start locked (%d)." % checked)
	var cloudmere: Node = view.cards["cloudmere_isles"]
	var needed_icons: int = 0
	var needed_amounts: Array[String] = []
	for child: Node in cloudmere.get_node("MarksNeeded").get_children():
		if child is TextureRect:
			needed_icons += 1
		elif child is Label and (child as Label).text.begins_with("x"):
			needed_amounts.append((child as Label).text)
	if needed_icons != 1 or needed_amounts != ["x3"]:
		failures.append("gateway locked: Cloudmere needs silver x3 for the Wayroot Heart (%d icons, %s)." % [needed_icons, str(needed_amounts)])
	# Once the upgrade is installed the Marks line goes away and only the remaining need is listed.
	var nursery: NurseryState = session.get("_nursery") as NurseryState
	var data: Dictionary = nursery.to_data()
	(data["installed_upgrade_ids"] as Array).append("wake_the_wayroot_heart")
	(data["completed_upgrade_ids"] as Array).append("wake_the_wayroot_heart")
	nursery.load_data(data)
	view.refresh()
	if view.cards["cloudmere_isles"].get_node_or_null("MarksNeeded") != null:
		failures.append("gateway locked: an installed upgrade must no longer ask for Marks.")
	var detail: String = (view.cards["cloudmere_isles"].get_node("Detail") as Label).text
	if detail.contains("Wake the Wayroot Heart") or not detail.contains("Needs"):
		failures.append("gateway locked: only the remaining requirement may be listed (%s)." % detail)
	view.free()


func _test_only_the_current_dimensions_art_is_loaded(failures: Array[String]) -> void:
	ItemArtScript.release_background()
	var context: Dictionary = _open_view("dimension_art", failures)
	if context.is_empty():
		return
	var view: DimensionView = context["view"]
	var session: GameSession = context["session"]
	if ",".join(ItemArtScript.loaded_backgrounds()) != "environment_nursery_neglected":
		failures.append("gateway art: only the Nursery image may be loaded (%s)." % str(ItemArtScript.loaded_backgrounds()))
	if view.cards["nursery"].get_node("Swatch").get_node_or_null("Thumbnail") == null:
		failures.append("gateway art: the Nursery card must show its thumbnail.")
	for dimension_id: String in view.cards:
		if dimension_id != "nursery" and view.cards[dimension_id].get_node("Swatch").get_node_or_null("Thumbnail") != null:
			failures.append("gateway art: %s is not the current dimension and must use a plain colour." % dimension_id)
	view.visible = false
	if not ItemArtScript.loaded_backgrounds().is_empty():
		failures.append("gateway art: hiding the gateway must release its image.")
	(session.get("_world") as WorldState).unlock_dimension("cloudmere_isles")
	session.switch_dimension("cloudmere_isles")
	view.visible = true
	if ItemArtScript.loaded_backgrounds().has(VERDANT_ASSET_ID):
		failures.append("gateway art: a dimension the player left must not stay loaded.")
	view.free()
	ItemArtScript.release_background()


func _test_travel_switches_unlocked_dimensions_and_refuses_locked_ones(failures: Array[String]) -> void:
	var context: Dictionary = _open_view("dimension_travel", failures)
	if context.is_empty():
		return
	var view: DimensionView = context["view"]
	var session: GameSession = context["session"]
	var chosen: Array[String] = []
	view.dimension_chosen.connect(func(dimension_id: String) -> void: chosen.append(dimension_id))
	var locked: Dictionary = view.travel_to("emberwild")
	if locked.get("status") != "locked" or not chosen.is_empty() or session.active_dimension_id() != "nursery":
		failures.append("gateway travel: a locked dimension must be refused without travelling (%s)." % str(locked.get("status")))
	if view.message_label.text.is_empty() or not view.message_panel.visible:
		failures.append("gateway travel: a refusal must be explained on screen.")
	(session.get("_world") as WorldState).unlock_dimension("cloudmere_isles")
	(session.get("_world") as WorldState).unlock_dimension("verdant_hollow")
	view.refresh()
	var button: Button = view.travel_buttons["cloudmere_isles"]
	if button.disabled or button.text != "Travel":
		failures.append("gateway travel: an unlocked dimension must offer Travel.")
	session.activate_generator()
	WORLD_FX.drain(session)
	var before: Dictionary = session.board_data()
	button.pressed.emit()
	WORLD_FX.drain(session)
	if session.active_dimension_id() != "cloudmere_isles" or chosen != ["cloudmere_isles"]:
		failures.append("gateway travel: pressing Travel must switch the session and report the choice (%s)." % str(chosen))
	if session.board_data() == before:
		failures.append("gateway travel: the new dimension must have its own board.")
	if view.message_panel.visible:
		failures.append("gateway travel: a successful trip must clear any old refusal.")
	var cloudmere_board: Dictionary = session.board_data()
	view.travel_to("nursery")
	WORLD_FX.drain(session)
	if session.board_data() != before or session.world_data()["dimensions"]["cloudmere_isles"]["board"] != cloudmere_board:
		failures.append("gateway travel: both boards must be kept exactly as left.")
	view.free()
