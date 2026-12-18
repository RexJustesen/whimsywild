extends RefCounted

const FX: Script = preload("res://tests/support/world_fixtures.gd")


func run() -> Dictionary:
	var failures: Array[String] = []
	var errors: Array[String] = []
	var context: Dictionary = FX.ready_context("hub_independence", errors)
	if context.is_empty():
		failures.append_array(errors)
	else:
		var session: GameSession = context["session"]
		var nursery_before: Dictionary = session.hub_view("nursery")
		var locked: Dictionary = session.enter_hub("cloudmere_isles")
		if locked.get("status") != "locked":
			errors.append("a locked placeholder hub was entered")
		var world: WorldState = session.get("_world") as WorldState
		world.unlock_dimension("cloudmere_isles")
		if session.enter_hub("cloudmere_isles").get("status") != "saving":
			errors.append("the unlocked placeholder hub could not be entered")
		var placeholder: Dictionary = session.hub_view("cloudmere_isles")
		if not placeholder["placeholder"] or not placeholder["areas"].is_empty():
			errors.append("placeholder hub did not remain area-free")
		if session.enter_hub("nursery").get("status") != "saving" \
				or session.hub_view("nursery") != nursery_before:
			errors.append("entering another hub changed Nursery state")
		session.finish_writer()
	if not errors.is_empty():
		failures.append("hub independence: " + "; ".join(errors))
	FX.FIXTURES.cleanup_created_storages()
	return {"tests_run": 1, "failures": failures}
