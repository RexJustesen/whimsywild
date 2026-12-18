extends RefCounted

const FX: Script = preload("res://tests/support/world_fixtures.gd")


func run() -> Dictionary:
	var failures: Array[String] = []
	_test_requirements(failures)
	_test_install_once(failures)
	_test_save_refusal(failures)
	_test_restored_and_maxed_feature(failures)
	FX.FIXTURES.cleanup_created_storages()
	return {"tests_run": 4, "failures": failures}


func _test_restored_and_maxed_feature(failures: Array[String]) -> void:
	var errors: Array[String] = []
	var context: Dictionary = FX.ready_context("area_restored_effect", errors)
	if not context.is_empty():
		var session: GameSession = context["session"]
		var nursery: NurseryState = session.get("_nursery") as NurseryState
		var data: Dictionary = nursery.to_data()
		data["installed_upgrade_ids"] = ["mend_the_greenhouse"]
		data["completed_upgrade_ids"] = ["mend_the_greenhouse"]
		if not nursery.load_data(data):
			errors.append("could not stage the greenhouse")
		else:
			var sheet: Dictionary = session.area_sheet("nursery", "greenhouse")
			if sheet.get("state") != "restored" \
					or sheet.get("next_upgrade_id") != "restore_the_greenhouse" \
					or not str(sheet.get("effect_text", "")).contains("extra seed"):
				errors.append("restored greenhouse did not show its effect and next level")
			data["installed_upgrade_ids"] = ["grow_the_second_gate", "raise_the_conservatory", "bloom_the_wayroot"]
			data["completed_upgrade_ids"] = data["installed_upgrade_ids"].duplicate()
			nursery.load_data(data)
			# The known late gateway chain is maxed only when no later authored level exists.
			if session.area_sheet("nursery", "seed_storage").get("next_upgrade_id") == "expand_the_seed_storage":
				data["installed_upgrade_ids"] = ["sort_the_seed_storage", "expand_the_seed_storage"]
				data["completed_upgrade_ids"] = data["installed_upgrade_ids"].duplicate()
				nursery.load_data(data)
				var maxed: Dictionary = session.area_sheet("nursery", "seed_storage")
				if not maxed.get("next_upgrade_id").is_empty() or bool(maxed.get("installable", true)):
					errors.append("a maxed storage feature offered another install")
		session.finish_writer()
	if not errors.is_empty():
		failures.append("area sheet feature levels: " + "; ".join(errors))


func _unlock_courtyard(session: GameSession) -> void:
	var story: Dictionary = session.story_data()
	story["completed_scene_ids"] = ["nursery_order_06"]
	(session.get("_story") as StoryState).load_data(story)


func _test_requirements(failures: Array[String]) -> void:
	var errors: Array[String] = []
	var context: Dictionary = FX.ready_context("area_requirements", errors)
	if not context.is_empty():
		var session: GameSession = context["session"]
		var sheet: AreaSheet = AreaSheet.new()
		sheet.configure("nursery", "courtyard", session, context["content"])
		var details: Dictionary = session.area_sheet("nursery", "courtyard")
		if sheet.title_label.text != details["title"] \
				or sheet.effect_label.text != details["effect_text"] \
				or not sheet.cost_label.text.contains("4 Bronze") \
				or not sheet.confirm_button.disabled or not sheet.cost_label.text.contains("Nursery Order 06"):
			errors.append("locked prerequisite not displayed")
		_unlock_courtyard(session)
		(session.get("_economy") as EconomyState).grant("bronze_marks", 3)
		sheet.configure("nursery", "courtyard", session, context["content"])
		if not sheet.confirm_button.disabled or not sheet.cost_label.text.contains("1 more"):
			errors.append("Marks shortfall not displayed")
		sheet.free()
		session.finish_writer()
	if not errors.is_empty():
		failures.append("area sheet requirements: " + "; ".join(errors))


func _test_install_once(failures: Array[String]) -> void:
	var errors: Array[String] = []
	var context: Dictionary = FX.ready_context("area_install", errors)
	if not context.is_empty():
		var session: GameSession = context["session"]
		_unlock_courtyard(session)
		(session.get("_economy") as EconomyState).grant("bronze_marks", 4)
		var hub: HubView = HubView.new()
		(Engine.get_main_loop() as SceneTree).root.add_child(hub)
		hub.setup(session, context["content"])
		hub.area_buttons["courtyard"].pressed.emit()
		hub.area_sheet.confirm_button.pressed.emit()
		if session.pending_count != 1 or session.balance() != 0 \
				or session.nursery_data()["installed_upgrade_ids"] != ["clear_the_courtyard"]:
			errors.append("confirmation did not install exactly once")
		if hub.area_sheet.visible or hub.feedback.last_kind != "installed" \
				or not hub.feedback.last_message.contains("Courtyard"):
			errors.append("successful installation did not close and celebrate the correct area")
		var courtyard: Dictionary = session.hub_view("nursery")["areas"][0]
		if courtyard["id"] != "courtyard" or courtyard["state"] != "restored":
			errors.append("level-one installation did not show the restored state")
		hub.area_buttons["courtyard"].pressed.emit()
		if not hub.area_sheet.confirm_button.disabled \
				or not hub.area_sheet.cost_label.text.contains("No upgrade") \
				or not hub.area_sheet.effect_label.text.contains("courtyard"):
			errors.append("a completed area must explain its effect without suggesting a free upgrade")
		hub.free()
		if not FX.drain(session):
			errors.append("install could not be saved")
		else:
			var reopened: GameSession = FX.reopen(context)
			if reopened == null or reopened.nursery_data() != session.nursery_data():
				errors.append("install did not survive reopening")
		session.finish_writer()
	if not errors.is_empty():
		failures.append("area sheet install: " + "; ".join(errors))


func _test_save_refusal(failures: Array[String]) -> void:
	var errors: Array[String] = []
	var context: Dictionary = FX.ready_context("area_save_refusal", errors)
	if not context.is_empty():
		var session: GameSession = context["session"]
		_unlock_courtyard(session)
		(session.get("_economy") as EconomyState).grant("bronze_marks", 4)
		var sheet: AreaSheet = AreaSheet.new()
		sheet.configure("nursery", "courtyard", session, context["content"])
		if session.generate_seed().get("status") != "saving":
			errors.append("could not queue a save to fail")
		else:
			context["storage"].call("fail_on", "write")
			if FX.drain(session) or session.state != "save_failed":
				errors.append("could not inject the save failure")
			else:
				var before: Dictionary = FX.everything(session)
				sheet.confirm_button.pressed.emit()
				if not sheet.cost_label.text.contains("Saving failed") or FX.everything(session) != before:
					errors.append("save failure was not displayed or changed state")
		sheet.free()
		session.finish_writer()
	if not errors.is_empty():
		failures.append("area sheet save failure: " + "; ".join(errors))
