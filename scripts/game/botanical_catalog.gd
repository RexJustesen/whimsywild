extends RefCounted
class_name BotanicalCatalog

# data/botanical_families.json is a root JSON array of records distinguished by a required
# `kind` field: "family" (BotanicalFamily) or "merge_chain" (MergeChainDefinition).
# Every file listed in ContentManifest.botanical_species is a root array of BotanicalSpecies
# records without a `kind` field.

enum Rarity { COMMON, UNCOMMON, RARE, LEGENDARY }

const RARITY_NAMES: Array[String] = ["common", "uncommon", "rare", "legendary"]
const DEFAULT_FAMILIES_PATH: String = "res://data/botanical_families.json"
const KIND_FAMILY: String = "family"
const KIND_MERGE_CHAIN: String = "merge_chain"
const FAMILY_REQUIRED: Array[String] = ["id", "display_name", "native_dimension_id", "rarity"]
const FAMILY_TEXT_FIELDS: Array[String] = ["category", "description", "visitor_relevance", "collection_entry"]
const FAMILY_TEXT_OR_LIST_FIELDS: Array[String] = ["silhouette", "environment_requirements"]
const FAMILY_ID_LIST_FIELDS: Array[String] = ["growth_stage_ids", "merge_chain_ids", "generator_ids", "character_ids"]
const SPECIES_REQUIRED: Array[String] = ["id", "display_name", "family_id", "native_dimension_id", "rarity"]
const SPECIES_TEXT_FIELDS: Array[String] = [
	"description", "visual_identity", "seed_description", "bloom_description", "collection_entry"
]
const SPECIES_TEXT_OR_LIST_FIELDS: Array[String] = ["silhouette", "special_characteristics", "environment_requirements"]
const SPECIES_ID_LIST_FIELDS: Array[String] = [
	"growth_stage_ids", "character_ids", "order_ids", "quest_ids", "discovery_asset_ids"
]
const CHAIN_REQUIRED: Array[String] = ["id", "family_id", "item_ids", "tier_to_item_map", "native_dimension_id"]

var error_message: String = ""
var _families_by_id: Dictionary = {}
var _family_order: Array[String] = []
var _species_by_id: Dictionary = {}
var _species_order: Array[String] = []
var _chains_by_id: Dictionary = {}
var _chain_order: Array[String] = []


# Returns the Rarity value for a rarity name, or -1 when the name is not one of the four.
static func rarity_from_name(rarity_name: Variant) -> int:
	if typeof(rarity_name) != TYPE_STRING:
		return -1
	return RARITY_NAMES.find(str(rarity_name))


func load_from_files(
	dimension_catalog: DimensionCatalog, item_catalog: ItemCatalog, generator_catalog: GeneratorCatalog,
	species_paths: Array, families_path: String = DEFAULT_FAMILIES_PATH
) -> bool:
	_clear()
	var family_result: Dictionary = ContentRegistry.read_json_file(families_path, "Botanical family")
	if not bool(family_result["ok"]):
		return _reject(str(family_result["error"]))
	var species_lists: Array = []
	for species_path: Variant in species_paths:
		var species_result: Dictionary = ContentRegistry.read_json_file(str(species_path), "Botanical species")
		if not bool(species_result["ok"]):
			return _reject(str(species_result["error"]))
		species_lists.append(species_result["data"])
	return load_definitions(family_result["data"], species_lists, dimension_catalog, item_catalog, generator_catalog)


