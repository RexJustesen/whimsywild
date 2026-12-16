extends RefCounted
class_name AssetManifest

# AssetManifestEntry lifecycle and revision rules for data/assets.json
# (specs/004-worldbuilding-bible/contracts/asset-manifest.schema.json).
# Loading is pure data validation; call missing_production_files() to check the filesystem.

const DEFAULT_DATA_PATH: String = "res://data/assets.json"
const LIFECYCLE_STATES: Array[String] = [
	"planned", "prompt_prepared", "generated", "awaiting_review", "approved", "integrated", "validated"
]
const CATEGORIES: Array[String] = [
	"character_portrait", "character_sprite", "botanical_sprite", "generator", "environment",
	"story_illustration", "collectible", "ui", "animation", "hub_backdrop", "hub_piece"
]
const LICENSE_STATUSES: Array[String] = ["unreviewed", "approved", "rejected"]
const REQUIRED_FIELDS: Array[String] = [
	"asset_id", "category", "entity_id", "batch_id", "revision", "canonical_path",
	"format", "lifecycle", "provenance", "license_status"
]
const OPTIONAL_FIELDS: Array[String] = [
	"supersedes", "source_path", "width", "height", "alpha", "generation_prompt_path",
	"reference_asset_ids", "approved_on", "attribution", "mobile_preview_path", "limitations"
]
const TEXT_FIELDS: Array[String] = [
	"source_path", "generation_prompt_path", "attribution", "mobile_preview_path", "limitations"
]
const PRODUCTION_PREFIX: String = "res://assets/"
const PRODUCTION_SUFFIX: String = ".png"
const MAX_REVISION: int = 10000
const MAX_DIMENSION: int = 16384

var error_message: String = ""
var _entries_by_id: Dictionary = {}
var _entry_order: Array[String] = []


func load_from_file(path: String = DEFAULT_DATA_PATH) -> bool:
	_clear()
	var result: Dictionary = ContentRegistry.read_json_file(path, "Asset manifest")
	if not bool(result["ok"]):
		return _reject(str(result["error"]))
	return load_definitions(result["data"])


func load_definitions(raw_definitions: Variant) -> bool:
	_clear()
	if typeof(raw_definitions) != TYPE_ARRAY:
		return _reject("Asset manifest entries must be a JSON array.")
	var raw_list: Array = raw_definitions
	var paths: Dictionary = {}
	for index: int in range(raw_list.size()):
		var problem: String = _add_entry(index, raw_list[index], paths)
		if not problem.is_empty():
			return _reject(problem)
	var chain_problem: String = _validate_links()
	if not chain_problem.is_empty():
		return _reject(chain_problem)
	error_message = ""
	return true


func has_asset(asset_id: String) -> bool:
	return _entries_by_id.has(asset_id)


func get_entry(asset_id: String) -> Dictionary:
	if not _entries_by_id.has(asset_id):
		return {}
	return _entries_by_id[asset_id].duplicate(true)


func get_all_entries() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	for asset_id: String in _entry_order:
		entries.append(_entries_by_id[asset_id].duplicate(true))
	return entries


func asset_ids() -> Array[String]:
	return _entry_order.duplicate()


# Integrated and validated assets are the only ones scenes may reference as production art.
func is_production_ready(asset_id: String) -> bool:
	return _entries_by_id.has(asset_id) and lifecycle_rank(str(_entries_by_id[asset_id]["lifecycle"])) >= lifecycle_rank("integrated")


# Asset IDs whose lifecycle requires a production file that is absent from disk.
func missing_production_files() -> Array[String]:
	var missing: Array[String] = []
	for asset_id: String in _entry_order:
		var entry: Dictionary = _entries_by_id[asset_id]
		if lifecycle_rank(str(entry["lifecycle"])) >= lifecycle_rank("integrated") \
				and not FileAccess.file_exists(str(entry["canonical_path"])):
			missing.append(asset_id)
	return missing


static func lifecycle_rank(lifecycle: String) -> int:
	return LIFECYCLE_STATES.find(lifecycle)


