extends RefCounted
class_name DialogueCatalog

# data/stories.json is a root JSON array of records distinguished by a required `kind` field:
# "chapter" (StoryChapter) or "scene" (StoryScene). Scenes are linear: next_scene_id is null
# or names exactly one known scene, and cycles are rejected. Cross-references to quests,
# upgrades, and other prerequisite targets are checked by ContentRegistry.

const DEFAULT_DATA_PATH: String = "res://data/stories.json"
const KIND_CHAPTER: String = "chapter"
const KIND_SCENE: String = "scene"
const MAX_CHAPTER_ORDER: int = 100000
const CHAPTER_REQUIRED: Array[String] = ["id", "dimension_id", "title", "chapter_order", "scene_ids"]
const CHAPTER_ALLOWED: Array[String] = [
	"kind", "id", "dimension_id", "title", "summary", "chapter_order", "scene_ids", "prerequisites", "unlock_rewards"
]
const SCENE_REQUIRED: Array[String] = [
	"id", "chapter_id", "location_id", "characters_present", "objective", "visual_composition",
	"expressions", "actions", "dialogue_lines", "player_interaction", "next_scene_id"
]
const SCENE_ALLOWED: Array[String] = [
	"kind", "id", "chapter_id", "location_id", "characters_present", "objective", "visual_composition",
	"expressions", "actions", "dialogue_lines", "player_interaction", "next_scene_id"
]
const LINE_ALLOWED: Array[String] = ["speaker_id", "text", "expression_id", "position", "action"]

var error_message: String = ""
var _chapters_by_id: Dictionary = {}
var _chapter_order: Array[String] = []
var _scenes_by_id: Dictionary = {}
var _scene_order: Array[String] = []


func load_from_file(
	dimension_catalog: DimensionCatalog, character_catalog: CharacterCatalog,
	location_catalog: LocationCatalog, path: String = DEFAULT_DATA_PATH
) -> bool:
	_clear()
	var result: Dictionary = ContentRegistry.read_json_file(path, "Story definition")
	if not bool(result["ok"]):
		return _reject(str(result["error"]))
	return load_definitions(result["data"], dimension_catalog, character_catalog, location_catalog)


func load_definitions(
	raw_definitions: Variant, dimension_catalog: DimensionCatalog,
	character_catalog: CharacterCatalog, location_catalog: LocationCatalog
) -> bool:
	_clear()
	if dimension_catalog == null or character_catalog == null or location_catalog == null:
		return _reject("Validated dimension, character, and location catalogs are required for story definitions.")
	if typeof(raw_definitions) != TYPE_ARRAY:
		return _reject("Story definitions must be a JSON array.")
	var raw_list: Array = raw_definitions
	var problem: String = _read_records(raw_list)
	if problem.is_empty():
		problem = _validate_chapters(dimension_catalog)
	if problem.is_empty():
		problem = _validate_scenes(character_catalog, location_catalog)
	if problem.is_empty():
		problem = _validate_next_scene_chains()
	if not problem.is_empty():
		return _reject(problem)
	error_message = ""
	return true


func has_chapter(chapter_id: String) -> bool:
	return _chapters_by_id.has(chapter_id)


func has_scene(scene_id: String) -> bool:
	return _scenes_by_id.has(scene_id)


func get_chapter(chapter_id: String) -> Dictionary:
	return _chapters_by_id[chapter_id].duplicate(true) if _chapters_by_id.has(chapter_id) else {}


func get_scene(scene_id: String) -> Dictionary:
	return _scenes_by_id[scene_id].duplicate(true) if _scenes_by_id.has(scene_id) else {}


func chapter_ids() -> Array[String]:
	return _chapter_order.duplicate()


func scene_ids() -> Array[String]:
	return _scene_order.duplicate()


func get_all_chapters() -> Array[Dictionary]:
	var chapters: Array[Dictionary] = []
	for chapter_id: String in _chapter_order:
		chapters.append(_chapters_by_id[chapter_id].duplicate(true))
	return chapters


func get_all_scenes() -> Array[Dictionary]:
	var scenes: Array[Dictionary] = []
	for scene_id: String in _scene_order:
		scenes.append(_scenes_by_id[scene_id].duplicate(true))
	return scenes