# raw_species_lists holds one raw array per ContentManifest.botanical_species file.
func load_definitions(
	raw_families: Variant, raw_species_lists: Variant, dimension_catalog: DimensionCatalog,
	item_catalog: ItemCatalog, generator_catalog: GeneratorCatalog
) -> bool:
	_clear()
	if dimension_catalog == null or item_catalog == null or generator_catalog == null:
		return _reject("Validated dimension, item, and generator catalogs are required for botanical definitions.")
	if typeof(raw_families) != TYPE_ARRAY:
		return _reject("Botanical family definitions must be a JSON array.")
	if typeof(raw_species_lists) != TYPE_ARRAY:
		return _reject("Botanical species definitions must be an array of JSON arrays.")
	var problem: String = _load_family_records(raw_families, dimension_catalog)
	if problem.is_empty():
		problem = _load_species_lists(raw_species_lists, dimension_catalog)
	if problem.is_empty():
		problem = _validate_chains(item_catalog, generator_catalog, dimension_catalog)
	if problem.is_empty():
		problem = _validate_links(generator_catalog)
	if not problem.is_empty():
		return _reject(problem)
	error_message = ""
	return true


func has_family(family_id: String) -> bool:
	return _families_by_id.has(family_id)


func has_species(species_id: String) -> bool:
	return _species_by_id.has(species_id)


func has_merge_chain(chain_id: String) -> bool:
	return _chains_by_id.has(chain_id)


func get_family(family_id: String) -> Dictionary:
	return _families_by_id[family_id].duplicate(true) if _families_by_id.has(family_id) else {}


func get_species(species_id: String) -> Dictionary:
	return _species_by_id[species_id].duplicate(true) if _species_by_id.has(species_id) else {}


func get_merge_chain(chain_id: String) -> Dictionary:
	return _chains_by_id[chain_id].duplicate(true) if _chains_by_id.has(chain_id) else {}


func family_ids() -> Array[String]:
	return _family_order.duplicate()


func species_ids() -> Array[String]:
	return _species_order.duplicate()


func merge_chain_ids() -> Array[String]:
	return _chain_order.duplicate()


func get_all_families() -> Array[Dictionary]:
	return _copies(_families_by_id, _family_order)


func get_all_species() -> Array[Dictionary]:
	return _copies(_species_by_id, _species_order)


func get_all_merge_chains() -> Array[Dictionary]:
	return _copies(_chains_by_id, _chain_order)


func _load_family_records(raw_families: Array, dimension_catalog: DimensionCatalog) -> String:
	for index: int in range(raw_families.size()):
		var raw_record: Variant = raw_families[index]
		if typeof(raw_record) != TYPE_DICTIONARY:
			return "Botanical family record %d must be an object." % index
		var record: Dictionary = raw_record
		var kind: String = str(record.get("kind", ""))
		var problem: String = ""
		if kind == KIND_FAMILY:
			problem = _add_family(index, record, dimension_catalog)
		elif kind == KIND_MERGE_CHAIN:
			problem = _add_chain_record(index, record)
		else:
			problem = "Botanical family record %d must have kind 'family' or 'merge_chain'." % index
		if not problem.is_empty():
			return problem
	return ""


func _load_species_lists(raw_species_lists: Array, dimension_catalog: DimensionCatalog) -> String:
	for list_index: int in range(raw_species_lists.size()):
		if typeof(raw_species_lists[list_index]) != TYPE_ARRAY:
			return "Botanical species file %d must be a JSON array." % list_index
		var raw_list: Array = raw_species_lists[list_index]
		for index: int in range(raw_list.size()):
			var problem: String = _add_species(index, raw_list[index], dimension_catalog)
			if not problem.is_empty():
				return problem
	return ""


func _add_family(index: int, record: Dictionary, dimension_catalog: DimensionCatalog) -> String:
	var problem: String = _identify(index, record, FAMILY_REQUIRED, "Botanical family", _families_by_id)
	if not problem.is_empty():
		return problem
	var family_id: String = str(record["id"])
	problem = _validate_common(
		"Botanical family '%s'" % family_id, record, dimension_catalog,
		FAMILY_TEXT_FIELDS, FAMILY_TEXT_OR_LIST_FIELDS, FAMILY_ID_LIST_FIELDS
	)
	if problem.is_empty():
		problem = _validate_family_extras(family_id, record)
	if not problem.is_empty():
		return problem
	var stored: Dictionary = record.duplicate(true)
	_fill_lists(stored, FAMILY_ID_LIST_FIELDS)
	stored["cross_dimension_allowed"] = record.get("cross_dimension_allowed") == true
	_families_by_id[family_id] = stored
	_family_order.append(family_id)
	return ""


