extends RefCounted

func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_legacy_upgrades_keep_working(failures)
	tests_run += 1
	_test_feature_levels_are_contiguous_and_chained(failures)
	tests_run += 1
	_test_effect_validation(failures)
	return {"tests_run": tests_run, "failures": failures}


func _test_legacy_upgrades_keep_working(failures: Array[String]) -> void:
	var catalog: NurseryCatalog = NurseryCatalog.new()
	if not catalog.load_definitions([_upgrade("legacy_upgrade", {
		"unlock_effects": [{"type": "advance_stage", "stage": 1}]
	})]):
		failures.append("upgrade features: legacy upgrade rejected: " + catalog.error_message)
	elif catalog.get_definition("legacy_upgrade").get("effects") \
			!= [{"type": "advance_stage", "stage": 1}]:
		failures.append("upgrade features: legacy unlock_effects were not exposed as effects.")


func _test_feature_levels_are_contiguous_and_chained(failures: Array[String]) -> void:
	var first: Dictionary = _feature_upgrade("courtyard_level_1", 1, [])
	var second: Dictionary = _feature_upgrade("courtyard_level_2", 2, [
		{"type": "installed_upgrade", "target_id": "courtyard_level_1"}
	])
	var catalog: NurseryCatalog = NurseryCatalog.new()
	if not catalog.load_definitions([second, first]):
		failures.append("upgrade features: valid feature chain rejected: " + catalog.error_message)
	var missing_level: Dictionary = _feature_upgrade("courtyard_level_3", 3, [])
	catalog = NurseryCatalog.new()
	if catalog.load_definitions([first, missing_level]) or catalog.error_message.is_empty():
		failures.append("upgrade features: a feature with missing levels was accepted.")
	var unchained: Dictionary = _feature_upgrade("courtyard_level_2", 2, [])
	catalog = NurseryCatalog.new()
	if catalog.load_definitions([first, unchained]) or catalog.error_message.is_empty():
		failures.append("upgrade features: a feature level without its predecessor prerequisite was accepted.")
	var duplicate_level: Dictionary = _feature_upgrade("another_upgrade", 1, [])
	catalog = NurseryCatalog.new()
	if catalog.load_definitions([first, duplicate_level]) or catalog.error_message.is_empty():
		failures.append("upgrade features: duplicate feature level was accepted.")


func _test_effect_validation(failures: Array[String]) -> void:
	var cases: Array[Dictionary] = [
		{"type": "generator_extra_output", "generator_id": "moonflower_generator", "extra": 0},
		{"type": "tray_capacity", "slots": 5},
		{"type": "unlock_orders", "chain_id": "Bad-ID"},
		{"type": "unlock_gateway", "target_id": "verdant_hollow", "unexpected": true},
		{"type": "unknown_effect"}
	]
	for effect: Dictionary in cases:
		var definition: Dictionary = _upgrade("effect_upgrade", {"effects": [effect]})
		if not NurseryCatalog.new().load_definitions([definition]):
			continue
		failures.append("upgrade features: invalid effect '%s' was accepted." % str(effect))
	var partial: Dictionary = _upgrade("partial_feature", {"hub_id": "nursery"})
	if NurseryCatalog.new().load_definitions([partial]):
		failures.append("upgrade features: partial hub feature fields were accepted.")


func _upgrade(id: String, extra: Dictionary = {}) -> Dictionary:
	var result: Dictionary = {
		"id": id, "display_name": id.capitalize(), "mark_requirements": {},
		"visual_asset_state_id": "courtyard_neglected"
	}
	for key: String in extra:
		result[key] = extra[key]
	return result


func _feature_upgrade(id: String, level: int, prerequisites: Array) -> Dictionary:
	return _upgrade(id, {
		"hub_id": "nursery", "area_id": "courtyard", "feature_id": "courtyard_feature",
		"feature_level": level, "piece_state_id": "restored" if level == 1 else "upgraded",
		"effect_text": "The courtyard is brighter.", "prerequisites": prerequisites, "effects": []
	})
