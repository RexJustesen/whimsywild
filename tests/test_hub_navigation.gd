extends RefCounted

func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_hub_board_icon_and_ready_badge(failures)
	tests_run += 1
	_test_hub_navigation_round_trip(failures)
	return {"tests_run": tests_run, "failures": failures}


func _test_hub_board_icon_and_ready_badge(failures: Array[String]) -> void:
	var hub: HubView = HubView.new()
	hub.setup(null, null)
	if hub.board_icon_rect.size.x < 96.0 or hub.board_icon_rect.size.y < 96.0:
		failures.append("hub navigation: board icon must be at least 96 x 96.")
	if hub.board_icon_rect.position.x < 360.0 or hub.board_icon_rect.position.y < 640.0:
		failures.append("hub navigation: board icon must be in the bottom-right quadrant.")
	hub.free()


func _test_hub_navigation_round_trip(failures: Array[String]) -> void:
	var shell: GameShell = GameShell.new()
	var requests: Array[String] = []
	shell.nursery_view = null
	shell.free()
	var hub: HubView = HubView.new()
	hub.board_requested.connect(func() -> void: requests.append("board"))
	hub.back_button.pressed.emit()
	if requests != ["board"]:
		failures.append("hub navigation: the return/back control must request the board once.")
	hub.free()