func _validate_family_extras(family_id: String, record: Dictionary) -> String:
	if record.has("cross_dimension_allowed") and typeof(record["cross_dimension_allowed"]) != TYPE_BOOL:
		return "Botanical family '%s' cross_dimension_allowed must be true or false." % family_id
	if ContentRegistry.invalid_id_field(record, ["seed_asset_id"], false) != "":
		return "Botanical family '%s' seed_asset_id must be a stable asset ID." % family_id
	if record.has("primary_colors") and not ContentRegistry.is_string_array(record["primary_colors"]):
		return "Botanical family '%s' primary_colors must be an array of strings." % family_id
	return ""


func _add_species(index: int, raw_record: Variant, dimension_catalog: DimensionCatalog) -> String:
	if typeof(raw_record) != TYPE_DICTIONARY:
		return "Botanical species record %d must be an object." % index
	var record: Dictionary = raw_record
	var problem: String = _identify(index, record, SPECIES_REQUIRED, "Botanical species", _species_by_id)
	if not problem.is_empty():
		return problem
	var species_id: String = str(record["id"])
	problem = _validate_common(
		"Botanical species '%s'" % species_id, record, dimension_catalog,
		SPECIES_TEXT_FIELDS, SPECIES_TEXT_OR_LIST_FIELDS, SPECIES_ID_LIST_FIELDS
	)
	if problem.is_empty() and not ContentRegistry.is_valid_id(record["family_id"]):
		problem = "Botanical species '%s' family_id must be a stable ID." % species_id
	if problem.is_empty() and ContentRegistry.invalid_id_field(record, ["generator_id", "merge_chain_id"], false) != "":
		problem = "Botanical species '%s' generator_id and merge_chain_id must be stable IDs or null." % species_id
	if problem.is_empty() and record.has("primary_colors") and not ContentRegistry.is_string_array(record["primary_colors"]):
		problem = "Botanical species '%s' primary_colors must be an array of strings." % species_id
	if not problem.is_empty():
		return problem
	var stored: Dictionary = record.duplicate(true)
	_fill_lists(stored, SPECIES_ID_LIST_FIELDS)
	_species_by_id[species_id] = stored
	_species_order.append(species_id)
	return ""


func _add_chain_record(index: int, record: Dictionary) -> String:
	var problem: String = _identify(index, record, CHAIN_REQUIRED, "Merge chain", _chains_by_id)
	if not problem.is_empty():
		return problem
	var chain_id: String = str(record["id"])
	if not ContentRegistry.is_valid_id(record["family_id"]) or not ContentRegistry.is_valid_id(record["native_dimension_id"]):
		return "Merge chain '%s' family_id and native_dimension_id must be stable IDs." % chain_id
	if ContentRegistry.invalid_id_field(record, ["generator_id"], false) != "":
		return "Merge chain '%s' generator_id must be a stable ID or null." % chain_id
	if not _is_nonempty_id_array(record["item_ids"]):
		return "Merge chain '%s' item_ids must be a non-empty array of unique stable IDs." % chain_id
	if typeof(record["tier_to_item_map"]) != TYPE_DICTIONARY:
		return "Merge chain '%s' tier_to_item_map must be an object." % chain_id
	_chains_by_id[chain_id] = record.duplicate(true)
	_chain_order.append(chain_id)
	return ""


# Shared id/kind/required-field checks for one record; returns the problem or "".
func _identify(index: int, record: Dictionary, required: Array[String], label: String, existing: Dictionary) -> String:
	for required_field: String in required:
		if not record.has(required_field):
			return "%s record %d is missing '%s'." % [label, index, required_field]
	if not ContentRegistry.is_valid_id(record["id"]):
		return "%s record %d must have a lowercase snake_case id." % [label, index]
	if existing.has(str(record["id"])):
		return "Duplicate %s ID '%s'." % [label.to_lower(), str(record["id"])]
	return ""


