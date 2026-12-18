extends RefCounted
class_name ContentRegistry

# Loads every catalog listed in data/content_manifest.json (never by scanning a directory),
# validates the manifest exactly, and checks references between catalogs. Also hosts the
# shared stable-ID and field helpers the individual catalogs use.

const DEFAULT_MANIFEST_PATH: String = "res://data/content_manifest.json"
const NURSERY_OWNER_ID: String = "nursery"
const DATA_PREFIX: String = "res://data/"
const SPECIES_PREFIX: String = "res://data/botanicals/"
const JSON_SUFFIX: String = ".json"
const MAX_MANIFEST_VERSION: int = 1000000
const SINGLE_PATH_FIELDS: Array[String] = [
	"dimensions", "characters", "stories", "botanical_families", "items", "generators", "orders",
	"quests", "collectibles", "nursery_upgrades", "locations", "assets"
]
const OPTIONAL_PATH_FIELDS: Array[String] = ["hubs", "goals", "introductions"]
const SPECIES_FIELD: String = "botanical_species"
const VERSION_FIELD: String = "manifest_version"

var error_message: String = ""
var manifest_version: int = 0
var items: ItemCatalog = ItemCatalog.new()
var generators: GeneratorCatalog = GeneratorCatalog.new()
var orders: OrderCatalog = OrderCatalog.new()
var assets: AssetManifest = AssetManifest.new()
var dimensions: DimensionCatalog = DimensionCatalog.new()
var locations: LocationCatalog = LocationCatalog.new()
var characters: CharacterCatalog = CharacterCatalog.new()
var botanicals: BotanicalCatalog = BotanicalCatalog.new()
var dialogue: DialogueCatalog = DialogueCatalog.new()
var quests: QuestCatalog = QuestCatalog.new()
var collectibles: CollectibleCatalog = CollectibleCatalog.new()
var nursery: NurseryCatalog = NurseryCatalog.new()
var hubs: HubCatalog = HubCatalog.new()
var goals: GoalCatalog = GoalCatalog.new()
var introductions: IntroductionCatalog = IntroductionCatalog.new()
var exclusivity: DimensionExclusivity = DimensionExclusivity.new()
var _raw_orders: Array = []


# Stable gameplay IDs are lowercase snake_case: ^[a-z][a-z0-9_]*$.
static func is_valid_id(value: Variant) -> bool:
	if typeof(value) != TYPE_STRING:
		return false
	var text: String = str(value)
	if text.is_empty() or text.unicode_at(0) < 97 or text.unicode_at(0) > 122:
		return false
	for position: int in range(1, text.length()):
		var code: int = text.unicode_at(position)
		var is_lower: bool = code >= 97 and code <= 122
		var is_digit: bool = code >= 48 and code <= 57
		if not is_lower and not is_digit and code != 95:
			return false
	return true


# Returns -1 when value is not an integer within [minimum, maximum].
static func bounded_integer(value: Variant, minimum: int, maximum: int) -> int:
	if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
		return -1
	var number: float = float(value)
	if not is_finite(number) or number != floor(number):
		return -1
	if number < float(minimum) or number > float(maximum):
		return -1
	return int(number)


static func text_field(definition: Dictionary, field: String) -> String:
	var value: Variant = definition.get(field)
	if typeof(value) != TYPE_STRING:
		return ""
	return str(value).strip_edges()


static func is_string_array(value: Variant) -> bool:
	if typeof(value) != TYPE_ARRAY:
		return false
	for entry: Variant in value:
		if typeof(entry) != TYPE_STRING:
			return false
	return true


static func is_object_array(value: Variant) -> bool:
	if typeof(value) != TYPE_ARRAY:
		return false
	for entry: Variant in value:
		if typeof(entry) != TYPE_DICTIONARY:
			return false
	return true


# The invalid_* helpers return the name of the first offending field, or "" when all are fine.
# Absent optional fields are fine.
static func invalid_id_list_field(definition: Dictionary, fields: Array[String]) -> String:
	for field: String in fields:
		if not definition.has(field):
			continue
		if typeof(definition[field]) != TYPE_ARRAY:
			return field
		var seen: Dictionary = {}
		for entry: Variant in definition[field]:
			if not is_valid_id(entry) or seen.has(str(entry)):
				return field
			seen[str(entry)] = true
	return ""


