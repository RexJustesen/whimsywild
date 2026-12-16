extends RefCounted

const WORLD_FX: Script = preload("res://tests/support/world_fixtures.gd")
const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_new_world_starts_in_nursery(failures)
	FIXTURES.cleanup_created_storages()
	return {"tests_run": tests_run, "failures": failures}


func _test_new_world_starts_in_nursery(failures: Array[String]) -> void:
	var context: Dictionary = WORLD_FX.ready_context("nursery_new_game", failures)
	if context.is_empty():
		return
	var session: GameSession = context["session"]
	var world: Dictionary = session.world_data()
	if (
		session.active_dimension_id() != "nursery"
		or session.unlocked_dimension_ids() != ["nursery"]
		or not world["dimensions"].has("nursery")
		or not world["dimensions"]["nursery"]["orders"].has("active_order_id")
		or world["dimensions"]["nursery"]["orders"]["active_order_id"] != "nursery_first_request"
	):
		failures.append("new game flow: a fresh hub world must start only in Nursery: %s" % str(world))
