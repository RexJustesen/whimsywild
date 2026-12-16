extends RefCounted

const FIXTURES: Script = preload("res://tests/support/content_fixtures.gd")
const EXISTING_PNG: String = "res://assets/sprites/items/moonflower_seed.png"

var _failures: Array[String] = []
var _tests_run: int = 0


func run() -> Dictionary:
	_test_accepts_valid_minimal_and_empty()
	_test_rejects_duplicates_bad_ids_and_paths()
	_test_rejects_unsupported_values()
	_test_approval_and_lifecycle_requirements()
	_test_revision_chains()
	_test_reference_assets_must_exist()
	_test_production_file_checks()
	_test_hub_piece_entity_ids()
	_test_getters_return_copies()
	return {"tests_run": _tests_run, "failures": _failures}


func _expect(condition: bool, message: String) -> void:
	_tests_run += 1
	if not condition:
		_failures.append(message)


func _entry(asset_id: String = "moonflower_bloom_sprite") -> Dictionary:
	return FIXTURES.asset(asset_id, "botanical_sprite", "moonflower")


func _expect_rejected(raw: Array, fragment: String, test_name: String) -> void:
	var manifest: AssetManifest = AssetManifest.new()
	var loaded: bool = manifest.load_definitions(raw)
	_expect(not loaded and manifest.error_message.contains(fragment), "%s: expected an error naming '%s' but got '%s'." % [
		test_name, fragment, manifest.error_message
	])
	_expect(manifest.asset_ids().is_empty(), "%s: a rejected load keeps no entries." % test_name)


func _approved(asset_id: String = "moonflower_bloom_sprite", lifecycle: String = "approved") -> Dictionary:
	var entry: Dictionary = _entry(asset_id)
	entry["lifecycle"] = lifecycle
	entry["approved_on"] = "2026-01-15"
	entry["license_status"] = "approved"
	entry["canonical_path"] = EXISTING_PNG
	entry["width"] = 128
	entry["height"] = 128
	entry["alpha"] = true
	entry["mobile_preview_path"] = "res://art/previews/%s.png" % asset_id
	return entry


func _test_accepts_valid_minimal_and_empty() -> void:
	var manifest: AssetManifest = AssetManifest.new()
	_expect(manifest.load_definitions([_entry()]), "accepts a minimal planned asset: %s" % manifest.error_message)
	var entry: Dictionary = manifest.get_entry("moonflower_bloom_sprite")
	_expect(entry["supersedes"] == null and entry["approved_on"] == null and entry["reference_asset_ids"] == [], "fills optional fields with defaults.")
	_expect(manifest.load_definitions([]) and manifest.asset_ids().is_empty(), "accepts an empty manifest.")
	_expect(manifest.load_definitions(FIXTURES.assets()), "accepts the fixture assets: %s" % manifest.error_message)
	for lifecycle: String in AssetManifest.LIFECYCLE_STATES.slice(0, 4):
		var staged: Dictionary = _entry()
		staged["lifecycle"] = lifecycle
		_expect(manifest.load_definitions([staged]), "accepts the %s state without approval." % lifecycle)
	_expect(manifest.load_definitions([_approved()]), "accepts an approved asset: %s" % manifest.error_message)
	_expect(manifest.load_definitions([_approved("moonflower_bloom_sprite", "validated")]), "accepts a validated asset: %s" % manifest.error_message)
	_expect(not manifest.load_definitions({}), "rejects a non-array root.")
	var real_assets: ContentRegistry = ContentRegistry.new()
	_expect(real_assets.load_from_file() and real_assets.assets.has_asset("botanical_moonflower_bloom"), "loads the real data/assets.json through the registry: %s" % real_assets.error_message)


func _test_rejects_duplicates_bad_ids_and_paths() -> void:
	_expect_rejected([_entry(), _entry()], "moonflower_bloom_sprite", "rejects duplicate asset IDs")
	for bad_id: Variant in ["Moonflower Bloom", "moon-flower", "", "1_bloom", null]:
		var entry: Dictionary = _entry()
		entry["asset_id"] = bad_id
		_expect_rejected([entry], "snake_case", "rejects the asset ID %s" % str(bad_id))
	var shared_path: Dictionary = _entry("other_sprite")
	shared_path["canonical_path"] = _entry()["canonical_path"]
	_expect_rejected([_entry(), shared_path], "canonical_path", "rejects two assets sharing a canonical path")
	for bad_path: Variant in [
		"res://art/pending-approval/a.png", "res://assets/a.jpg", "res://assets/.png", "assets/a.png",
		"res://assets/../a.png", "res://assets/a.svg", 4
	]:
		var entry: Dictionary = _entry()
		entry["canonical_path"] = bad_path
		_expect_rejected([entry], "canonical_path", "rejects canonical_path %s" % str(bad_path))