static func invalid_id_field(definition: Dictionary, fields: Array[String], required: bool) -> String:
	for field: String in fields:
		if not definition.has(field):
			if required:
				return field
			continue
		if definition[field] == null and not required:
			continue
		if not is_valid_id(definition[field]):
			return field
	return ""


static func invalid_text_field(definition: Dictionary, fields: Array[String]) -> String:
	for field: String in fields:
		if definition.has(field) and typeof(definition[field]) != TYPE_STRING:
			return field
	return ""


static func invalid_text_or_list_field(definition: Dictionary, fields: Array[String]) -> String:
	for field: String in fields:
		if definition.has(field) and typeof(definition[field]) != TYPE_STRING and not is_string_array(definition[field]):
			return field
	return ""


# Returns {"ok": bool, "data": Variant, "error": String}.
static func read_json_file(path: String, label: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "data": null, "error": "%s file does not exist: %s" % [label, path]}
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {
			"ok": false, "data": null,
			"error": "Could not open %s file %s: %s" % [label.to_lower(), path, error_string(FileAccess.get_open_error())]
		}
	var json_text: String = file.get_as_text()
	file.close()
	var parser: JSON = JSON.new()
	if parser.parse(json_text) != OK:
		return {
			"ok": false, "data": null,
			"error": "Could not parse %s file %s at line %d: %s"
			% [label.to_lower(), path, parser.get_error_line(), parser.get_error_message()]
		}
	return {"ok": true, "data": parser.data, "error": ""}


func load_from_file(manifest_path: String = DEFAULT_MANIFEST_PATH) -> bool:
	_clear()
	var manifest_result: Dictionary = read_json_file(manifest_path, "Content manifest")
	if not bool(manifest_result["ok"]):
		return _reject(str(manifest_result["error"]))
	var problem: String = validate_manifest(manifest_result["data"], true)
	if not problem.is_empty():
		return _reject(problem)
	var manifest: Dictionary = manifest_result["data"]
	var raw_content: Dictionary = {}
	for field: String in SINGLE_PATH_FIELDS:
		var file_result: Dictionary = read_json_file(str(manifest[field]), "Content catalog '%s'" % field)
		if not bool(file_result["ok"]):
			return _reject(str(file_result["error"]))
		raw_content[field] = file_result["data"]
	for field: String in OPTIONAL_PATH_FIELDS:
		if manifest.has(field):
			var file_result: Dictionary = read_json_file(str(manifest[field]), "Content catalog '%s'" % field)
			if not bool(file_result["ok"]):
				return _reject(str(file_result["error"]))
			raw_content[field] = file_result["data"]
	var species_lists: Array = []
	for species_path: Variant in manifest[SPECIES_FIELD]:
		var species_result: Dictionary = read_json_file(str(species_path), "Botanical species")
		if not bool(species_result["ok"]):
			return _reject(str(species_result["error"]))
		species_lists.append(species_result["data"])
	raw_content[SPECIES_FIELD] = species_lists
	if not load_content(raw_content):
		return false
	manifest_version = int(manifest[VERSION_FIELD])
	return true


# Exact ContentManifest validation. Returns "" when valid. With check_files, every listed
# path must also exist.
func validate_manifest(raw_manifest: Variant, check_files: bool = false) -> String:
	if typeof(raw_manifest) != TYPE_DICTIONARY:
		return "Content manifest must be a JSON object."
	var manifest: Dictionary = raw_manifest
	for key: Variant in manifest:
		if str(key) != VERSION_FIELD and str(key) != SPECIES_FIELD and not SINGLE_PATH_FIELDS.has(str(key)) and not OPTIONAL_PATH_FIELDS.has(str(key)):
			return "Content manifest has unsupported field '%s'." % str(key)
	for field: String in [VERSION_FIELD, SPECIES_FIELD] + SINGLE_PATH_FIELDS:
		if not manifest.has(field):
			return "Content manifest is missing '%s'." % field
	if bounded_integer(manifest[VERSION_FIELD], 1, MAX_MANIFEST_VERSION) < 0:
		return "Content manifest manifest_version must be a positive integer."

	var listed_paths: Dictionary = {}
	for field: String in SINGLE_PATH_FIELDS:
		var problem: String = _register_path(field, manifest[field], DATA_PREFIX, listed_paths, check_files)
		if not problem.is_empty():
			return problem
	for field: String in OPTIONAL_PATH_FIELDS:
		if manifest.has(field):
			var problem: String = _register_path(field, manifest[field], DATA_PREFIX, listed_paths, check_files)
			if not problem.is_empty():
				return problem
	if typeof(manifest[SPECIES_FIELD]) != TYPE_ARRAY or (manifest[SPECIES_FIELD] as Array).is_empty():
		return "Content manifest botanical_species must be a non-empty array of paths."
	for species_path: Variant in manifest[SPECIES_FIELD]:
		var problem: String = _register_path(SPECIES_FIELD, species_path, SPECIES_PREFIX, listed_paths, check_files)
		if not problem.is_empty():
			return problem
	return ""


