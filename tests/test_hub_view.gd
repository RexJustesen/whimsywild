extends RefCounted

const FX: Script = preload("res://tests/support/world_fixtures.gd")

func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_hub_layout_and_placeholders(failures)
	tests_run += 1
	_test_hub_area_request_and_board_icon(failures)
	tests_run += 1
	_test_authored_upgrade_states(failures)
	FX.FIXTURES.cleanup_created_storages()
	return {"tests_run": tests_run, "failures": failures}


func _test_hub_layout_and_placeholders(failures: Array[String]) -> void:
	var hub: HubView = HubView.new()
	hub.setup(null, null)
	hub.size = Vector2(360, 640)
	if hub.area_buttons.size() < 1:
		failures.append("hub view: a Nursery layout must expose authored area controls.")
	for area_id: String in hub.area_buttons:
		var button: Button = hub.area_buttons[area_id]
		if button.size.x < 96.0 or button.size.y < 96.0:
			failures.append("hub view: area '%s' is smaller than the 96px touch target." % area_id)
	hub.free()


func _test_authored_upgrade_states(failures: Array[String]) -> void:
	var errors: Array[String] = []
	var context: Dictionary = FX.ready_context("hub_visual_states", errors)
	if not context.is_empty():
		var session: GameSession = context["session"]
		var content: ContentRegistry = context["content"]
		var nursery: NurseryState = session.get("_nursery") as NurseryState
		var hub: HubView = HubView.new()
		hub.setup(session, content)
		var definitions: Array[Dictionary] = content.nursery.get_all_definitions()
		var checked: int = 0
		for upgrade: Dictionary in definitions:
			if str(upgrade.get("hub_id", "")) != "nursery":
				continue
			var earlier: Array[String] = []
			for other: Dictionary in definitions:
				if other.get("feature_id") == upgrade["feature_id"] \
						and int(other.get("feature_level", 0)) < int(upgrade["feature_level"]):
					earlier.append(str(other["id"]))
			var data: Dictionary = nursery.to_data()
			data["installed_upgrade_ids"] = earlier.duplicate()
			data["completed_upgrade_ids"] = earlier.duplicate()
			if not nursery.load_data(data):
				errors.append("could not stage " + str(upgrade["id"]))
				continue
			var before: Dictionary = _area_states(session)
			(data["installed_upgrade_ids"] as Array).append(upgrade["id"])
			(data["completed_upgrade_ids"] as Array).append(upgrade["id"])
			nursery.load_data(data)
			var after: Dictionary = _area_states(session)
			var area_id: String = str(upgrade["area_id"])
			for id: String in before:
				if id == area_id:
					if before[id] == after[id] or after[id] != upgrade["piece_state_id"]:
						errors.append("%s did not change its assigned state" % upgrade["id"])
				elif before[id] != after[id]:
					errors.append("%s changed an unrelated area" % upgrade["id"])
			hub.refresh()
			var state_label: Label = hub.area_buttons[area_id].get_node_or_null("StateLabel")
			var state_text_visible: bool = state_label != null and state_label.text == str(after[area_id]).capitalize()
			var approved_piece_visible: bool = hub.area_buttons[area_id].get_child_count() > 0
			if not state_text_visible and not approved_piece_visible:
				errors.append("%s placeholder does not identify its state" % upgrade["id"])
			checked += 1
		if checked == 0:
			errors.append("no authored hub upgrades were tested")
		hub.free()
		session.finish_writer()
	if not errors.is_empty():
		failures.append("hub upgrade state matrix: " + "; ".join(errors))


func _area_states(session: GameSession) -> Dictionary:
	var states: Dictionary = {}
	for area: Dictionary in session.hub_view("nursery")["areas"]:
		states[str(area["id"])] = str(area["state"])
	return states


func _test_hub_area_request_and_board_icon(failures: Array[String]) -> void:
	var hub: HubView = HubView.new()
	hub.setup(null, null)
	var requests: Array[String] = []
	hub.area_requested.connect(func(hub_id: String, area_id: String) -> void:
		requests.append(hub_id + ":" + area_id)
	)
	for area_id: String in hub.area_buttons:
		hub.area_buttons[area_id].pressed.emit()
		break
	if requests.is_empty():
		failures.append("hub view: tapping an area must emit hub_id and area_id.")
	var rect: Rect2 = hub.board_icon_rect
	if rect.size.x < 96.0 or rect.size.y < 96.0 \
			or rect.position.x < 360.0 or rect.position.y < 640.0:
		failures.append("hub view: the board icon must be 96px or larger in the bottom-right quadrant.")
	hub.free()
