extends RefCounted
class_name DimensionExclusivity

# Which dimensions own which board items. An item is native to a dimension when it belongs to a
# merge chain native to that dimension, or to a species (whose native dimension the catalog already
# ties to its family) that names that chain; a generator piece is native wherever its output item is. Utility
# fixtures (the outbound crate) are allowed on every board. Only dimensions that own at least one
# native item are enforced: a dimension with none yet is a placeholder that still uses the default
# generator, so it accepts any item until its own flora is authored.

var _native_by_item: Dictionary = {}
var _utility_item_ids: Dictionary = {}
var _owning_dimension_ids: Dictionary = {}


static func build(
	botanicals: BotanicalCatalog, items: ItemCatalog, generators: GeneratorCatalog,
	home_hub_id: String = ""
) -> DimensionExclusivity:
	var native_by_item: Dictionary = {}
	for chain: Dictionary in botanicals.get_all_merge_chains():
		for item_id: Variant in chain["item_ids"]:
			_add_native(native_by_item, str(item_id), str(chain["native_dimension_id"]))
		if home_hub_id == "nursery" and str(chain.get("family_id", "")) == "moonflower":
			for item_id: Variant in chain["item_ids"]:
				_add_native(native_by_item, str(item_id), home_hub_id)
	for species: Dictionary in botanicals.get_all_species():
		var chain_id: Variant = species.get("merge_chain_id")
		if chain_id == null or not botanicals.has_merge_chain(str(chain_id)):
			continue
		for item_id: Variant in botanicals.get_merge_chain(str(chain_id))["item_ids"]:
			_add_native(native_by_item, str(item_id), str(species["native_dimension_id"]))
	for generator_id: String in generators.generator_ids():
		var definition: Dictionary = generators.get_definition(generator_id)
		var output_item_id: String = str(definition["output_item_id"])
		if native_by_item.has(output_item_id):
			for dimension_id: String in native_by_item[output_item_id]:
				_add_native(native_by_item, str(definition["board_item_id"]), dimension_id)
	var utility_item_ids: Array[String] = []
	for definition: Dictionary in items.get_all_definitions():
		if str(definition["kind"]) == ItemCatalog.KIND_CRATE:
			utility_item_ids.append(str(definition["id"]))
	return from_ownership(native_by_item, utility_item_ids)


# native_by_item maps an item ID to the Array of dimension IDs that own it.
static func from_ownership(native_by_item: Dictionary, utility_item_ids: Array = []) -> DimensionExclusivity:
	var result: DimensionExclusivity = DimensionExclusivity.new()
	for item_id: Variant in native_by_item:
		var dimension_ids: Array[String] = []
		for dimension_id: Variant in native_by_item[item_id]:
			dimension_ids.append(str(dimension_id))
			result._owning_dimension_ids[str(dimension_id)] = true
		result._native_by_item[str(item_id)] = dimension_ids
	for item_id: Variant in utility_item_ids:
		result._utility_item_ids[str(item_id)] = true
	return result


func is_utility(item_id: String) -> bool:
	return _utility_item_ids.has(item_id)


func native_dimension_ids(item_id: String) -> Array[String]:
	var result: Array[String] = []
	if _native_by_item.has(item_id):
		result.assign(_native_by_item[item_id])
	return result


func is_native(item_id: String, dimension_id: String) -> bool:
	if is_utility(item_id):
		return true
	return _native_by_item.has(item_id) and (_native_by_item[item_id] as Array).has(dimension_id)


# True when the dimension owns native items, so its boards must hold only native items.
func is_enforced(dimension_id: String) -> bool:
	return _owning_dimension_ids.has(dimension_id)


# True when a board of the dimension may hold the item (always true for a placeholder dimension).
func allows_on_board(item_id: String, dimension_id: String) -> bool:
	return not is_enforced(dimension_id) or is_native(item_id, dimension_id)


static func _add_native(native_by_item: Dictionary, item_id: String, dimension_id: String) -> void:
	if not native_by_item.has(item_id):
		native_by_item[item_id] = []
	if not (native_by_item[item_id] as Array).has(dimension_id):
		(native_by_item[item_id] as Array).append(dimension_id)