# Loads and cross-validates already-parsed content. raw_content uses the manifest field names
# as keys, and botanical_species holds one raw array per species file.
func load_content(raw_content: Dictionary) -> bool:
	_clear()
	for field: String in SINGLE_PATH_FIELDS + [SPECIES_FIELD]:
		if not raw_content.has(field):
			return _reject("Content is missing '%s'." % field)
	var problem: String = _load_legacy_catalogs(raw_content)
	if problem.is_empty():
		problem = _load_new_catalogs(raw_content)
	if problem.is_empty():
		problem = _validate_references()
	if problem.is_empty():
		problem = _validate_exclusivity()
	if problem.is_empty():
		problem = _validate_unlock_graph()
	if problem.is_empty():
		var missing: Array[String] = assets.missing_production_files()
		if not missing.is_empty():
			problem = "Asset '%s' is integrated but its production file is missing." % missing[0]
	if not problem.is_empty():
		return _reject(problem)
	error_message = ""
	return true


func _register_path(field: String, value: Variant, prefix: String, listed: Dictionary, check_files: bool) -> String:
	if typeof(value) != TYPE_STRING:
		return "Content manifest %s must be a res:// path." % field
	var path: String = str(value)
	var is_json_path: bool = path.begins_with(prefix) and path.ends_with(JSON_SUFFIX) \
		and path.length() > prefix.length() + JSON_SUFFIX.length()
	if not is_json_path or path.contains("..") or path.contains("\\") or path.trim_prefix("res://").contains("//"):
		return "Content manifest %s path '%s' must be a %s...%s path." % [field, path, prefix, JSON_SUFFIX]
	if listed.has(path):
		return "Content manifest lists '%s' more than once (%s and %s)." % [path, listed[path], field]
	listed[path] = field
	if check_files and not FileAccess.file_exists(path):
		return "Content manifest %s file does not exist: %s" % [field, path]
	return ""


func _load_legacy_catalogs(raw_content: Dictionary) -> String:
	for field: String in ["items", "generators", "orders"]:
		var bad_id: String = _first_invalid_record_id(raw_content[field])
		if not bad_id.is_empty():
			return "Content catalog '%s' has an ID that is not lowercase snake_case: '%s'." % [field, bad_id]
	if not items.load_definitions(raw_content["items"]):
		return items.error_message
	if not generators.load_definitions(raw_content["generators"], items):
		return generators.error_message
	if not orders.load_definitions(raw_content["orders"], items):
		return orders.error_message
	_raw_orders = (raw_content["orders"] as Array).duplicate(true)
	return ""


func _load_new_catalogs(raw_content: Dictionary) -> String:
	if not assets.load_definitions(raw_content["assets"]):
		return assets.error_message
	if not dimensions.load_definitions(raw_content["dimensions"]):
		return dimensions.error_message
	if not locations.load_definitions(raw_content["locations"], dimensions):
		return locations.error_message
	if not characters.load_definitions(raw_content["characters"], dimensions):
		return characters.error_message
	if not botanicals.load_definitions(
		raw_content["botanical_families"], raw_content[SPECIES_FIELD], dimensions, items, generators
	):
		return botanicals.error_message
	if not dialogue.load_definitions(raw_content["stories"], dimensions, characters, locations):
		return dialogue.error_message
	if not quests.load_definitions(raw_content["quests"], dimensions, characters):
		return quests.error_message
	if not collectibles.load_definitions(raw_content["collectibles"], dimensions):
		return collectibles.error_message
	if not nursery.load_definitions(raw_content["nursery_upgrades"]):
		return nursery.error_message
	if raw_content.has("hubs"):
		if not hubs.load_definitions(raw_content["hubs"]): return hubs.error_message
	if raw_content.has("goals"):
		if not goals.load_definitions(raw_content["goals"]): return goals.error_message
	if raw_content.has("introductions"):
		if not introductions.load_definitions(raw_content["introductions"]): return introductions.error_message
	return ""


