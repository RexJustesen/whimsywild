extends RefCounted

const DIALOGS_PATH: String = "res://scripts/ui/recovery_dialogs.gd"


func run() -> Dictionary:
	var failures: Array[String] = []
	if not ResourceLoader.exists(DIALOGS_PATH):
		return {"tests_run": 1, "failures": ["recovery dialogs: implementation is missing."]}
	var dialogs: Node = (load(DIALOGS_PATH) as Script).new()
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	tree.root.add_child(dialogs)
	var actions: Array[Dictionary] = []
	dialogs.connect("action_requested", func(action: String, value: String) -> void:
		actions.append({"action": action, "value": value})
	)
	dialogs.call("show_candidates", [
		{"id": "slot_a", "label": "Candidate A", "summary": "1 item"},
		{"id": "slot_b", "label": "Candidate B", "summary": "2 items"}
	], "Metadata is inconsistent.")
	var candidate_text: String = str(dialogs.get("message")).to_lower()
	if (
		not candidate_text.contains("inconsistent")
		or candidate_text.contains("older") or candidate_text.contains("confirmed")
	):
		failures.append("recovery dialogs: candidate descriptions or uncertainty are misleading.")
	var candidate_buttons: Array = dialogs.get("option_buttons")
	if not str(candidate_buttons[0].text).contains("1 item") or not str(candidate_buttons[1].text).contains("2 items"):
		failures.append("recovery dialogs: each choice must display its own state details.")
	if candidate_buttons[0].custom_minimum_size.y < 192 or candidate_buttons[1].custom_minimum_size.y < 192:
		failures.append("recovery dialogs: multiline candidate choices need enough height at the reference scale.")
	var body: Label = dialogs.get("body_label")
	if body.get_theme_font_size("font_size") < 36:
		failures.append("recovery dialogs: recovery text is too small at the reference scale.")
	for button: Button in dialogs.get("option_buttons"):
		if button.custom_minimum_size.y < 96 or button.get_theme_font_size("font_size") < 42:
			failures.append("recovery dialogs: choice targets or labels are too small at the reference scale.")
			break
	dialogs.get("option_buttons")[1].emit_signal("pressed")
	if actions.is_empty() or actions.back() != {"action": "candidate", "value": "slot_b"}:
		failures.append("recovery dialogs: selected candidate was not delivered.")
	dialogs.call("show_save_error", "Disk full.")
	if not str(dialogs.get("message")).contains("may be lost"):
		failures.append("recovery dialogs: save failure did not warn about possible loss.")
	dialogs.get("option_buttons")[0].emit_signal("pressed")
	if actions.back() != {"action": "retry_save", "value": ""}:
		failures.append("recovery dialogs: retry action was not delivered.")
	dialogs.call("show_pending_quit")
	if not str(dialogs.get("message")).contains("may be lost"):
		failures.append("recovery dialogs: pending quit did not warn about possible loss.")
	dialogs.get("option_buttons")[0].emit_signal("pressed")
	if actions.back() != {"action": "wait", "value": ""}:
		failures.append("recovery dialogs: wait action was not delivered.")
	dialogs.free()
	return {"tests_run": 9, "failures": failures}