func _validate_common(
	label: String, record: Dictionary, dimension_catalog: DimensionCatalog,
	text_fields: Array[String], text_or_list_fields: Array[String], id_list_fields: Array[String]
) -> String:
	if ContentRegistry.text_field(record, "display_name").is_empty():
		return "%s must have a non-empty display_name." % label
	if BotanicalCatalog.rarity_from_name(record["rarity"]) < 0:
		return "%s has unknown rarity '%s'." % [label, str(record["rarity"])]
	if not ContentRegistry.is_valid_id(record["native_dimension_id"]) \
			or not dimension_catalog.has_dimension(str(record["native_dimension_id"])):
		return "%s has unknown native dimension '%s'." % [label, str(record["native_dimension_id"])]
	var bad_field: String = ContentRegistry.invalid_text_field(record, text_fields)
	if bad_field.is_empty():
		bad_field = ContentRegistry.invalid_text_or_list_field(record, text_or_list_fields)
	if not bad_field.is_empty():
		return "%s %s must be text." % [label, bad_field]
	bad_field = ContentRegistry.invalid_id_list_field(record, id_list_fields)
	if not bad_field.is_empty():
		return "%s %s must be an array of unique stable IDs." % [label, bad_field]
	return ""


func _validate_chains(item_catalog: ItemCatalog, generator_catalog: GeneratorCatalog, dimension_catalog: DimensionCatalog) -> String:
	var used_items: Dictionary = {}
	for chain_id: String in _chain_order:
		var chain: Dictionary = _chains_by_id[chain_id]
		var problem: String = _validate_chain_links(chain_id, chain, dimension_catalog)
		if problem.is_empty():
			problem = _validate_chain_items(chain_id, chain, item_catalog, used_items)
		if problem.is_empty() and chain.get("generator_id") != null:
			var generator_id: String = str(chain["generator_id"])
			var output_item_id: String = str(generator_catalog.get_definition(generator_id).get("output_item_id", ""))
			if not generator_catalog.has_generator(generator_id):
				problem = "Merge chain '%s' references unknown generator '%s'." % [chain_id, generator_id]
			elif not (chain["item_ids"] as Array).has(output_item_id):
				problem = "Merge chain '%s' generator '%s' does not produce an item of the chain." % [chain_id, generator_id]
		if not problem.is_empty():
			return problem
	return ""


func _validate_chain_links(chain_id: String, chain: Dictionary, dimension_catalog: DimensionCatalog) -> String:
	var family_id: String = str(chain["family_id"])
	if not _families_by_id.has(family_id):
		return "Merge chain '%s' references unknown family '%s'." % [chain_id, family_id]
	var native_id: String = str(chain["native_dimension_id"])
	if not dimension_catalog.has_dimension(native_id):
		return "Merge chain '%s' has unknown native dimension '%s'." % [chain_id, native_id]
	return _check_native(
		"Merge chain '%s'" % chain_id, native_id, family_id
	)


func _validate_chain_items(chain_id: String, chain: Dictionary, item_catalog: ItemCatalog, used_items: Dictionary) -> String:
	var item_ids: Array = chain["item_ids"]
	var tier_map: Dictionary = chain["tier_to_item_map"]
	if tier_map.size() != item_ids.size():
		return "Merge chain '%s' tier_to_item_map must map every item tier exactly once." % chain_id
	for position: int in range(item_ids.size()):
		var item_id: String = str(item_ids[position])
		var tier: int = position + 1
		if not item_catalog.has_item(item_id) or item_catalog.is_fixture(item_id):
			return "Merge chain '%s' references unknown or non-mergeable item '%s'." % [chain_id, item_id]
		if used_items.has(item_id):
			return "Merge chains '%s' and '%s' share item '%s'." % [used_items[item_id], chain_id, item_id]
		used_items[item_id] = chain_id
		if int(item_catalog.get_definition(item_id)["tier"]) != tier or str(tier_map.get(str(tier))) != item_id:
			return "Merge chain '%s' must list item '%s' at tier %d." % [chain_id, item_id, tier]
		var expected_next: String = str(item_ids[position + 1]) if position + 1 < item_ids.size() else ""
		if expected_next.is_empty() and item_catalog.can_merge(item_id):
			return "Merge chain '%s' terminal item '%s' must not be mergeable." % [chain_id, item_id]
		if item_catalog.next_item_id(item_id) != expected_next:
			return "Merge chain '%s' item '%s' must advance into '%s'." % [chain_id, item_id, expected_next]
	return ""