func _first_invalid_record_id(raw_definitions: Variant) -> String:
	if typeof(raw_definitions) != TYPE_ARRAY:
		return ""
	for record: Variant in raw_definitions:
		if typeof(record) == TYPE_DICTIONARY and not is_valid_id((record as Dictionary).get("id")):
			return str((record as Dictionary).get("id"))
	return ""


func _validate_references() -> String:
	var problem: String = _check_orders()
	for dimension: Dictionary in dimensions.get_all_definitions():
		problem = _first_problem(problem, _check_dimension(dimension))
	for character: Dictionary in characters.get_all_definitions():
		problem = _first_problem(problem, _check_character(character))
	for family: Dictionary in botanicals.get_all_families():
		problem = _first_problem(problem, _check_family(family))
	for species: Dictionary in botanicals.get_all_species():
		problem = _first_problem(problem, _check_species(species))
	for location: Dictionary in locations.get_all_definitions():
		problem = _first_problem(problem, _check_references("Location '%s'" % location["id"], location, {"background_asset_id": "asset"}))
	for chapter: Dictionary in dialogue.get_all_chapters():
		problem = _first_problem(problem, _check_prerequisites("Story chapter '%s'" % chapter["id"], chapter["prerequisites"]))
	for quest: Dictionary in quests.get_all_definitions():
		problem = _first_problem(problem, _check_quest(quest))
	for collectible: Dictionary in collectibles.get_all_definitions():
		problem = _first_problem(problem, _check_collectible(collectible))
	for upgrade: Dictionary in nursery.get_all_definitions():
		problem = _first_problem(problem, _check_upgrade(upgrade))
	for hub: Dictionary in hubs.get_all_definitions():
		problem = _first_problem(problem, _check_hub(hub))
	for goal: Dictionary in goals.get_all_definitions():
		problem = _first_problem(problem, _check_goal(goal))
	problem = _first_problem(problem, _check_order_gating())
	return problem


func _first_problem(current: String, candidate: String) -> String:
	return current if not current.is_empty() else candidate


# Dimension exclusivity: a generator's output must be native to the dimension that lists or
# declares it, and a dimension_board order may only require items native to its dimension_id.
# Quest rewards are Marks only, which QuestCatalog already enforces. A nursery_tray order may
# require items from any dimension (the tray holds items sent through outbound crates).
func _validate_exclusivity() -> String:
	var nursery_has_board_content: bool = hubs.has_hub(WorldState.DEFAULT_HUB_ID)
	if not nursery_has_board_content:
		for order: Dictionary in _raw_orders:
			if str(order.get("dimension_id", "")) == WorldState.DEFAULT_HUB_ID:
				nursery_has_board_content = true
				break
	var home_hub_id: String = WorldState.DEFAULT_HUB_ID if nursery_has_board_content else ""
	exclusivity = DimensionExclusivity.build(botanicals, items, generators, home_hub_id)
	var problem: String = _check_generator_exclusivity()
	return problem if not problem.is_empty() else _check_order_exclusivity()


func _check_generator_exclusivity() -> String:
	for generator_id: String in generators.generator_ids():
		var definition: Dictionary = generators.get_definition(generator_id)
		var declared: String = str(definition["dimension_id"])
		if not declared.is_empty() and not dimensions.has_dimension(declared):
			return "Generator '%s' references unknown dimension '%s'." % [generator_id, declared]
		var owners: Array[String] = []
		if not declared.is_empty():
			owners.append(declared)
		for dimension: Dictionary in dimensions.get_all_definitions():
			if not (dimension.get("generator_ids", []) as Array).has(generator_id):
				continue
			var owner_id: String = str(dimension["id"])
			if not declared.is_empty() and declared != owner_id:
				return "Generator '%s' declares dimension '%s' but dimension '%s' lists it." % [generator_id, declared, owner_id]
			if not owners.has(owner_id):
				owners.append(owner_id)
		for owner_id: String in owners:
			if not exclusivity.is_native(str(definition["output_item_id"]), owner_id):
				return "Generator '%s' output '%s' is not native to dimension '%s'." % [
					generator_id, str(definition["output_item_id"]), owner_id
				]
	return ""


