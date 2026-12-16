extends RefCounted
class_name HubCatalog

const DEFAULT_DATA_PATH: String = "res://data/hubs.json"
const DESIGN_SIZE: Vector2i = Vector2i(720, 1280)
const MAX_AREAS: int = 12
const MAX_RESIDENTS: int = 8

var error_message: String = ""
var _definitions: Dictionary = {}
var _order: Array[String] = []

func load_from_file(path: String = DEFAULT_DATA_PATH) -> bool:
	var result: Dictionary = ContentRegistry.read_json_file(path, "Hub catalog")
	if not bool(result["ok"]): return _reject(str(result["error"]))
	return load_definitions(result["data"])

func load_definitions(raw: Variant) -> bool:
	_clear()
	if typeof(raw) != TYPE_ARRAY: return _reject("Hub definitions must be an array.")
	for index: int in range((raw as Array).size()):
		var entry: Variant = (raw as Array)[index]
		if typeof(entry) != TYPE_DICTIONARY: return _reject("Hub %d must be an object." % index)
		var hub: Dictionary = entry
		var required_fields: Array[String] = [
			"id", "display_name", "kind", "backdrop_asset_id", "board_owner_id",
			"design_size", "board_icon_rect", "areas", "residents"
		]
		if not _has_exact_fields(hub, required_fields):
			return _reject("Hub %d has missing or unsupported fields." % index)
		for field: String in required_fields:
			if not hub.has(field): return _reject("Hub %d is missing '%s'." % [index, field])
		var id: String = str(hub["id"])
		if not ContentRegistry.is_valid_id(id): return _reject("Hub id must be lowercase snake_case.")
		if _definitions.has(id): return _reject("Duplicate hub ID '%s'." % id)
		if str(hub["kind"]) not in ["home", "dimension"]: return _reject("Hub '%s' kind must be home or dimension." % id)
		if str(hub["board_owner_id"]) != id: return _reject("Hub '%s' board_owner_id must equal id." % id)
		if not _valid_text(hub["display_name"], 1, 60):
			return _reject("Hub '%s' display_name must be 1-60 characters." % id)
		var size: Variant = hub["design_size"]
		if typeof(size) != TYPE_ARRAY or (size as Array).size() != 2 \
				or not _is_integer(size[0]) or not _is_integer(size[1]) \
				or int(size[0]) != DESIGN_SIZE.x or int(size[1]) != DESIGN_SIZE.y:
			return _reject("Hub '%s' design_size must be [720, 1280]." % id)
		if not ContentRegistry.is_valid_id(hub["backdrop_asset_id"]):
			return _reject("Hub '%s' backdrop_asset_id must be a stable asset ID." % id)
		var icon: Variant = hub["board_icon_rect"]
		if not _valid_rect(icon):
			return _reject("Hub '%s' board_icon_rect must contain four integers." % id)
		var board_rect: Rect2i = _rect_from(icon)
		if not _rect_inside_stage(board_rect) or board_rect.size.x < 96 or board_rect.size.y < 96:
			return _reject("Hub '%s' board_icon_rect is invalid or smaller than 96x96." % id)
		if board_rect.position.x < DESIGN_SIZE.x / 2 or board_rect.position.y < DESIGN_SIZE.y / 2:
			return _reject("Hub '%s' board_icon_rect must be in the bottom-right quadrant." % id)
		if typeof(hub["areas"]) != TYPE_ARRAY \
				or (hub["areas"] as Array).is_empty() \
				or (hub["areas"] as Array).size() > MAX_AREAS:
			return _reject("Hub '%s' areas must contain 1-%d entries." % [id, MAX_AREAS])
		var areas: Array = hub["areas"]
		var occupied: Array[Rect2i] = [board_rect]
		var area_ids: Dictionary = {}
		for raw_area: Variant in areas:
			if typeof(raw_area) != TYPE_DICTIONARY: return _reject("Area in hub '%s' must be an object." % id)
			var area: Dictionary = raw_area
			if not _has_exact_fields(area, ["id", "display_name", "anchor_rect", "pieces", "feature_id"]):
				return _reject("Area in hub '%s' has missing or unsupported fields." % id)
			var aid: String = str(area["id"])
			if not ContentRegistry.is_valid_id(aid) or area_ids.has(aid): return _reject("Hub '%s' has invalid or duplicate area id." % id)
			area_ids[aid] = true
			if not _valid_text(area["display_name"], 1, 60):
				return _reject("Area '%s' display_name must be 1-60 characters." % aid)
			var rect: Variant = area["anchor_rect"]
			if not _valid_rect(rect): return _reject("Area '%s' anchor_rect must contain four integers." % aid)
			var ar: Rect2i = _rect_from(rect)
			if not _rect_inside_stage(ar):
				return _reject("Area '%s' anchor_rect is outside the hub stage." % aid)
			for existing: Rect2i in occupied:
				if existing.intersects(ar): return _reject("Area '%s' overlaps another hub control." % aid)
			occupied.append(ar)
			if typeof(area["pieces"]) != TYPE_DICTIONARY:
				return _reject("Area '%s' pieces must be an object." % aid)
			var pieces: Dictionary = area["pieces"]
			if not pieces.has("neglected") or pieces.is_empty():
				return _reject("Area '%s' must define a neglected piece state." % aid)
			for state: Variant in pieces:
				if not ["neglected", "restored", "upgraded"].has(str(state)) \
						or not ContentRegistry.is_valid_id(pieces[state]):
					return _reject("Area '%s' pieces must map supported states to asset IDs." % aid)
			var feature_id: Variant = area["feature_id"]
			if feature_id != null and not ContentRegistry.is_valid_id(feature_id):
				return _reject("Area '%s' feature_id must be a stable ID or null." % aid)
		if typeof(hub["residents"]) != TYPE_ARRAY or (hub["residents"] as Array).size() > MAX_RESIDENTS:
			return _reject("Hub '%s' residents must be an array of at most %d entries." % [id, MAX_RESIDENTS])
		for raw_resident: Variant in hub["residents"]:
			if typeof(raw_resident) != TYPE_DICTIONARY:
				return _reject("Resident in hub '%s' must be an object." % id)
			var resident: Dictionary = raw_resident
			if not _has_exact_fields(
				resident, ["character_id", "area_id", "anchor", "visible_when", "scene_id"]
			):
				return _reject("Resident in hub '%s' has missing or unsupported fields." % id)
			if not ContentRegistry.is_valid_id(resident["character_id"]):
				return _reject("Hub '%s' resident character_id must be a stable ID." % id)
			var resident_area_id: String = str(resident["area_id"])
			if not area_ids.has(resident_area_id):
				return _reject("Hub '%s' resident references unknown area '%s'." % [id, resident_area_id])
			var anchor: Variant = resident["anchor"]
			if typeof(anchor) != TYPE_ARRAY or (anchor as Array).size() != 2 \
					or not _is_integer(anchor[0]) or not _is_integer(anchor[1]):
				return _reject("Hub '%s' resident anchor must contain two integers." % id)
			var resident_area: Dictionary = _area_by_id(areas, resident_area_id)
			var area_rect: Rect2i = _rect_from(resident_area["anchor_rect"])
			var anchor_point: Vector2i = Vector2i(int(anchor[0]), int(anchor[1]))
			if not area_rect.has_point(anchor_point):
				return _reject("Hub '%s' resident anchor must be inside area '%s'." % [id, resident_area_id])
			if typeof(resident["visible_when"]) != TYPE_ARRAY \
					or not Prerequisite.validate_list(resident["visible_when"]).is_empty():
				return _reject("Hub '%s' resident visible_when must contain valid prerequisites." % id)
			var scene_id: Variant = resident["scene_id"]
			if scene_id != null and not ContentRegistry.is_valid_id(scene_id):
				return _reject("Hub '%s' resident scene_id must be a stable ID or null." % id)
		_definitions[id] = hub.duplicate(true)
		_order.append(id)
	error_message = ""
	return true