func _add_entry(index: int, raw_entry: Variant, paths: Dictionary) -> String:
	if typeof(raw_entry) != TYPE_DICTIONARY:
		return "Asset entry %d must be an object." % index
	var entry: Dictionary = raw_entry
	for required_field: String in REQUIRED_FIELDS:
		if not entry.has(required_field):
			return "Asset entry %d is missing '%s'." % [index, required_field]
	for key: Variant in entry:
		if not REQUIRED_FIELDS.has(str(key)) and not OPTIONAL_FIELDS.has(str(key)):
			return "Asset entry %d has unsupported field '%s'." % [index, str(key)]
	if not ContentRegistry.is_valid_id(entry["asset_id"]):
		return "Asset entry %d must have a lowercase snake_case asset_id." % index
	var asset_id: String = str(entry["asset_id"])
	if _entries_by_id.has(asset_id):
		return "Duplicate asset ID '%s'." % asset_id
	var problem: String = _validate_entry(asset_id, entry)
	if not problem.is_empty():
		return problem
	var canonical_path: String = str(entry["canonical_path"])
	if paths.has(canonical_path):
		return "Assets '%s' and '%s' share canonical_path '%s'." % [paths[canonical_path], asset_id, canonical_path]
	paths[canonical_path] = asset_id

	var stored: Dictionary = entry.duplicate(true)
	stored["revision"] = int(entry["revision"])
	for number_field: String in ["width", "height"]:
		if stored.has(number_field):
			stored[number_field] = int(stored[number_field])
	if not stored.has("supersedes"):
		stored["supersedes"] = null
	if not stored.has("reference_asset_ids"):
		stored["reference_asset_ids"] = []
	if not stored.has("approved_on"):
		stored["approved_on"] = null
	_entries_by_id[asset_id] = stored
	_entry_order.append(asset_id)
	return ""


func _validate_entry(asset_id: String, entry: Dictionary) -> String:
	if typeof(entry["category"]) != TYPE_STRING or not CATEGORIES.has(str(entry["category"])):
		return "Asset '%s' has unsupported category '%s'." % [asset_id, str(entry["category"])]
	if not ContentRegistry.is_valid_id(entry["entity_id"]):
		return "Asset '%s' entity_id must be a stable ID." % asset_id
	if str(entry["category"]) == "hub_piece" and not str(entry["entity_id"]).contains("_"):
		return "Asset '%s' hub_piece entity_id must be <hub_id>_<area_id>." % asset_id
	if ContentRegistry.text_field(entry, "batch_id").is_empty():
		return "Asset '%s' must name the art/pending-approval batch_id it came from." % asset_id
	if ContentRegistry.text_field(entry, "provenance").is_empty():
		return "Asset '%s' must record provenance." % asset_id
	if ContentRegistry.bounded_integer(entry["revision"], 1, MAX_REVISION) < 0:
		return "Asset '%s' revision must be a positive integer." % asset_id
	if entry["format"] != "png":
		return "Asset '%s' format must be png; keep editable sources in source_path." % asset_id
	if not _is_production_path(entry["canonical_path"]):
		return "Asset '%s' canonical_path must match res://assets/....png." % asset_id
	if typeof(entry["lifecycle"]) != TYPE_STRING or lifecycle_rank(str(entry["lifecycle"])) < 0:
		return "Asset '%s' has unsupported lifecycle '%s'." % [asset_id, str(entry["lifecycle"])]
	if typeof(entry["license_status"]) != TYPE_STRING or not LICENSE_STATUSES.has(str(entry["license_status"])):
		return "Asset '%s' has unsupported license_status '%s'." % [asset_id, str(entry["license_status"])]
	return _validate_optional(asset_id, entry)


func _validate_optional(asset_id: String, entry: Dictionary) -> String:
	if not ContentRegistry.invalid_text_field(entry, TEXT_FIELDS).is_empty():
		return "Asset '%s' %s must be text." % [asset_id, ContentRegistry.invalid_text_field(entry, TEXT_FIELDS)]
	for dimension_field: String in ["width", "height"]:
		if entry.has(dimension_field) and ContentRegistry.bounded_integer(entry[dimension_field], 1, MAX_DIMENSION) < 0:
			return "Asset '%s' %s must be a positive integer." % [asset_id, dimension_field]
	if entry.has("alpha") and typeof(entry["alpha"]) != TYPE_BOOL:
		return "Asset '%s' alpha must be true or false." % asset_id
	if entry.has("supersedes") and entry["supersedes"] != null and not ContentRegistry.is_valid_id(entry["supersedes"]):
		return "Asset '%s' supersedes must be an asset ID or null." % asset_id
	if not ContentRegistry.invalid_id_list_field(entry, ["reference_asset_ids"]).is_empty():
		return "Asset '%s' reference_asset_ids must be an array of unique stable IDs." % asset_id
	if entry.has("approved_on") and entry["approved_on"] != null and not _is_date(entry["approved_on"]):
		return "Asset '%s' approved_on must be a YYYY-MM-DD date or null." % asset_id
	return _validate_lifecycle_requirements(asset_id, entry)