func _check_order_exclusivity() -> String:
	for raw_order: Variant in _raw_orders:
		var order: Dictionary = raw_order
		var dimension_id: String = str(order["dimension_id"]) if order.get("dimension_id") != null else ""
		if dimension_id.is_empty() or str(order.get("delivery_location", OrderCatalog.DELIVERY_BOARD)) == OrderCatalog.DELIVERY_TRAY:
			continue
		for item_id: Variant in order["required_items"]:
			if not exclusivity.is_native(str(item_id), dimension_id):
				return "Order '%s' requires item '%s' that is not native to dimension '%s'." % [
					str(order["id"]), str(item_id), dimension_id
				]
	return ""


# Structured progression reachability report (see ProgressionReachability): "errors" must fail
# validation, "known_unreachable" lines describe content the authored Marks cannot reach yet.
func reachability_report() -> Dictionary:
	return ProgressionReachability.analyze(ProgressionReachability.model_from_registry(self))


# Dimensions that own no native items yet and so use the default placeholder generator.
func placeholder_dimension_ids() -> Array[String]:
	var result: Array[String] = []
	for dimension_id: String in dimensions.dimension_ids():
		if not exclusivity.is_enforced(dimension_id):
			result.append(dimension_id)
	return result


func _check_orders() -> String:
	for raw_order: Variant in _raw_orders:
		var order: Dictionary = raw_order
		var references: Dictionary = order.duplicate(true)
		references.erase("dimension_id")
		var problem: String = _check_references(
			"Order '%s'" % order["id"], references, {"requester_character_id": "character"}
		)
		if not problem.is_empty():
			return problem
		var dimension_id: Variant = order.get("dimension_id")
		if dimension_id != null and str(dimension_id) != WorldState.DEFAULT_HUB_ID and not dimensions.has_dimension(str(dimension_id)):
			return "Order '%s' references unknown dimension or hub '%s'." % [str(order["id"]), str(dimension_id)]
	return ""


func _check_dimension(dimension: Dictionary) -> String:
	return _check_references("Dimension '%s'" % dimension["id"], dimension, {
		"plant_family_ids": "family", "character_ids": "character", "generator_ids": "generator",
		"item_chain_ids": "merge_chain", "order_ids": "order", "quest_ids": "quest",
		"collectible_ids": "collectible", "story_chapter_ids": "chapter",
		"environment_asset_id": "asset", "icon_asset_id": "asset"
	})


func _check_character(character: Dictionary) -> String:
	return _check_references("Character '%s'" % character["id"], character, {
		"introduction_scene_id": "scene", "example_dialogue_ids": "scene", "quest_ids": "quest",
		"order_ids": "order", "portrait_asset_id": "asset", "sprite_asset_id": "asset"
	})


func _check_family(family: Dictionary) -> String:
	return _check_references("Botanical family '%s'" % family["id"], family, {
		"seed_asset_id": "asset", "growth_stage_ids": "asset", "character_ids": "character"
	})


func _check_species(species: Dictionary) -> String:
	return _check_references("Botanical species '%s'" % species["id"], species, {
		"growth_stage_ids": "asset", "character_ids": "character", "order_ids": "order",
		"quest_ids": "quest", "discovery_asset_ids": "asset"
	})


func _check_quest(quest: Dictionary) -> String:
	var owner: String = "Quest '%s'" % quest["id"]
	var problem: String = _check_references(owner, quest, {"related_order_ids": "order", "related_story_scene_ids": "scene"})
	if problem.is_empty():
		problem = _check_prerequisites(owner, quest["prerequisites"])
	var target_kinds: Dictionary = {
		"fulfill_order": "order", "produce_item": "item", "merge_to_item": "item", "complete_scene": "scene"
	}
	for objective: Dictionary in quest["objectives"]:
		if problem.is_empty():
			problem = _check_reference(owner, "objective target_id", str(target_kinds[objective["type"]]), objective["target_id"])
	return problem


func _check_collectible(collectible: Dictionary) -> String:
	var owner: String = "Collectible '%s'" % collectible["id"]
	var problem: String = _check_references(owner, collectible, {"art_asset_id": "asset"})
	var condition: Dictionary = collectible["unlock_condition"]
	if not problem.is_empty():
		return problem
	if condition["type"] == CollectibleCatalog.DISCOVER_ITEM:
		return _check_reference(owner, "unlock_condition target_id", "item", condition["target_id"])
	return _check_prerequisites(owner, [condition])