func _read_records(raw_list: Array) -> String:
	for index: int in range(raw_list.size()):
		if typeof(raw_list[index]) != TYPE_DICTIONARY:
			return "Story record %d must be an object." % index
		var record: Dictionary = raw_list[index]
		var kind: String = str(record.get("kind", ""))
		if kind != KIND_CHAPTER and kind != KIND_SCENE:
			return "Story record %d must have kind 'chapter' or 'scene'." % index
		var required: Array[String] = CHAPTER_REQUIRED if kind == KIND_CHAPTER else SCENE_REQUIRED
		for required_field: String in required:
			if not record.has(required_field):
				return "Story %s record %d is missing '%s'." % [kind, index, required_field]
		if not ContentRegistry.is_valid_id(record["id"]):
			return "Story %s record %d must have a lowercase snake_case id." % [kind, index]
		var record_id: String = str(record["id"])
		var by_id: Dictionary = _chapters_by_id if kind == KIND_CHAPTER else _scenes_by_id
		if by_id.has(record_id):
			return "Duplicate story %s ID '%s'." % [kind, record_id]
		by_id[record_id] = record.duplicate(true)
		if kind == KIND_CHAPTER:
			_chapter_order.append(record_id)
		else:
			_scene_order.append(record_id)
	return ""


func _validate_chapters(dimension_catalog: DimensionCatalog) -> String:
	var orders_by_dimension: Dictionary = {}
	for chapter_id: String in _chapter_order:
		var chapter: Dictionary = _chapters_by_id[chapter_id]
		var problem: String = _validate_chapter_fields(chapter_id, chapter, dimension_catalog)
		if not problem.is_empty():
			return problem
		chapter["chapter_order"] = int(chapter["chapter_order"])
		if not chapter.has("prerequisites"):
			chapter["prerequisites"] = []
		var normalized_prerequisites: Array = []
		for record: Dictionary in chapter["prerequisites"]:
			normalized_prerequisites.append(Prerequisite.normalized(record))
		chapter["prerequisites"] = normalized_prerequisites
		var order_key: String = "%s:%d" % [chapter["dimension_id"], chapter["chapter_order"]]
		if orders_by_dimension.has(order_key):
			return "Story chapters '%s' and '%s' share chapter_order %d in '%s'." % [
				orders_by_dimension[order_key], chapter_id, chapter["chapter_order"], chapter["dimension_id"]
			]
		orders_by_dimension[order_key] = chapter_id
	return ""


func _validate_chapter_fields(chapter_id: String, chapter: Dictionary, dimension_catalog: DimensionCatalog) -> String:
	for key: Variant in chapter:
		if not CHAPTER_ALLOWED.has(str(key)):
			return "Story chapter '%s' has unsupported field '%s'." % [chapter_id, str(key)]
	if not ContentRegistry.is_valid_id(chapter["dimension_id"]) or not dimension_catalog.has_dimension(str(chapter["dimension_id"])):
		return "Story chapter '%s' references unknown dimension '%s'." % [chapter_id, str(chapter["dimension_id"])]
	if ContentRegistry.text_field(chapter, "title").is_empty():
		return "Story chapter '%s' must have a non-empty title." % chapter_id
	if not ContentRegistry.invalid_text_field(chapter, ["summary"]).is_empty():
		return "Story chapter '%s' summary must be text." % chapter_id
	if ContentRegistry.bounded_integer(chapter["chapter_order"], 1, MAX_CHAPTER_ORDER) < 0:
		return "Story chapter '%s' chapter_order must be a positive integer." % chapter_id
	if not ContentRegistry.invalid_id_list_field(chapter, ["scene_ids"]).is_empty():
		return "Story chapter '%s' scene_ids must be an array of unique stable IDs." % chapter_id
	for scene_id: String in chapter["scene_ids"]:
		if not _scenes_by_id.has(scene_id):
			return "Story chapter '%s' references unknown scene '%s'." % [chapter_id, scene_id]
		if _scenes_by_id[scene_id].get("chapter_id") != chapter_id:
			return "Story scene '%s' is listed by chapter '%s' but belongs to another chapter." % [scene_id, chapter_id]
	if chapter.has("prerequisites"):
		var problem: String = Prerequisite.validate_list(chapter["prerequisites"])
		if not problem.is_empty():
			return "Story chapter '%s': %s" % [chapter_id, problem]
	if chapter.has("unlock_rewards") and not ContentRegistry.is_object_array(chapter["unlock_rewards"]):
		return "Story chapter '%s' unlock_rewards must be an array of objects." % chapter_id
	return ""


func _validate_scenes(character_catalog: CharacterCatalog, location_catalog: LocationCatalog) -> String:
	for scene_id: String in _scene_order:
		var scene: Dictionary = _scenes_by_id[scene_id]
		var problem: String = _validate_scene_fields(scene_id, scene, location_catalog)
		if problem.is_empty():
			problem = _validate_cast(scene_id, scene, character_catalog)
		if problem.is_empty():
			problem = _validate_lines(scene_id, scene["dialogue_lines"], character_catalog)
		if not problem.is_empty():
			return problem
		var next_value: Variant = scene["next_scene_id"]
		if next_value != null and not _scenes_by_id.has(str(next_value)):
			return "Story scene '%s' references unknown next scene '%s'." % [scene_id, str(next_value)]
	return ""


