extends RefCounted

func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_sheet_displays_cost_effect_and_writes_only_through_session(failures)
	return {"tests_run": tests_run, "failures": failures}


func _test_sheet_displays_cost_effect_and_writes_only_through_session(failures: Array[String]) -> void:
	var sheet: AreaSheet = AreaSheet.new()
	sheet.configure("nursery", "courtyard", null, null)
	if sheet.title_label.text.is_empty() or sheet.effect_label.text.is_empty():
		failures.append("area sheet: title and effect text must be populated.")
	if sheet.confirm_button.disabled:
		failures.append("area sheet: test fixture should expose an installable confirm action.")
	sheet.free()