func _check_upgrade(upgrade: Dictionary) -> String:
	var owner: String = "Nursery upgrade '%s'" % upgrade["id"]
	var problem: String = _check_references(owner, upgrade, {"visual_asset_state_id": "asset", "narrative_scene_id": "scene"})
	if not problem.is_empty():
		return problem
	problem = _check_prerequisites(owner, upgrade["prerequisites"])
	if not problem.is_empty() or not upgrade.has("hub_id"):
		return problem
	var hub: Dictionary = hubs.get_definition(str(upgrade["hub_id"]))
	if hub.is_empty():
		return "%s references unknown authored hub '%s'." % [owner, str(upgrade["hub_id"])]
	var area: Dictionary = _hub_area(hub, str(upgrade["area_id"]))
	if area.is_empty():
		return "%s references unknown area '%s'." % [owner, str(upgrade["area_id"])]
	if str(area.get("feature_id", "")) != str(upgrade["feature_id"]):
		return "%s feature_id does not match hub area '%s'." % [owner, str(upgrade["area_id"])]
	for effect: Dictionary in upgrade.get("effects", []):
		problem = _check_upgrade_effect(owner, effect)
		if not problem.is_empty():
			return problem
	return ""


func _check_upgrade_effect(owner: String, effect: Dictionary) -> String:
	match str(effect.get("type", "")):
		"generator_extra_output":
			return _check_reference(owner, "effect generator_id", "generator", effect.get("generator_id"))
		"unlock_orders":
			return _check_reference(owner, "effect chain_id", "order", effect.get("chain_id"))
		"unlock_gateway":
			return _check_reference(owner, "effect target_id", "dimension", effect.get("target_id"))
		"reveal_character":
			return _check_reference(owner, "effect target_id", "character", effect.get("target_id"))
	return ""


func _check_hub(hub: Dictionary) -> String:
	var owner: String = "Hub '%s'" % hub["id"]
	if str(hub["id"]) != NURSERY_OWNER_ID and not dimensions.has_dimension(str(hub["id"])):
		return "%s id must be nursery or an existing dimension." % owner
	var backdrop: Dictionary = assets.get_entry(str(hub["backdrop_asset_id"]))
	if backdrop.is_empty():
		return "%s references unknown backdrop asset '%s'." % [owner, str(hub["backdrop_asset_id"])]
	var backdrop_category: String = str(backdrop.get("category", ""))
	if backdrop_category not in ["environment", "hub_backdrop"]:
		return "%s backdrop_asset_id must reference an environment or hub_backdrop asset." % owner
	for area: Dictionary in hub["areas"]:
		var area_id: String = str(area["id"])
		for state_id: Variant in area["pieces"]:
			var asset_id: String = str(area["pieces"][state_id])
			var piece: Dictionary = assets.get_entry(asset_id)
			if piece.is_empty():
				return "%s area '%s' references unknown piece asset '%s'." % [owner, area_id, asset_id]
			if str(piece.get("category", "")) != "hub_piece":
				return "%s area '%s' piece '%s' must use the hub_piece category." % [owner, area_id, asset_id]
			if str(piece.get("entity_id", "")) != "%s_%s" % [hub["id"], area_id]:
				return "%s area '%s' piece '%s' has the wrong entity_id." % [owner, area_id, asset_id]
		if area.get("feature_id") != null and not _has_hub_feature(
			str(hub["id"]), str(area["id"]), str(area["feature_id"])
		):
			return "%s area '%s' references an unknown feature." % [owner, area_id]
	for resident: Dictionary in hub["residents"]:
		var character_id: String = str(resident["character_id"])
		var character: Dictionary = characters.get_definition(character_id)
		if character.is_empty():
			return "%s resident references unknown character '%s'." % [owner, character_id]
		if str(character.get("portrait_asset_id", "")).is_empty() \
				and str(character.get("sprite_asset_id", "")).is_empty():
			return "%s resident character '%s' has no portrait or sprite asset." % [owner, character_id]
		if resident.get("scene_id") != null and not dialogue.has_scene(str(resident["scene_id"])):
			return "%s resident references unknown scene '%s'." % [owner, str(resident["scene_id"])]
		var problem: String = _check_prerequisites(owner, resident["visible_when"])
		if not problem.is_empty():
			return problem
	return ""