func _test_rejects_unsupported_values() -> void:
	var cases: Array[Dictionary] = [
		{"key": "format", "value": "svg", "fragment": "png"},
		{"key": "format", "value": "jpg", "fragment": "png"},
		{"key": "lifecycle", "value": "shipped", "fragment": "lifecycle"},
		{"key": "license_status", "value": "maybe", "fragment": "license_status"},
		{"key": "category", "value": "music", "fragment": "category"},
		{"key": "revision", "value": 0, "fragment": "revision"},
		{"key": "revision", "value": 1.5, "fragment": "revision"},
		{"key": "width", "value": 0, "fragment": "width"},
		{"key": "height", "value": -4, "fragment": "height"},
		{"key": "alpha", "value": "yes", "fragment": "alpha"},
		{"key": "batch_id", "value": "", "fragment": "batch_id"},
		{"key": "provenance", "value": " ", "fragment": "provenance"},
		{"key": "entity_id", "value": "Moonflower", "fragment": "entity_id"},
		{"key": "limitations", "value": 3, "fragment": "limitations"},
		{"key": "approved_on", "value": "15 January", "fragment": "approved_on"},
		{"key": "supersedes", "value": "Old Asset", "fragment": "supersedes"},
		{"key": "unknown_field", "value": 1, "fragment": "unknown_field"}
	]
	for case: Dictionary in cases:
		var entry: Dictionary = _entry()
		entry[case["key"]] = case["value"]
		_expect_rejected([entry], str(case["fragment"]), "rejects %s %s" % [case["key"], str(case["value"])])
	var missing: Dictionary = _entry()
	missing.erase("provenance")
	_expect_rejected([missing], "provenance", "rejects a missing required field")


func _test_approval_and_lifecycle_requirements() -> void:
	for lifecycle: String in ["approved", "integrated", "validated"]:
		var undated: Dictionary = _approved("moonflower_bloom_sprite", lifecycle)
		undated.erase("approved_on")
		_expect_rejected([undated], "approved_on", "rejects %s without approved_on" % lifecycle)
		var null_date: Dictionary = _approved("moonflower_bloom_sprite", lifecycle)
		null_date["approved_on"] = null
		_expect_rejected([null_date], "approved_on", "rejects %s with a null approved_on" % lifecycle)
		var rejected_license: Dictionary = _approved("moonflower_bloom_sprite", lifecycle)
		rejected_license["license_status"] = "rejected"
		_expect_rejected([rejected_license], "rejected license", "rejects %s with a rejected license" % lifecycle)
	var no_size: Dictionary = _approved("moonflower_bloom_sprite", "integrated")
	no_size.erase("width")
	_expect_rejected([no_size], "width", "rejects an integrated asset without dimensions")
	var no_alpha: Dictionary = _approved("moonflower_bloom_sprite", "integrated")
	no_alpha.erase("alpha")
	_expect_rejected([no_alpha], "alpha", "rejects an integrated asset without alpha")
	var no_preview: Dictionary = _approved("moonflower_bloom_sprite", "validated")
	no_preview.erase("mobile_preview_path")
	_expect_rejected([no_preview], "mobile_preview_path", "rejects a validated asset without a mobile preview")
	var manifest: AssetManifest = AssetManifest.new()
	manifest.load_definitions([_approved("approved_sprite"), _entry("planned_sprite")])
	_expect(not manifest.is_production_ready("approved_sprite") and not manifest.is_production_ready("planned_sprite"), "approved and pending assets are not production-ready.")


