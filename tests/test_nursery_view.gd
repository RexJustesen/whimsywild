extends RefCounted

const WORLD_FX: Script = preload("res://tests/support/world_fixtures.gd")
const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")
const ItemArtScript = preload("res://scripts/ui/item_art.gd")
const NEGLECTED_ASSET_ID: String = "environment_nursery_neglected"


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_header_stage_art_and_upgrade_list(failures)
	tests_run += 1
	_test_art_is_loaded_while_shown_and_released_when_hidden(failures)
	tests_run += 1
	_test_stage_without_approved_art_falls_back_to_stage_zero(failures)
	tests_run += 1
	_test_installing_an_upgrade_spends_marks_and_offers_its_scene(failures)
	tests_run += 1
	_test_order_tray_shows_sent_items(failures)
	tests_run += 1
	_test_buttons_route_to_the_shell(failures)
	ItemArtScript.release_background()
	FIXTURES.cleanup_created_storages()
	return {"tests_run": tests_run, "failures": failures}


func _open_view(label: String, failures: Array[String]) -> Dictionary:
	var context: Dictionary = WORLD_FX.ready_context(label, failures)
	if context.is_empty():
		return {}
	var view: NurseryView = NurseryView.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(view)
	view.set_anchors_preset(Control.PRESET_TOP_LEFT)
	view.size = Vector2(720, 1280)
	view.setup(context["session"], context["content"])
	view.visible = true
	context["view"] = view
	return context


func _complete_scene(session: GameSession, scene_id: String) -> void:
	var story: StoryState = session.get("_story") as StoryState
	var data: Dictionary = story.to_data()
	(data["completed_scene_ids"] as Array).append(scene_id)
	story.load_data(data)


func _test_header_stage_art_and_upgrade_list(failures: Array[String]) -> void:
	var context: Dictionary = _open_view("nursery_header", failures)
	if context.is_empty():
		return
	var view: NurseryView = context["view"]
	var session: GameSession = context["session"]
	var content: ContentRegistry = context["content"]
	WORLD_FX.drain(session)
	(session.get("_economy") as EconomyState).grant("bronze_marks", 7)
	(session.get("_economy") as EconomyState).grant("gold_marks", 2)
	view.refresh()
	var counts: Array[String] = []
	for currency_id: String in EconomyState.KNOWN_CURRENCIES:
		counts.append((view.marks_bar.count_labels[currency_id] as Label).text)
	if counts != ["7", "0", "2"]:
		failures.append("nursery: the Marks header must show the session's balances (%s)." % str(counts))
	if view.restored_label.text != "Restored 0/%d" % NurseryState.MAX_STAGE:
		failures.append("nursery: the restoration stage must be shown (%s)." % view.restored_label.text)
	if view._backdrop.get_node_or_null("Picture") == null:
		failures.append("nursery: the approved stage 0 picture must be the backdrop.")
	var ids: Array[String] = content.nursery.upgrade_ids()
	if ids.size() != 17 or view.upgrade_list.get_child_count() != 17:
		failures.append("nursery: all authored upgrades must be listed (%d)." % view.upgrade_list.get_child_count())
	for index: int in range(ids.size()):
		var row: Node = view.upgrade_list.get_child(index)
		var definition: Dictionary = content.nursery.get_definition(ids[index])
		var check: Dictionary = session.can_install_upgrade(ids[index])
		if (row.get_node("Name") as Label).text != str(definition["display_name"]):
			failures.append("nursery: row %d must name %s." % [index, ids[index]])
		var reason: String = (row.get_node("Reason") as Label).text
		if reason != str(check["reason"]) or bool(check["ok"]) or reason.is_empty():
			failures.append("nursery: %s must show the engine's reason (%s vs %s)." % [ids[index], reason, str(check["reason"])])
		var button: Button = view.upgrade_buttons[ids[index]]
		if not button.disabled or button.text != "Locked":
			failures.append("nursery: %s must be locked at the start." % ids[index])
		var cost_icons: int = 0
		for child: Node in row.get_node("Cost").get_children():
			if child is TextureRect:
				cost_icons += 1
		var priced: int = 0
		for currency_id: String in EconomyState.KNOWN_CURRENCIES:
			if int(definition["mark_requirements"].get(currency_id, 0)) > 0:
				priced += 1
		if cost_icons != priced:
			failures.append("nursery: %s must show one Marks icon per priced tier (%d vs %d)." % [ids[index], cost_icons, priced])
	view.free()


