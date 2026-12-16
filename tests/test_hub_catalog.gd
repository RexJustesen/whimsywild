extends RefCounted

func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_valid_hub_and_placeholder(failures)
	tests_run += 1
	_test_invalid_hub_fields(failures)
	tests_run += 1
	_test_invalid_area_fields(failures)
	tests_run += 1
	_test_invalid_resident_fields(failures)
	return {"tests_run": tests_run, "failures": failures}


func _hub() -> Dictionary:
	return {
		"id": "nursery", "display_name": "The Nursery", "kind": "home",
		"backdrop_asset_id": "nursery_backdrop", "board_owner_id": "nursery",
		"design_size": [720, 1280], "board_icon_rect": [600, 1168, 96, 96],
		"areas": [{
			"id": "courtyard", "display_name": "Courtyard", "anchor_rect": [40, 300, 300, 280],
			"pieces": {"neglected": "courtyard_neglected", "restored": "courtyard_restored"},
			"feature_id": "courtyard_feature"
		}],
		"residents": [{
			"character_id": "wick_candlewhisk", "area_id": "courtyard", "anchor": [120, 400],
			"visible_when": [], "scene_id": null
		}]
	}


func _test_valid_hub_and_placeholder(failures: Array[String]) -> void:
	var catalog: HubCatalog = HubCatalog.new()
	if not catalog.load_definitions([_hub()]):
		failures.append("hub catalog: valid Nursery definition rejected: " + catalog.error_message)
	var placeholder: Dictionary = catalog.placeholder_hub("emberwild")
	if (
		not bool(placeholder.get("placeholder", false))
		or not str(placeholder.get("goal_text", "")).contains("This dimension's hub is still in progress.")
		or not (placeholder.get("areas", []) as Array).is_empty()
		or not (placeholder.get("residents", []) as Array).is_empty()
		or placeholder.get("board_icon_rect") != [600, 1168, 96, 96]
	):
		failures.append("hub catalog: placeholder must preserve controls and have no restoration targets.")


func _test_invalid_hub_fields(failures: Array[String]) -> void:
	var cases: Array[Dictionary] = [
		{"field": "id", "value": "Bad-ID"},
		{"field": "display_name", "value": ""},
		{"field": "kind", "value": "event"},
		{"field": "backdrop_asset_id", "value": ""},
		{"field": "board_owner_id", "value": "verdant_hollow"},
		{"field": "design_size", "value": [720, 720]},
		{"field": "board_icon_rect", "value": [600, 1168, 95, 96]},
		{"field": "board_icon_rect", "value": [300, 1168, 96, 96]},
		{"field": "board_icon_rect", "value": [640, 1168, 96, 96]},
		{"field": "areas", "value": []}
	]
	for test_case: Dictionary in cases:
		var definition: Dictionary = _hub()
		definition[str(test_case["field"])] = test_case["value"]
		_expect_rejected(definition, "hub catalog: invalid hub field '%s' was accepted." % test_case["field"], failures)
	var too_many: Dictionary = _hub()
	too_many["areas"] = []
	for index: int in range(HubCatalog.MAX_AREAS + 1):
		(too_many["areas"] as Array).append({
			"id": "area_%d" % index, "display_name": "Area %d" % index,
			"anchor_rect": [0, index * 10, 10, 9], "pieces": {"neglected": "area_%d_neglected" % index},
			"feature_id": null
		})
	_expect_rejected(too_many, "hub catalog: more than 12 areas was accepted.", failures)
	var extra_field: Dictionary = _hub()
	extra_field["unexpected"] = true
	_expect_rejected(extra_field, "hub catalog: unsupported hub field was accepted.", failures)


func _test_invalid_area_fields(failures: Array[String]) -> void:
	var cases: Array[Dictionary] = [
		{"field": "id", "value": "Bad-ID"},
		{"field": "display_name", "value": ""},
		{"field": "anchor_rect", "value": [-1, 300, 20, 20]},
		{"field": "anchor_rect", "value": [40, 300, 0, 20]},
		{"field": "anchor_rect", "value": [40, 1200, 300, 100]},
		{"field": "pieces", "value": {}},
		{"field": "pieces", "value": {"neglected": "ok", "broken": "broken_piece"}},
		{"field": "pieces", "value": {"neglected": "Bad-ID"}},
		{"field": "feature_id", "value": "Bad-ID"}
	]
	for test_case: Dictionary in cases:
		var definition: Dictionary = _hub()
		(definition["areas"][0] as Dictionary)[str(test_case["field"])] = test_case["value"]
		_expect_rejected(definition, "hub catalog: invalid area field '%s' was accepted." % test_case["field"], failures)
	var duplicate_id: Dictionary = _hub()
	(duplicate_id["areas"] as Array).append((duplicate_id["areas"][0] as Dictionary).duplicate(true))
	_expect_rejected(duplicate_id, "hub catalog: duplicate area id was accepted.", failures)
	var overlap: Dictionary = _hub()
	(overlap["areas"] as Array).append({
		"id": "greenhouse", "display_name": "Greenhouse", "anchor_rect": [40, 300, 20, 20],
		"pieces": {"neglected": "greenhouse_neglected"}, "feature_id": null
	})
	_expect_rejected(overlap, "hub catalog: overlapping areas were accepted.", failures)
	var overlaps_icon: Dictionary = _hub()
	(overlaps_icon["areas"][0] as Dictionary)["anchor_rect"] = [600, 1168, 20, 20]
	_expect_rejected(overlaps_icon, "hub catalog: area overlapping board control was accepted.", failures)
	var extra_field: Dictionary = _hub()
	(extra_field["areas"][0] as Dictionary)["unexpected"] = true
	_expect_rejected(extra_field, "hub catalog: unsupported area field was accepted.", failures)


func _test_invalid_resident_fields(failures: Array[String]) -> void:
	var cases: Array[Dictionary] = [
		{"field": "character_id", "value": "Bad-ID"},
		{"field": "area_id", "value": "unknown_area"},
		{"field": "anchor", "value": [720, 720]},
		{"field": "anchor", "value": [20, 20]},
		{"field": "visible_when", "value": [{"type": "unknown"}]},
		{"field": "scene_id", "value": "Bad-ID"}
	]
	for test_case: Dictionary in cases:
		var definition: Dictionary = _hub()
		(definition["residents"][0] as Dictionary)[str(test_case["field"])] = test_case["value"]
		_expect_rejected(definition, "hub catalog: invalid resident field '%s' was accepted." % test_case["field"], failures)
	var extra_field: Dictionary = _hub()
	(extra_field["residents"][0] as Dictionary)["unexpected"] = true
	_expect_rejected(extra_field, "hub catalog: unsupported resident field was accepted.", failures)
	var too_many: Dictionary = _hub()
	too_many["residents"] = []
	for index: int in range(HubCatalog.MAX_RESIDENTS + 1):
		var resident: Dictionary = (_hub()["residents"] as Array)[0].duplicate(true)
		(too_many["residents"] as Array).append(resident)
	_expect_rejected(too_many, "hub catalog: more than 8 residents was accepted.", failures)


func _expect_rejected(definition: Dictionary, message: String, failures: Array[String]) -> void:
	var catalog: HubCatalog = HubCatalog.new()
	if catalog.load_definitions([definition]) or catalog.error_message.is_empty():
		failures.append(message)