func _validate_scene_fields(scene_id: String, scene: Dictionary, location_catalog: LocationCatalog) -> String:
	for key: Variant in scene:
		if not SCENE_ALLOWED.has(str(key)):
			return "Story scene '%s' has unsupported field '%s'." % [scene_id, str(key)]
	var chapter_id: String = str(scene["chapter_id"])
	if not _chapters_by_id.has(chapter_id):
		return "Story scene '%s' references unknown chapter '%s'." % [scene_id, chapter_id]
	if not (_chapters_by_id[chapter_id]["scene_ids"] as Array).has(scene_id):
		return "Story scene '%s' is not listed in chapter '%s' scene_ids." % [scene_id, chapter_id]
	if not ContentRegistry.is_valid_id(scene["location_id"]) or not location_catalog.has_location(str(scene["location_id"])):
		return "Story scene '%s' references unknown location '%s'." % [scene_id, str(scene["location_id"])]
	for text_field: String in ["objective", "visual_composition"]:
		if ContentRegistry.text_field(scene, text_field).is_empty():
			return "Story scene '%s' must have non-empty %s." % [scene_id, text_field]
	if typeof(scene["player_interaction"]) != TYPE_STRING:
		return "Story scene '%s' player_interaction must be text." % scene_id
	for list_field: String in ["expressions", "actions"]:
		if not ContentRegistry.is_string_array(scene[list_field]):
			return "Story scene '%s' %s must be an array of strings." % [scene_id, list_field]
	var next_value: Variant = scene["next_scene_id"]
	if next_value != null and not ContentRegistry.is_valid_id(next_value):
		return "Story scene '%s' next_scene_id must be a scene ID or null." % scene_id
	if next_value != null and str(next_value) == scene_id:
		return "Story scene '%s' cannot be its own next scene." % scene_id
	return ""


func _validate_cast(scene_id: String, scene: Dictionary, character_catalog: CharacterCatalog) -> String:
	if not ContentRegistry.invalid_id_list_field(scene, ["characters_present"]).is_empty():
		return "Story scene '%s' characters_present must be an array of unique stable IDs." % scene_id
	for character_id: String in scene["characters_present"]:
		if not character_catalog.has_character(character_id):
			return "Story scene '%s' references unknown character '%s'." % [scene_id, character_id]
	return ""


func _validate_lines(scene_id: String, raw_lines: Variant, character_catalog: CharacterCatalog) -> String:
	if typeof(raw_lines) != TYPE_ARRAY:
		return "Story scene '%s' dialogue_lines must be an array." % scene_id
	var lines: Array = raw_lines
	for index: int in range(lines.size()):
		if typeof(lines[index]) != TYPE_DICTIONARY:
			return "Story scene '%s' dialogue line %d must be an object." % [scene_id, index]
		var line: Dictionary = lines[index]
		for key: Variant in line:
			if not LINE_ALLOWED.has(str(key)):
				return "Story scene '%s' dialogue line %d has unsupported field '%s'." % [scene_id, index, str(key)]
		var speaker_value: Variant = line.get("speaker_id")
		if not ContentRegistry.is_valid_id(speaker_value) or not character_catalog.has_character(str(speaker_value)):
			return "Story scene '%s' dialogue line %d has unknown speaker '%s'." % [scene_id, index, str(speaker_value)]
		if ContentRegistry.text_field(line, "text").is_empty():
			return "Story scene '%s' dialogue line %d must have non-empty text." % [scene_id, index]
		if not ContentRegistry.invalid_text_field(line, ["position", "action"]).is_empty():
			return "Story scene '%s' dialogue line %d position and action must be text." % [scene_id, index]
		if line.has("expression_id"):
			var expression_id: String = str(line["expression_id"])
			if not character_catalog.has_expression(str(speaker_value), expression_id):
				return "Story scene '%s' dialogue line %d uses unknown expression '%s' for '%s'." % [
					scene_id, index, expression_id, str(speaker_value)
				]
	return ""


func _validate_next_scene_chains() -> String:
	for scene_id: String in _scene_order:
		var seen: Dictionary = {}
		var current: String = scene_id
		while not current.is_empty():
			if seen.has(current):
				return "Story scene chain contains a cycle at '%s'." % current
			seen[current] = true
			var following: Variant = _scenes_by_id[current]["next_scene_id"]
			current = "" if following == null else str(following)
	return ""


func _clear() -> void:
	_chapters_by_id.clear()
	_chapter_order.clear()
	_scenes_by_id.clear()
	_scene_order.clear()
	error_message = ""


func _reject(message: String) -> bool:
	_clear()
	error_message = message
	return false