func _test_art_is_loaded_while_shown_and_released_when_hidden(failures: Array[String]) -> void:
	ItemArtScript.release_background()
	var context: Dictionary = _open_view("nursery_art", failures)
	if context.is_empty():
		return
	var view: NurseryView = context["view"]
	if ",".join(ItemArtScript.loaded_backgrounds()) != NEGLECTED_ASSET_ID:
		failures.append("nursery art: only the stage 0 image may be loaded while shown (%s)." % str(ItemArtScript.loaded_backgrounds()))
	view.visible = false
	if not ItemArtScript.loaded_backgrounds().is_empty() or view._backdrop.get_node_or_null("Picture") != null:
		failures.append("nursery art: the image must be released when the nursery is hidden.")
	view.visible = true
	if ",".join(ItemArtScript.loaded_backgrounds()) != NEGLECTED_ASSET_ID:
		failures.append("nursery art: the image must load again when the nursery is shown.")
	view.free()
	ItemArtScript.release_background()


func _test_stage_without_approved_art_falls_back_to_stage_zero(failures: Array[String]) -> void:
	var context: Dictionary = _open_view("nursery_stage_fallback", failures)
	if context.is_empty():
		return
	var view: NurseryView = context["view"]
	var session: GameSession = context["session"]
	var nursery: NurseryState = session.get("_nursery") as NurseryState
	var data: Dictionary = nursery.to_data()
	data["nursery_stage"] = 3
	nursery.load_data(data)
	view.refresh()
	if view.restored_label.text != "Restored 3/%d" % NurseryState.MAX_STAGE:
		failures.append("nursery stage: the stage text must follow the session (%s)." % view.restored_label.text)
	if view._backdrop.get_node_or_null("Picture") == null or ",".join(ItemArtScript.loaded_backgrounds()) != NEGLECTED_ASSET_ID:
		failures.append("nursery stage: a stage with no approved image must show the stage 0 image (%s)." % str(ItemArtScript.loaded_backgrounds()))
	view.free()
	ItemArtScript.release_background()


func _test_installing_an_upgrade_spends_marks_and_offers_its_scene(failures: Array[String]) -> void:
	var context: Dictionary = _open_view("nursery_install", failures)
	if context.is_empty():
		return
	var view: NurseryView = context["view"]
	var session: GameSession = context["session"]
	_complete_scene(session, "nursery_order_06")
	(session.get("_economy") as EconomyState).grant("bronze_marks", 6)
	view.refresh()
	var button: Button = view.upgrade_buttons["clear_the_courtyard"]
	if button.disabled or button.text != "Install" or (view.upgrade_list.get_child(0).get_node("Reason") as Label).text != "Ready to install":
		failures.append("nursery install: an affordable, unlocked upgrade must offer Install.")
	var offered: Array[String] = []
	view.scene_requested.connect(func(scene_id: String) -> void: offered.append(scene_id))
	button.pressed.emit()
	WORLD_FX.drain(session)
	if session.balance("bronze_marks") != 2:
		failures.append("nursery install: installing must spend exactly the upgrade's Marks (%d left)." % session.balance("bronze_marks"))
	if not session.nursery_data()["installed_upgrade_ids"].has("clear_the_courtyard") or int(session.nursery_data()["nursery_stage"]) != 1:
		failures.append("nursery install: the session must record the upgrade and the new stage.")
	if not view.message_label.text.begins_with("UPGRADE INSTALLED") or not view.message_panel.visible:
		failures.append("nursery install: the install must give visible feedback (%s)." % view.message_label.text)
	var row: Node = view.upgrade_list.get_child(0)
	if (row.get_node("Reason") as Label).text != "Installed" or not view.upgrade_buttons["clear_the_courtyard"].disabled:
		failures.append("nursery install: the row must read Installed afterwards.")
	if view.restored_label.text != "Restored 1/%d" % NurseryState.MAX_STAGE:
		failures.append("nursery install: the restoration stage must update.")
	var greenhouse: Dictionary = session.can_install_upgrade("mend_the_greenhouse")
	if (view.upgrade_list.get_child(1).get_node("Reason") as Label).text != str(greenhouse["reason"]) or bool(greenhouse["ok"]):
		failures.append("nursery install: the next upgrade must show why it is short of Marks (%s)." % str(greenhouse["reason"]))
	if not view.offer_panel.visible or view.upgrades_page.visible:
		failures.append("nursery install: an upgrade with a scene must offer to start it.")
	view.offer_watch_button.pressed.emit()
	if offered != ["nursery_upgrade_01"] or view.offer_panel.visible:
		failures.append("nursery install: Watch now must request the upgrade's scene (%s)." % str(offered))
	var again: Dictionary = view.install("clear_the_courtyard")
	if again.get("status") != "rejected" or view.message_label.text.is_empty():
		failures.append("nursery install: installing twice must be refused with a message.")
	view.show_story_offer("nursery_upgrade_01", "Later test")
	view.offer_later_button.pressed.emit()
	if view.offer_panel.visible or offered.size() != 1:
		failures.append("nursery install: Later must dismiss the offer without starting the scene.")
	view.free()


