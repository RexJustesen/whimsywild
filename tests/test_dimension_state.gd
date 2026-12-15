extends RefCounted

# DimensionState bookkeeping (active, unlocked, visited, chapter). Travel between dimensions
# is a later task; dimension catalog validation is covered by test_dimension_catalog.gd and
# the per-dimension boards by test_world_state.gd.

const FIXTURES: Script = preload("res://tests/support/content_fixtures.gd")


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 1
	var registry: ContentRegistry = FIXTURES.loaded_registry()
	if registry.dimensions.starting_dimension_id() != "verdant_hollow":
		failures.append("the registry should expose Verdant Hollow as the starting dimension.")
	tests_run += 1
	_test_initialize_and_round_trip(failures)
	tests_run += 1
	_test_rejects_invalid_state(failures)
	tests_run += 1
	_test_getters_return_copies(failures)
	return {"tests_run": tests_run, "failures": failures}


func _data(overrides: Dictionary = {}) -> Dictionary:
	var data: Dictionary = {
		"active_dimension_id": "verdant_hollow",
		"unlocked_dimension_ids": ["verdant_hollow", "glimmer_reach"],
		"visited_dimension_ids": ["verdant_hollow"],
		"current_story_chapter_id": "verdant_arrival"
	}
	data.merge(overrides, true)
	return data


func _test_initialize_and_round_trip(failures: Array[String]) -> void:
	var state: DimensionState = DimensionState.new()
	if not state.initialize("verdant_hollow") or state.to_data() != _data({
		"unlocked_dimension_ids": ["verdant_hollow"], "current_story_chapter_id": ""
	}):
		failures.append("dimension state: initialize must give one unlocked, visited, active dimension.")
	if state.initialize("Not An Id") or state.active_dimension_id != "verdant_hollow":
		failures.append("dimension state: an invalid id must be rejected without changing the state.")
	var loaded: DimensionState = DimensionState.new()
	var parsed: Variant = JSON.parse_string(JSON.stringify(_data()))
	if (
		not loaded.load_data(parsed)
		or loaded.to_data() != _data()
		or not loaded.is_unlocked("glimmer_reach")
		or loaded.is_visited("glimmer_reach")
		or not loaded.is_visited("verdant_hollow")
		or loaded.current_story_chapter_id != "verdant_arrival"
	):
		failures.append("dimension state: a valid state did not survive a JSON round trip: %s" % loaded.error_message)
	if not loaded.load_data(_data({"current_story_chapter_id": ""})) or loaded.current_story_chapter_id != "":
		failures.append("dimension state: an empty chapter id means no current chapter.")


func _test_rejects_invalid_state(failures: Array[String]) -> void:
	var cases: Array[Dictionary] = [
		{"name": "an active dimension that is not unlocked", "data": _data({"active_dimension_id": "ghost_land"})},
		{"name": "a visited dimension that is not unlocked", "data": _data({"visited_dimension_ids": ["verdant_hollow", "ghost_land"]})},
		{"name": "duplicate unlocked ids", "data": _data({"unlocked_dimension_ids": ["verdant_hollow", "verdant_hollow"]})},
		{"name": "duplicate visited ids", "data": _data({"visited_dimension_ids": ["verdant_hollow", "verdant_hollow"]})},
		{"name": "a non-snake-case active id", "data": _data({"active_dimension_id": "Verdant Hollow"})},
		{"name": "a non-string active id", "data": _data({"active_dimension_id": 3})},
		{"name": "a non-snake-case unlocked id", "data": _data({"unlocked_dimension_ids": ["verdant_hollow", "Glimmer"]})},
		{"name": "ids that are not an array", "data": _data({"visited_dimension_ids": "verdant_hollow"})},
		{"name": "a non-string chapter", "data": _data({"current_story_chapter_id": null})},
		{"name": "a non-snake-case chapter", "data": _data({"current_story_chapter_id": "Arrival"})},
		{"name": "too many unlocked dimensions", "data": _data({"unlocked_dimension_ids": _ids(DimensionState.MAX_DIMENSIONS + 1)})},
		{"name": "a state that is not an object", "data": []}
	]
	for case: Dictionary in cases:
		var state: DimensionState = DimensionState.new()
		if state.load_data(case["data"]):
			failures.append("dimension state: accepted %s." % case["name"])
		elif state.error_message.is_empty():
			failures.append("dimension state: rejected %s without an error message." % case["name"])
	for key: Variant in _data().keys():
		var missing: Dictionary = _data()
		missing.erase(key)
		if DimensionState.new().load_data(missing):
			failures.append("dimension state: accepted a state without '%s'." % str(key))
	var extra: Dictionary = _data()
	extra["boards"] = {}
	if DimensionState.new().load_data(extra):
		failures.append("dimension state: accepted an unexpected field.")
	var kept: DimensionState = DimensionState.new()
	kept.load_data(_data())
	if kept.load_data(_data({"active_dimension_id": "ghost_land"})) or kept.to_data() != _data():
		failures.append("dimension state: a rejected load must leave the state untouched.")


func _ids(count: int) -> Array:
	var ids: Array = []
	for index: int in range(count):
		ids.append("dimension_%d" % index)
	return ids


func _test_getters_return_copies(failures: Array[String]) -> void:
	var state: DimensionState = DimensionState.new()
	state.load_data(_data())
	state.unlocked_dimension_ids.append("tampered")
	state.visited_dimension_ids.clear()
	if state.to_data() != _data():
		failures.append("dimension state: state must not be changeable through a returned id list.")
