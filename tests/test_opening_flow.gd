extends RefCounted

const SHELL_FX: Script = preload("res://tests/support/shell_fixtures.gd")
const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")


func run() -> Dictionary:
	var failures: Array[String] = []
	var errors: Array[String] = []
	var shell: GameShell = SHELL_FX.ready_shell("opening_flow", errors)
	if shell == null:
		failures.append_array(errors)
	else:
		shell._process(0.0)
		var shown: Array[String] = SHELL_FX.play_dialogue(shell)
		if shown != ["nursery_opening_01", "nursery_arrival_02"]:
			failures.append("opening flow: expected exactly two scenes, got %s." % str(shown))
		if shell.current_screen != GameShell.Screen.NURSERY \
				or not shell.nursery_view.visible \
				or shell.session.hub_view("nursery")["current_goal_id"].is_empty():
			failures.append("opening flow: the hub did not open with a highlighted first goal.")
		shell.free()
	FIXTURES.cleanup_created_storages()
	return {"tests_run": 1, "failures": failures}
