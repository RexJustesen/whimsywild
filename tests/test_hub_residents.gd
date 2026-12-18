extends RefCounted

const FX: Script = preload("res://tests/support/world_fixtures.gd")


func run() -> Dictionary:
	var failures: Array[String] = []
	var errors: Array[String] = []
	var context: Dictionary = FX.ready_context("hub_residents", errors)
	if context.is_empty():
		failures.append_array(errors)
	else:
		var session: GameSession = context["session"]
		var nursery_residents: Array = session.hub_view("nursery")["residents"]
		if not nursery_residents.is_empty():
			var resident: Dictionary = nursery_residents[0]
			var scene_id: String = str(resident.get("scene_id", ""))
			if scene_id.is_empty():
				errors.append("visible resident lacked an offered scene")
		var verdant_residents: Array = session.hub_view("verdant_hollow")["residents"]
		if not verdant_residents.is_empty():
			var resident: Dictionary = verdant_residents[0]
			if not resident.has("character_id") or not resident.has("area_id"):
				errors.append("Verdant resident placement fields are incomplete")
		session.finish_writer()
	if not errors.is_empty():
		failures.append("hub residents: " + "; ".join(errors))
	FX.FIXTURES.cleanup_created_storages()
	return {"tests_run": 1, "failures": failures}