func _validate_links(generator_catalog: GeneratorCatalog) -> String:
	for family_id: String in _family_order:
		var family: Dictionary = _families_by_id[family_id]
		for chain_id: String in family["merge_chain_ids"]:
			if not _chains_by_id.has(chain_id) or _chains_by_id[chain_id]["family_id"] != family_id:
				return "Botanical family '%s' references unknown or foreign merge chain '%s'." % [family_id, chain_id]
		for generator_id: String in family["generator_ids"]:
			if not generator_catalog.has_generator(generator_id):
				return "Botanical family '%s' references unknown generator '%s'." % [family_id, generator_id]
	for species_id: String in _species_order:
		var problem: String = _validate_species_links(species_id, _species_by_id[species_id], generator_catalog)
		if not problem.is_empty():
			return problem
	return ""


func _validate_species_links(species_id: String, species: Dictionary, generator_catalog: GeneratorCatalog) -> String:
	var family_id: String = str(species["family_id"])
	if not _families_by_id.has(family_id):
		return "Botanical species '%s' references unknown family '%s'." % [species_id, family_id]
	var problem: String = _check_native(
		"Botanical species '%s'" % species_id, str(species["native_dimension_id"]), family_id
	)
	if not problem.is_empty():
		return problem
	if species.get("generator_id") != null and not generator_catalog.has_generator(str(species["generator_id"])):
		return "Botanical species '%s' references unknown generator '%s'." % [species_id, str(species["generator_id"])]
	if species.get("merge_chain_id") != null:
		var chain_id: String = str(species["merge_chain_id"])
		if not _chains_by_id.has(chain_id) or _chains_by_id[chain_id]["family_id"] != family_id:
			return "Botanical species '%s' references unknown or foreign merge chain '%s'." % [species_id, chain_id]
	return ""


# BotanicalFamily.native_dimension_id binds its plants unless cross_dimension_allowed is set.
func _check_native(label: String, native_dimension_id: String, family_id: String) -> String:
	var family: Dictionary = _families_by_id[family_id]
	if native_dimension_id != str(family["native_dimension_id"]) and not bool(family["cross_dimension_allowed"]):
		return "%s native dimension '%s' differs from family '%s' and the family is not cross_dimension_allowed." % [
			label, native_dimension_id, family_id
		]
	return ""


func _is_nonempty_id_array(value: Variant) -> bool:
	if typeof(value) != TYPE_ARRAY or (value as Array).is_empty():
		return false
	return ContentRegistry.invalid_id_list_field({"v": value}, ["v"]).is_empty()


func _fill_lists(stored: Dictionary, fields: Array[String]) -> void:
	for field: String in fields:
		if not stored.has(field):
			stored[field] = []


func _copies(source: Dictionary, order: Array[String]) -> Array[Dictionary]:
	var copies: Array[Dictionary] = []
	for record_id: String in order:
		copies.append(source[record_id].duplicate(true))
	return copies


func _clear() -> void:
	_families_by_id.clear()
	_family_order.clear()
	_species_by_id.clear()
	_species_order.clear()
	_chains_by_id.clear()
	_chain_order.clear()
	error_message = ""


func _reject(message: String) -> bool:
	_clear()
	error_message = message
	return false