func _check_goal(goal: Dictionary) -> String:
	var owner: String = "Goal '%s'" % goal["id"]
	var hub: Dictionary = hubs.get_definition(str(goal["hub_id"]))
	if hub.is_empty():
		return "%s references unknown authored hub '%s'." % [owner, str(goal["hub_id"])]
	var area_id: Variant = goal.get("highlight_area_id")
	if area_id != null and _hub_area(hub, str(area_id)).is_empty():
		return "%s references unknown highlight area '%s'." % [owner, str(area_id)]
	var scene_id: Variant = goal.get("offer_scene_id")
	if scene_id != null and not dialogue.has_scene(str(scene_id)):
		return "%s references unknown offer scene '%s'." % [owner, str(scene_id)]
	var problem: String = _check_prerequisites(owner, goal["reveal_when"])
	return problem if not problem.is_empty() else _check_prerequisites(owner, [goal["completed_when"]])


func _check_order_gating() -> String:
	for order_id: String in orders.order_ids():
		var order: Dictionary = orders.get_definition(order_id)
		var upgrade_id: String = str(order.get("requires_upgrade_id", ""))
		if upgrade_id.is_empty():
			continue
		if not nursery.has_upgrade(upgrade_id):
			return "Order '%s' requires unknown upgrade '%s'." % [order_id, upgrade_id]
		var chain: Array[String] = _order_chain(str(order.get("dimension_id", "")))
		var gated_index: int = chain.find(order_id)
		var gated_chain: Array[String] = []
		if gated_index >= 0:
			for chain_id: String in chain.slice(gated_index):
				gated_chain.append(chain_id)
		else:
			gated_chain.append(order_id)
		if _upgrade_chain_needs_order(upgrade_id, gated_chain, {}):
			return "Order '%s' waits on an upgrade that requires an order in the same chain." % order_id
	return ""


func _upgrade_chain_needs_order(upgrade_id: String, chain: Array[String], seen: Dictionary) -> bool:
	if seen.has(upgrade_id):
		return false
	seen[upgrade_id] = true
	var upgrade: Dictionary = nursery.get_definition(upgrade_id)
	for prerequisite: Dictionary in upgrade.get("prerequisites", []):
		if prerequisite.get("type") == Prerequisite.TYPE_COMPLETED_ORDER \
				and chain.has(str(prerequisite.get("target_id", ""))):
			return true
		if prerequisite.get("type") == Prerequisite.TYPE_INSTALLED_UPGRADE \
				and _upgrade_chain_needs_order(str(prerequisite.get("target_id", "")), chain, seen):
			return true
	return false


func _order_chain(dimension_id: String) -> Array[String]:
	var result: Array[String] = []
	var current: String = orders.initial_order_id(dimension_id)
	var seen: Dictionary = {}
	while not current.is_empty() and not seen.has(current):
		seen[current] = true
		result.append(current)
		var replacement: Variant = orders.get_definition(current).get("replacement_order_id")
		current = "" if replacement == null else str(replacement)
	return result


func _hub_area(hub: Dictionary, area_id: String) -> Dictionary:
	for area: Dictionary in hub.get("areas", []):
		if str(area.get("id", "")) == area_id:
			return area
	return {}


func _has_hub_feature(hub_id: String, area_id: String, feature_id: String) -> bool:
	for upgrade: Dictionary in nursery.get_all_definitions():
		if upgrade.get("hub_id") == hub_id and upgrade.get("area_id") == area_id \
				and upgrade.get("feature_id") == feature_id:
			return true
	return false


func _check_prerequisites(owner: String, records: Array) -> String:
	for record: Dictionary in records:
		var target: Dictionary = Prerequisite.target_of(record)
		if target.is_empty():
			continue
		var kind: String = _prerequisite_kind(str(target["type"]))
		var problem: String = _check_reference(owner, "prerequisite target_id", kind, target["id"])
		if not problem.is_empty():
			return problem
	return ""


func _prerequisite_kind(prerequisite_type: String) -> String:
	match prerequisite_type:
		Prerequisite.TYPE_COMPLETED_QUEST:
			return "quest"
		Prerequisite.TYPE_COMPLETED_SCENE:
			return "scene"
		Prerequisite.TYPE_COMPLETED_ORDER:
			return "order"
		Prerequisite.TYPE_INSTALLED_UPGRADE:
			return "upgrade"
	return "dimension"


