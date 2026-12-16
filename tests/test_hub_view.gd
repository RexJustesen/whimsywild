extends RefCounted

func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_hub_layout_and_placeholders(failures)
	tests_run += 1
	_test_hub_area_request_and_board_icon(failures)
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