func _test_order_tray_shows_sent_items(failures: Array[String]) -> void:
	var context: Dictionary = _open_view("nursery_tray", failures)
	if context.is_empty():
		return
	var view: NurseryView = context["view"]
	var session: GameSession = context["session"]
	if view.tray_slots.size() != 4 or view.tray_title.text != "Order tray  0/4":
		failures.append("nursery tray: it must show four slots and an empty count (%s)." % view.tray_title.text)
	var tray: NurseryTrayState = (session.get("_world") as WorldState).tray()
	tray.add_item("moonflower_bloom", "verdant_hollow")
	tray.add_item("whistlevine_tendril", "verdant_hollow")
	view.refresh()
	var first: Panel = view.tray_slots[0]
	var second: Panel = view.tray_slots[1]
	var empty: Panel = view.tray_slots[2]
	if (first.get_node("Picture") as TextureRect).texture == null or (first.get_node("Caption") as Label).text != "Bloom":
		failures.append("nursery tray: a sent bloom must show its sprite and a name.")
	var expected_art: Texture2D = ItemArtScript.item_texture("whistlevine_tendril")
	if (second.get_node("Picture") as TextureRect).texture != expected_art or (second.get_node("Caption") as Label).text != "Tendril":
		failures.append("nursery tray: a slot must show the item's approved sprite when it has one, and always its name.")
	if (empty.get_node("Caption") as Label).text != "Empty" or (empty.get_node("Picture") as TextureRect).texture != null:
		failures.append("nursery tray: an unused slot must read Empty.")
	if view.tray_title.text != "Order tray  2/4" or not first.tooltip_text.contains("Verdant Hollow"):
		failures.append("nursery tray: the count and the origin dimension must be shown (%s | %s)." % [view.tray_title.text, first.tooltip_text])
	view.free()


func _test_buttons_route_to_the_shell(failures: Array[String]) -> void:
	var context: Dictionary = _open_view("nursery_buttons", failures)
	if context.is_empty():
		return
	var view: NurseryView = context["view"]
	var events: Array[String] = []
	view.gateway_requested.connect(func() -> void: events.append("gateway"))
	view.board_requested.connect(func() -> void: events.append("board"))
	view.scene_requested.connect(func(scene_id: String) -> void: events.append("scene:" + scene_id))
	view.gateway_button.pressed.emit()
	view.back_button.pressed.emit()
	view.upgrades_button.pressed.emit()
	if not view.upgrades_page.visible:
		failures.append("nursery buttons: Upgrades must open the upgrade list.")
	view.upgrade_close_button.pressed.emit()
	if view.upgrades_page.visible:
		failures.append("nursery buttons: Close must hide the upgrade list.")
	if view.story_button.visible:
		failures.append("nursery buttons: the story button must stay hidden with nothing to continue.")
	view.offered_scene_id = "nursery_opening_01"
	view.refresh()
	view.story_button.pressed.emit()
	if events != ["gateway", "board", "scene:nursery_opening_01"] or not view.story_button.visible:
		failures.append("nursery buttons: unexpected events %s." % str(events))
	view.free()