func _test_revision_chains() -> void:
	var first: Dictionary = _entry("bloom_v1")
	var second: Dictionary = _entry("bloom_v2")
	second["revision"] = 2
	second["supersedes"] = "bloom_v1"
	second["canonical_path"] = "res://assets/test/bloom_v2.png"
	var manifest: AssetManifest = AssetManifest.new()
	_expect(manifest.load_definitions([first, second]), "accepts a revision chain: %s" % manifest.error_message)
	_expect(manifest.get_entry("bloom_v2")["supersedes"] == "bloom_v1", "keeps the supersedes link.")
	var orphan: Dictionary = second.duplicate(true)
	orphan["supersedes"] = "ghost_asset"
	_expect_rejected([first, orphan], "ghost_asset", "rejects a revision superseding an unknown asset")
	var no_link: Dictionary = second.duplicate(true)
	no_link["supersedes"] = null
	_expect_rejected([first, no_link], "supersede", "rejects revision 2 without a supersedes link")
	var skipped: Dictionary = second.duplicate(true)
	skipped["revision"] = 3
	_expect_rejected([first, skipped], "revision 2", "rejects a skipped revision number")
	var other_entity: Dictionary = second.duplicate(true)
	other_entity["entity_id"] = "other_plant"
	_expect_rejected([first, other_entity], "different entity", "rejects superseding another entity's asset")
	var rival: Dictionary = second.duplicate(true)
	rival["asset_id"] = "bloom_v2_rival"
	rival["canonical_path"] = "res://assets/test/bloom_v2_rival.png"
	_expect_rejected([first, second, rival], "both supersede", "rejects two assets superseding one revision")
	var first_with_link: Dictionary = first.duplicate(true)
	first_with_link["supersedes"] = "bloom_v2"
	_expect_rejected([first_with_link, second], "revision", "rejects a revision-1 asset that supersedes another")


func _test_reference_assets_must_exist() -> void:
	var entry: Dictionary = _entry()
	entry["reference_asset_ids"] = ["ghost_reference"]
	_expect_rejected([entry], "ghost_reference", "rejects an unknown reference asset")
	var self_reference: Dictionary = _entry()
	self_reference["reference_asset_ids"] = ["moonflower_bloom_sprite"]
	_expect_rejected([self_reference], "moonflower_bloom_sprite", "rejects a self reference")
	var reference: Dictionary = _entry("reference_sheet")
	var referring: Dictionary = _entry()
	referring["reference_asset_ids"] = ["reference_sheet"]
	var manifest: AssetManifest = AssetManifest.new()
	_expect(manifest.load_definitions([reference, referring]), "accepts known reference assets: %s" % manifest.error_message)
	var malformed: Dictionary = _entry()
	malformed["reference_asset_ids"] = ["Ref Sheet"]
	_expect_rejected([malformed], "reference_asset_ids", "rejects a malformed reference ID")


func _test_production_file_checks() -> void:
	var manifest: AssetManifest = AssetManifest.new()
	var present: Dictionary = _approved("present_sprite", "integrated")
	var absent: Dictionary = _approved("absent_sprite", "integrated")
	absent["canonical_path"] = "res://assets/test/absent_sprite.png"
	manifest.load_definitions([present, absent, _entry("planned_sprite")])
	_expect(manifest.missing_production_files() == ["absent_sprite"], "reports only integrated assets whose file is missing.")
	_expect(manifest.is_production_ready("present_sprite") and not manifest.is_production_ready("planned_sprite"), "integrated assets are production-ready.")


func _test_hub_piece_entity_ids() -> void:
	var hub_piece: Dictionary = _entry("nursery_courtyard_neglected")
	hub_piece["category"] = "hub_piece"
	hub_piece["entity_id"] = "nursery_courtyard"
	var manifest: AssetManifest = AssetManifest.new()
	_expect(manifest.load_definitions([hub_piece]), "accepts a hub_piece entity id composed of hub and area ids.")
	var backdrop: Dictionary = _entry("nursery_hub_backdrop")
	backdrop["category"] = "hub_backdrop"
	backdrop["entity_id"] = "nursery"
	_expect(AssetManifest.new().load_definitions([backdrop]), "accepts the hub_backdrop category.")
	hub_piece["entity_id"] = "courtyard"
	_expect(not manifest.load_definitions([hub_piece]) and manifest.error_message.contains("<hub_id>_<area_id>"),
		"rejects a hub_piece entity id without both hub and area segments.")


func _test_getters_return_copies() -> void:
	var manifest: AssetManifest = AssetManifest.new()
	manifest.load_definitions([_entry()])
	var copy: Dictionary = manifest.get_entry("moonflower_bloom_sprite")
	copy["provenance"] = "Changed"
	_expect(manifest.get_entry("moonflower_bloom_sprite")["provenance"] == "Original test fixture.", "getters return duplicates.")
	_expect(manifest.get_entry("ghost").is_empty(), "unknown assets return an empty entry.")