# fields maps a definition field to the kind of ID it must reference; null or absent is skipped.
func _check_references(owner: String, definition: Dictionary, fields: Dictionary) -> String:
	for field: String in fields:
		var value: Variant = definition.get(field)
		if value == null:
			continue
		var targets: Array = value if typeof(value) == TYPE_ARRAY else [value]
		for target: Variant in targets:
			var problem: String = _check_reference(owner, field, str(fields[field]), target)
			if not problem.is_empty():
				return problem
	return ""


func _check_reference(owner: String, field: String, kind: String, target: Variant) -> String:
	if _exists(kind, str(target)):
		return ""
	return "%s %s references unknown %s '%s'." % [owner, field, kind.replace("_", " "), str(target)]


func _exists(kind: String, target_id: String) -> bool:
	match kind:
		"hub":
			return hubs.has_hub(target_id)
		"dimension":
			return dimensions.has_dimension(target_id)
		"character":
			return characters.has_character(target_id)
		"family":
			return botanicals.has_family(target_id)
		"merge_chain":
			return botanicals.has_merge_chain(target_id)
		"generator":
			return generators.has_generator(target_id)
		"item":
			return items.has_item(target_id)
		"order":
			return orders.has_order(target_id)
		"quest":
			return quests.has_quest(target_id)
		"chapter":
			return dialogue.has_chapter(target_id)
		"scene":
			return dialogue.has_scene(target_id)
		"collectible":
			return collectibles.has_collectible(target_id)
		"upgrade":
			return nursery.has_upgrade(target_id)
		"asset":
			return assets.has_asset(target_id)
	return false


# Nodes are "dimension:", "quest:", "chapter:", and "upgrade:" IDs; completed_scene depends on
# the chapter that owns the scene. Prerequisite.find_cycle rejects any circular requirement.
func _validate_unlock_graph() -> String:
	var graph: Dictionary = {}
	for dimension: Dictionary in dimensions.get_all_definitions():
		graph["dimension:%s" % dimension["id"]] = _graph_edges(dimension["unlock"]["prerequisites"])
	for quest: Dictionary in quests.get_all_definitions():
		graph["quest:%s" % quest["id"]] = _graph_edges(quest["prerequisites"])
	for chapter: Dictionary in dialogue.get_all_chapters():
		graph["chapter:%s" % chapter["id"]] = _graph_edges(chapter["prerequisites"])
	for upgrade: Dictionary in nursery.get_all_definitions():
		graph["upgrade:%s" % upgrade["id"]] = _graph_edges(upgrade["prerequisites"])
	var cycle: Array[String] = Prerequisite.find_cycle(graph)
	if not cycle.is_empty():
		return "Unlock requirements contain a cycle: %s." % " -> ".join(cycle)
	return ""


func _graph_edges(records: Array) -> Array:
	var edges: Array = []
	for record: Dictionary in records:
		var target: Dictionary = Prerequisite.target_of(record)
		if target.is_empty():
			continue
		var target_id: String = str(target["id"])
		match str(target["type"]):
			Prerequisite.TYPE_COMPLETED_ORDER:
				continue
			Prerequisite.TYPE_COMPLETED_SCENE:
				edges.append("chapter:%s" % str(dialogue.get_scene(target_id).get("chapter_id", target_id)))
			Prerequisite.TYPE_COMPLETED_QUEST:
				edges.append("quest:%s" % target_id)
			Prerequisite.TYPE_INSTALLED_UPGRADE:
				edges.append("upgrade:%s" % target_id)
			_:
				edges.append("dimension:%s" % target_id)
	return edges


func _clear() -> void:
	items = ItemCatalog.new()
	generators = GeneratorCatalog.new()
	orders = OrderCatalog.new()
	assets = AssetManifest.new()
	dimensions = DimensionCatalog.new()
	locations = LocationCatalog.new()
	characters = CharacterCatalog.new()
	botanicals = BotanicalCatalog.new()
	dialogue = DialogueCatalog.new()
	quests = QuestCatalog.new()
	collectibles = CollectibleCatalog.new()
	nursery = NurseryCatalog.new()
	hubs = HubCatalog.new()
	goals = GoalCatalog.new()
	introductions = IntroductionCatalog.new()
	exclusivity = DimensionExclusivity.new()
	_raw_orders = []
	manifest_version = 0
	error_message = ""


func _reject(message: String) -> bool:
	_clear()
	error_message = message
	return false