func has_hub(id: String) -> bool: return _definitions.has(id)
func get_definition(id: String) -> Dictionary: return _definitions[id].duplicate(true) if _definitions.has(id) else {}
func get_all_definitions() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for id: String in _order:
		result.append(_definitions[id].duplicate(true))
	return result
func hub_ids() -> Array[String]: return _order.duplicate()
func placeholder_hub(id: String) -> Dictionary:
	return {"id": id, "display_name": id.capitalize(), "kind": "dimension", "backdrop_asset_id": "", "board_owner_id": id, "design_size": [720, 1280], "board_icon_rect": [600, 1168, 96, 96], "areas": [], "residents": [], "placeholder": true, "goal_text": "This dimension's hub is still in progress."}

func _has_exact_fields(value: Dictionary, expected: Array[String]) -> bool:
	if value.size() != expected.size():
		return false
	for field: String in expected:
		if not value.has(field):
			return false
	return true

func _valid_text(value: Variant, minimum: int, maximum: int) -> bool:
	return typeof(value) == TYPE_STRING and str(value).strip_edges().length() >= minimum \
		and str(value).strip_edges().length() <= maximum

func _valid_rect(value: Variant) -> bool:
	if typeof(value) != TYPE_ARRAY or (value as Array).size() != 4:
		return false
	for coordinate: Variant in value:
		if not _is_integer(coordinate):
			return false
	return int(value[2]) > 0 and int(value[3]) > 0

func _is_integer(value: Variant) -> bool:
	if typeof(value) == TYPE_INT:
		return true
	if typeof(value) != TYPE_FLOAT:
		return false
	return is_finite(value) and value == floor(value)

func _rect_from(value: Array) -> Rect2i:
	return Rect2i(int(value[0]), int(value[1]), int(value[2]), int(value[3]))

func _rect_inside_stage(rect: Rect2i) -> bool:
	return rect.position.x >= 0 and rect.position.y >= 0 \
		and rect.end.x <= DESIGN_SIZE.x and rect.end.y <= DESIGN_SIZE.y

func _area_by_id(areas: Array, area_id: String) -> Dictionary:
	for area: Dictionary in areas:
		if str(area.get("id", "")) == area_id:
			return area
	return {}

func _clear() -> void: _definitions.clear(); _order.clear(); error_message = ""
func _reject(message: String) -> bool: _clear(); error_message = message; return false