func _validate_lifecycle_requirements(asset_id: String, entry: Dictionary) -> String:
	var rank: int = lifecycle_rank(str(entry["lifecycle"]))
	if rank < lifecycle_rank("approved"):
		return ""
	if not _is_date(entry.get("approved_on")):
		return "Asset '%s' is %s and needs an approved_on date." % [asset_id, entry["lifecycle"]]
	if entry["license_status"] == "rejected":
		return "Asset '%s' has a rejected license and cannot be %s." % [asset_id, entry["lifecycle"]]
	if rank < lifecycle_rank("integrated"):
		return ""
	if not entry.has("width") or not entry.has("height") or typeof(entry.get("alpha")) != TYPE_BOOL:
		return "Asset '%s' is %s and needs width, height, and alpha." % [asset_id, entry["lifecycle"]]
	if rank == lifecycle_rank("validated") and ContentRegistry.text_field(entry, "mobile_preview_path").is_empty():
		return "Asset '%s' is validated and needs a mobile_preview_path." % asset_id
	return ""


# AssetManifestEntry.supersedes chains: the next revision of the same entity and category,
# with each revision superseded at most once. Reference images must exist in the manifest.
func _validate_links() -> String:
	var superseded: Dictionary = {}
	for asset_id: String in _entry_order:
		var entry: Dictionary = _entries_by_id[asset_id]
		var problem: String = _validate_supersedes(asset_id, entry, superseded)
		if not problem.is_empty():
			return problem
		for reference_id: String in entry["reference_asset_ids"]:
			if reference_id == asset_id or not _entries_by_id.has(reference_id):
				return "Asset '%s' references unknown reference asset '%s'." % [asset_id, reference_id]
	return ""


func _validate_supersedes(asset_id: String, entry: Dictionary, superseded: Dictionary) -> String:
	var previous_value: Variant = entry["supersedes"]
	if previous_value == null:
		if int(entry["revision"]) != 1:
			return "Asset '%s' revision %d must name the asset it supersedes." % [asset_id, entry["revision"]]
		return ""
	var previous_id: String = str(previous_value)
	if not _entries_by_id.has(previous_id):
		return "Asset '%s' supersedes unknown asset '%s'." % [asset_id, previous_id]
	var previous: Dictionary = _entries_by_id[previous_id]
	if int(entry["revision"]) != int(previous["revision"]) + 1:
		return "Asset '%s' must be revision %d to supersede '%s'." % [asset_id, int(previous["revision"]) + 1, previous_id]
	if previous["entity_id"] != entry["entity_id"] or previous["category"] != entry["category"]:
		return "Asset '%s' supersedes '%s' for a different entity or category." % [asset_id, previous_id]
	if superseded.has(previous_id):
		return "Assets '%s' and '%s' both supersede '%s'." % [superseded[previous_id], asset_id, previous_id]
	superseded[previous_id] = asset_id
	return ""


func _is_production_path(value: Variant) -> bool:
	if typeof(value) != TYPE_STRING:
		return false
	var path: String = str(value)
	return path.begins_with(PRODUCTION_PREFIX) and path.ends_with(PRODUCTION_SUFFIX) \
		and path.length() > PRODUCTION_PREFIX.length() + PRODUCTION_SUFFIX.length() and not path.contains("..")


func _is_date(value: Variant) -> bool:
	if typeof(value) != TYPE_STRING:
		return false
	var parts: PackedStringArray = str(value).split("-")
	if parts.size() != 3 or parts[0].length() != 4 or parts[1].length() != 2 or parts[2].length() != 2:
		return false
	for part: String in parts:
		if not part.is_valid_int():
			return false
	var month: int = int(parts[1])
	var day: int = int(parts[2])
	return month >= 1 and month <= 12 and day >= 1 and day <= 31


func _clear() -> void:
	_entries_by_id.clear()
	_entry_order.clear()
	error_message = ""


func _reject(message: String) -> bool:
	_clear()
	error_message = message
	return false
