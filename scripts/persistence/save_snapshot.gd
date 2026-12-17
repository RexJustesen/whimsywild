extends RefCounted
class_name SaveSnapshot

const FORMAT_VERSION: int = 5
const FORMAT_VERSION_4: int = 4
const PREVIOUS_FORMAT_VERSION: int = 2
const FORMAT_VERSION_3: int = 3
const LEGACY_FORMAT_VERSION: int = 1
const BOARD_STATE_SCRIPT = preload("res://scripts/game/board_state.gd")
const WORLD_STATE_SCRIPT = preload("res://scripts/game/world_state.gd")
const STORY_STATE_SCRIPT = preload("res://scripts/game/story_state.gd")
const QUEST_STATE_SCRIPT = preload("res://scripts/game/quest_state.gd")
const NURSERY_STATE_SCRIPT = preload("res://scripts/game/nursery_state.gd")
const COLLECTIBLE_STATE_SCRIPT = preload("res://scripts/game/collectible_state.gd")
const NURSERY_TRAY_STATE_SCRIPT = preload("res://scripts/game/nursery_tray_state.gd")
const PROGRESS_STATE_SCRIPT = preload("res://scripts/game/progress_state.gd")
const GENERATOR_STATE_SCRIPT = preload("res://scripts/game/generator_state.gd")
const ORDER_STATE_SCRIPT = preload("res://scripts/game/order_state.gd")
const ECONOMY_STATE_SCRIPT = preload("res://scripts/game/economy_state.gd")
const GENERATOR_CATALOG_SCRIPT = preload("res://scripts/game/generator_catalog.gd")
const ORDER_CATALOG_SCRIPT = preload("res://scripts/game/order_catalog.gd")
const HUB_STATE_SCRIPT = preload("res://scripts/game/hub_state.gd")
const NURSERY_CATALOG_SCRIPT = preload("res://scripts/game/nursery_catalog.gd")
const HUB_EFFECTS_SCRIPT = preload("res://scripts/game/hub_effects.gd")

var _generator_catalog: GeneratorCatalog = null
var _order_catalog: OrderCatalog = null
var _nursery_catalog: NurseryCatalog = null
var _introduction_catalog: IntroductionCatalog = null
var _content_item_catalog: ItemCatalog = null
var _content_error: String = ""
var _content_injected: bool = false


# Shares already-validated definitions instead of loading the default data files.
func set_content(generator_catalog: GeneratorCatalog, order_catalog: OrderCatalog) -> void:
	_generator_catalog = generator_catalog
	_order_catalog = order_catalog
	_content_injected = generator_catalog != null and order_catalog != null
	_nursery_catalog = null
	_introduction_catalog = null
	_content_item_catalog = null
	_content_error = ""


func set_hub_content(
	nursery_catalog: NurseryCatalog,
	introduction_catalog: IntroductionCatalog = null
) -> void:
	_nursery_catalog = nursery_catalog
	_introduction_catalog = introduction_catalog


func create(
	generation: int,
	board_data: Dictionary,
	progress_data: Dictionary,
	generator_data: Dictionary,
	order_data: Dictionary,
	economy_data: Dictionary,
	catalog: ItemCatalog
) -> Dictionary:
	var defaults: Dictionary = _default_sections()
	return create_world(
		generation,
		_single_dimension_world(board_data, generator_data, order_data),
		progress_data,
		economy_data,
		defaults["narratives"],
		defaults["nursery"],
		defaults["collections"],
		catalog
	)


# Builds a format 4 snapshot from the full game state.
func create_world(
	generation: int,
	world_data: Dictionary,
	progress_data: Dictionary,
	economy_data: Dictionary,
	narratives_data: Dictionary,
	nursery_data: Dictionary,
	collections_data: Dictionary,
	catalog: ItemCatalog
) -> Dictionary:
	return create_world_with_hubs(
		generation, world_data, progress_data, economy_data, narratives_data,
		nursery_data, collections_data, catalog, null
	)


func create_world_with_hubs(
	generation: int,
	world_data: Dictionary,
	progress_data: Dictionary,
	economy_data: Dictionary,
	narratives_data: Dictionary,
	nursery_data: Dictionary,
	collections_data: Dictionary,
	catalog: ItemCatalog,
	hubs_data: Variant
) -> Dictionary:
	if generation < 0:
		return _failure("Snapshot generation must be a nonnegative integer.")
	var defaults: Dictionary = _default_sections()
	var hubs: Dictionary = defaults["hubs"] if hubs_data == null else hubs_data
	var validated_state: Dictionary = _validate_current_state(
		world_data, progress_data, economy_data, narratives_data, nursery_data,
		collections_data, hubs, catalog
	)
	if not bool(validated_state.get("ok", false)):
		return validated_state
	var payload: Dictionary = _payload(generation, validated_state)
	var digest: String = _digest(payload)
	if digest.length() != 64:
		return _failure("Could not calculate the snapshot integrity digest.")
	var snapshot: Dictionary = payload.duplicate(true)
	snapshot["integrity"] = {
		"algorithm": "sha256",
		"digest": digest
	}
	return {"ok": true, "snapshot": snapshot, "error": ""}


# The board, generator, and orders of the snapshot's active dimension; empty if absent.
static func active_slice(snapshot_data: Dictionary) -> Dictionary:
	var world: Variant = snapshot_data.get("world", {})
	if typeof(world) != TYPE_DICTIONARY:
		return {}
	var dimensions: Variant = (world as Dictionary).get("dimensions", {})
	var active_id: String = str((world as Dictionary).get("active_dimension_id", ""))
	if typeof(dimensions) != TYPE_DICTIONARY or not (dimensions as Dictionary).has(active_id):
		return {}
	var slice: Variant = (dimensions as Dictionary)[active_id]
	return slice if typeof(slice) == TYPE_DICTIONARY else {}


# Validates a stored snapshot. A format 1 or 2 snapshot is migrated in memory; the result's
# source_digest is always the digest recorded in the stored file, which is what commit
# records refer to.
func validate(snapshot_data: Variant, catalog: ItemCatalog) -> Dictionary:
	if typeof(snapshot_data) != TYPE_DICTIONARY:
		return _failure("Save snapshot must be an object.")
	var source: Dictionary = snapshot_data
	if not source.has("format_version") or not _is_integer_value(source["format_version"]):
		return _failure("Save snapshot has missing or unexpected fields.")
	var version: int = int(source["format_version"])
	if version == LEGACY_FORMAT_VERSION:
		return _validate_legacy(source, catalog)
	if version == PREVIOUS_FORMAT_VERSION:
		return _validate_previous(source, catalog)
	if version == FORMAT_VERSION_3:
		return _migrate_format3_to4(source, catalog)
	if version == FORMAT_VERSION_4:
		return _migrate_format4_to5(source, catalog)
	if version != FORMAT_VERSION:
		return _failure("Unsupported save snapshot format version.")
	if not _has_exact_keys(
		source,
		[
			"format_version", "generation", "progress", "economy", "world", "narratives",
			"nursery", "collections", "hubs", "integrity"
		]
	):
		return _failure("Save snapshot has missing or unexpected fields.")
	if not _is_integer_value(source["generation"]) or int(source["generation"]) < 0:
		return _failure("Snapshot generation must be a nonnegative integer.")

	var validated_state: Dictionary = _validate_current_state(
		source["world"], source["progress"], source["economy"], source["narratives"],
		source["nursery"], source["collections"], source["hubs"], catalog
	)
	if not bool(validated_state.get("ok", false)):
		return validated_state
	var integrity_check: Dictionary = _check_integrity(source["integrity"])
	if not bool(integrity_check.get("ok", false)):
		return integrity_check

	var payload: Dictionary = _payload(int(source["generation"]), validated_state)
	var expected_digest: String = _digest(payload)
	if expected_digest.length() != 64:
		return _failure("Could not calculate the snapshot integrity digest.")
	if str(source["integrity"]["digest"]) != expected_digest:
		return _failure("Snapshot integrity check failed.")
	var result: Dictionary = payload.duplicate(true)
	result["integrity"] = {
		"algorithm": "sha256",
		"digest": expected_digest
	}
	return {
		"ok": true,
		"snapshot": result,
		"source_digest": expected_digest,
		"migrated": false,
		"error": ""
	}


func from_json(json_text: String, catalog: ItemCatalog) -> Dictionary:
	var parser: JSON = JSON.new()
	var parse_result: Error = parser.parse(json_text)
	if parse_result != OK:
		return _failure("Save snapshot is not valid JSON: %s" % parser.get_error_message())
	return validate(parser.data, catalog)


func to_json(snapshot_data: Dictionary) -> String:
	return JSON.stringify(snapshot_data, "", true)


func snapshot_digest(snapshot_data: Dictionary) -> String:
	var integrity: Variant = snapshot_data.get("integrity", {})
	if typeof(integrity) != TYPE_DICTIONARY:
		return ""
	return str(integrity.get("digest", ""))


func _validate_legacy(source: Dictionary, catalog: ItemCatalog) -> Dictionary:
	if not _has_exact_keys(source, ["format_version", "generation", "board", "progress", "integrity"]):
		return _failure("Save snapshot has missing or unexpected fields.")
	if not _is_integer_value(source["generation"]) or int(source["generation"]) < 0:
		return _failure("Snapshot generation must be a nonnegative integer.")
	if catalog == null:
		return _failure("A validated item catalog is required for save snapshots.")
	var board: Variant = BOARD_STATE_SCRIPT.new()
	if not bool(board.call("load_data", source["board"], catalog)):
		return _failure("Invalid saved board: %s" % str(board.get("error_message")))
	var progress: Variant = PROGRESS_STATE_SCRIPT.new()
	if not bool(progress.call("load_data", source["progress"])):
		return _failure("Invalid saved progress: %s" % str(progress.get("error_message")))
	var integrity_check: Dictionary = _check_integrity(source["integrity"])
	if not bool(integrity_check.get("ok", false)):
		return integrity_check

	var legacy_payload: Dictionary = {
		"format_version": LEGACY_FORMAT_VERSION,
		"generation": int(source["generation"]),
		"board": board.call("to_data"),
		"progress": progress.call("to_data")
	}
	var legacy_digest: String = _digest(legacy_payload)
	if legacy_digest.length() != 64:
		return _failure("Could not calculate the snapshot integrity digest.")
	if str(source["integrity"]["digest"]) != legacy_digest:
		return _failure("Snapshot integrity check failed.")

	var content_error: String = _ensure_content(catalog)
	if not content_error.is_empty():
		return _failure(content_error)
	var generator: Variant = GENERATOR_STATE_SCRIPT.new()
	if not bool(generator.call("initialize", _generator_catalog)):
		return _failure("Could not migrate saved game: %s" % str(generator.get("error_message")))
	var placement: Dictionary = generator.call("place_on_board", board, catalog, _generator_catalog)
	if not bool(placement.get("ok", false)):
		return _failure("Could not migrate saved game: %s" % str(placement.get("error", "")))
	var orders: Variant = ORDER_STATE_SCRIPT.new()
	if not bool(orders.call("initialize", _order_catalog)):
		return _failure("Could not migrate saved game: %s" % str(orders.get("error_message")))
	var economy: Variant = ECONOMY_STATE_SCRIPT.new()

	var validated_state: Dictionary = _validate_state(
		board.call("to_data"),
		progress.call("to_data"),
		generator.call("to_data"),
		orders.call("to_data"),
		economy.call("to_data"),
		catalog
	)
	if not bool(validated_state.get("ok", false)):
		return validated_state
	return _migrate_to_current(int(source["generation"]), validated_state, legacy_digest, catalog)


# Format 2 -> 3: the stored file is verified against its own format 2 digest, then its
# state moves under the default dimension.
func _validate_previous(source: Dictionary, catalog: ItemCatalog) -> Dictionary:
	if not _has_exact_keys(
		source,
		["format_version", "generation", "board", "progress", "generator", "orders", "economy", "integrity"]
	):
		return _failure("Save snapshot has missing or unexpected fields.")
	if not _is_integer_value(source["generation"]) or int(source["generation"]) < 0:
		return _failure("Snapshot generation must be a nonnegative integer.")
	var validated_state: Dictionary = _validate_state(
		source["board"], source["progress"], source["generator"],
		source["orders"], source["economy"], catalog
	)
	if not bool(validated_state.get("ok", false)):
		return validated_state
	var integrity_check: Dictionary = _check_integrity(source["integrity"])
	if not bool(integrity_check.get("ok", false)):
		return integrity_check
	var previous_digest: String = _digest(_previous_payload(int(source["generation"]), validated_state))
	if previous_digest.length() != 64:
		return _failure("Could not calculate the snapshot integrity digest.")
	if str(source["integrity"]["digest"]) != previous_digest:
		return _failure("Snapshot integrity check failed.")
	return _migrate_to_current(int(source["generation"]), validated_state, previous_digest, catalog)


# Builds the in-memory format 3 snapshot for an older save whose digest was verified.
func _migrate_to_current(
	generation: int, older_state: Dictionary, source_digest: String, catalog: ItemCatalog
) -> Dictionary:
	var defaults: Dictionary = _default_sections()
	var validated_state: Dictionary = _validate_current_state(
		_single_dimension_world(older_state["board"], older_state["generator"], older_state["orders"]),
		older_state["progress"],
		older_state["economy"],
		defaults["narratives"],
		defaults["nursery"],
		defaults["collections"],
		defaults["hubs"],
		catalog
	)
	if not bool(validated_state.get("ok", false)):
		return validated_state
	return _finish_format4_migration(generation, validated_state, source_digest, catalog)

# Migrates the format 3 world, which has no hubs section, into format 4.
# It preserves the old world exactly and adds one Nursery hub slice plus seen-tip state.
func _migrate_format3_to4(source: Dictionary, catalog: ItemCatalog) -> Dictionary:
	if not _has_exact_keys(
		source,
		[
			"format_version", "generation", "progress", "economy", "world", "narratives",
			"nursery", "collections", "integrity"
		]
	):
		return _failure("Save snapshot has missing or unexpected fields.")
	if not _is_integer_value(source["generation"]) or int(source["generation"]) < 0:
		return _failure("Snapshot generation must be a nonnegative integer.")
	var integrity_check: Dictionary = _check_integrity(source["integrity"])
	if not bool(integrity_check["ok"]):
		return integrity_check
	var expected_digest: String = str(source["integrity"].get("digest", ""))
	var defaults: Dictionary = _default_sections()
	var validated: Dictionary = _validate_current_state(
		source["world"], source["progress"], source["economy"], source["narratives"],
		source["nursery"], source["collections"], defaults["hubs"], catalog
	)
	if not bool(validated["ok"]):
		return validated
	var format3_digest: String = _digest(_format3_payload(int(source["generation"]), validated))
	if format3_digest.length() != 64:
		return _failure("Could not calculate the format 3 snapshot integrity digest.")
	if format3_digest != expected_digest:
		return _failure("Snapshot integrity check failed.")
	return _finish_format4_migration(
		int(source["generation"]), validated, format3_digest, catalog
	)


func _migrate_format4_to5(source: Dictionary, catalog: ItemCatalog) -> Dictionary:
	if not _has_exact_keys(source, [
		"format_version", "generation", "progress", "economy", "world", "narratives",
		"nursery", "collections", "hubs", "integrity"
	]):
		return _failure("Save snapshot has missing or unexpected fields.")
	if not _is_integer_value(source["generation"]) or int(source["generation"]) < 0:
		return _failure("Snapshot generation must be a nonnegative integer.")
	if typeof(source["hubs"]) != TYPE_DICTIONARY \
			or not _has_exact_keys(source["hubs"], ["seen_introduction_ids"]):
		return _failure("Invalid saved hubs: format 4 has missing or unexpected fields.")
	var integrity_check: Dictionary = _check_integrity(source["integrity"])
	if not bool(integrity_check.get("ok", false)):
		return integrity_check
	var hubs: Dictionary = {
		"seen_introduction_ids": source["hubs"]["seen_introduction_ids"],
		"pending_introduction_ids": []
	}
	var validated: Dictionary = _validate_current_state(
		source["world"], source["progress"], source["economy"], source["narratives"],
		source["nursery"], source["collections"], hubs, catalog
	)
	if not bool(validated.get("ok", false)):
		return validated
	var payload4: Dictionary = _payload(int(source["generation"]), validated)
	payload4["format_version"] = FORMAT_VERSION_4
	payload4["hubs"] = {"seen_introduction_ids": validated["hubs"]["seen_introduction_ids"]}
	var source_digest: String = _digest(payload4)
	if source_digest.length() != 64:
		return _failure("Could not calculate the format 4 snapshot integrity digest.")
	if source_digest != str(source["integrity"]["digest"]):
		return _failure("Snapshot integrity check failed.")
	var payload: Dictionary = _payload(int(source["generation"]), validated)
	var digest: String = _digest(payload)
	if digest.length() != 64:
		return _failure("Could not calculate the migrated snapshot digest.")
	payload["integrity"] = {"algorithm": "sha256", "digest": digest}
	return {"ok": true, "snapshot": payload, "source_digest": source_digest, "migrated": true, "error": ""}


func _finish_format4_migration(
	generation: int, validated_state: Dictionary, source_digest: String, catalog: ItemCatalog
) -> Dictionary:
	var world: Dictionary = (validated_state["world"] as Dictionary).duplicate(true)
	var dimensions: Dictionary = (world["dimensions"] as Dictionary).duplicate(true)
	if not dimensions.has("nursery"):
		var nursery_slice: Dictionary = _new_nursery_slice(catalog)
		if nursery_slice.is_empty():
			return _failure("Could not create the Nursery board slice during save migration.")
		dimensions["nursery"] = nursery_slice
	world["dimensions"] = dimensions
	var unlocked: Array = (world["unlocked_dimension_ids"] as Array).duplicate()
	if not unlocked.has("nursery"): unlocked.append("nursery")
	world["unlocked_dimension_ids"] = unlocked
	var visited: Array = (world["visited_dimension_ids"] as Array).duplicate()
	if not visited.has("nursery"): visited.append("nursery")
	world["visited_dimension_ids"] = visited
	world["active_dimension_id"] = "nursery"
	var revalidated: Dictionary = _validate_current_state(
		world, validated_state["progress"], validated_state["economy"],
		validated_state["narratives"], validated_state["nursery"],
		validated_state["collections"], validated_state["hubs"], catalog
	)
	if not bool(revalidated.get("ok", false)):
		return revalidated
	var payload: Dictionary = _payload(generation, revalidated)
	var digest: String = _digest(payload)
	if digest.length() != 64:
		return _failure("Could not calculate the migrated snapshot digest.")
	var migrated: Dictionary = payload.duplicate(true)
	migrated["integrity"] = {"algorithm": "sha256", "digest": digest}
	return {
		"ok": true,
		"snapshot": migrated,
		"source_digest": source_digest,
		"migrated": true,
		"error": ""
	}


func _format3_payload(generation: int, validated_state: Dictionary) -> Dictionary:
	return {
		"format_version": FORMAT_VERSION_3,
		"generation": generation,
		"progress": validated_state["progress"],
		"economy": validated_state["economy"],
		"world": validated_state["world"],
		"narratives": validated_state["narratives"],
		"nursery": validated_state["nursery"],
		"collections": validated_state["collections"]
	}


func _new_nursery_slice(catalog: ItemCatalog) -> Dictionary:
	var board: BoardState = BOARD_STATE_SCRIPT.new()
	if not board.configure(6, 7): return {}
	var generator: GeneratorState = GENERATOR_STATE_SCRIPT.new()
	if not generator.load_data({
		"generator_id": "moonflower_generator",
		"level": 1,
		"remaining_cooldown_seconds": 0,
		"active": false
	}, _generator_catalog):
		return {}
	var placement: Dictionary = generator.place_on_board(board, catalog, _generator_catalog)
	if not bool(placement["ok"]): return {}
	var crate_id: String = catalog.crate_item_id()
	if not crate_id.is_empty():
		var p: Vector2i = board.first_empty_position()
		if p == Vector2i(-1, -1) or not board.set_item_at(p.x, p.y, crate_id, catalog): return {}
	var order_id: String = _order_catalog.initial_order_id(WORLD_STATE_SCRIPT.DEFAULT_HUB_ID)
	if order_id.is_empty(): return {}
	var orders: OrderState = ORDER_STATE_SCRIPT.new()
	if not orders.load_data({
		"active_order_id": order_id,
		"completed_order_ids": []
	}, _order_catalog): return {}
	return {"board": board.to_data(), "generator": generator.to_data(), "orders": orders.to_data()}


func _check_integrity(integrity_value: Variant) -> Dictionary:
	if typeof(integrity_value) != TYPE_DICTIONARY:
		return _failure("Snapshot integrity metadata must be an object.")
	var integrity: Dictionary = integrity_value
	if not _has_exact_keys(integrity, ["algorithm", "digest"]):
		return _failure("Snapshot integrity metadata is incomplete or unexpected.")
	if integrity.get("algorithm") != "sha256":
		return _failure("Unsupported snapshot integrity algorithm.")
	if typeof(integrity.get("digest")) != TYPE_STRING:
		return _failure("Snapshot integrity digest must be a string.")
	return {"ok": true, "snapshot": {}, "error": ""}


func _payload(generation: int, validated_state: Dictionary) -> Dictionary:
	return {
		"format_version": FORMAT_VERSION,
		"generation": generation,
		"progress": validated_state["progress"],
		"economy": validated_state["economy"],
		"world": validated_state["world"],
		"narratives": validated_state["narratives"],
		"nursery": validated_state["nursery"],
		"collections": validated_state["collections"],
		"hubs": validated_state["hubs"]
	}


# The payload a format 2 file was digested from.
func _previous_payload(generation: int, validated_state: Dictionary) -> Dictionary:
	return {
		"format_version": PREVIOUS_FORMAT_VERSION,
		"generation": generation,
		"board": validated_state["board"],
		"progress": validated_state["progress"],
		"generator": validated_state["generator"],
		"orders": validated_state["orders"],
		"economy": validated_state["economy"]
	}


# The world data of a game that has only entered the default dimension.
func _single_dimension_world(board_data: Variant, generator_data: Variant, order_data: Variant) -> Dictionary:
	var dimension_id: String = WORLD_STATE_SCRIPT.DEFAULT_DIMENSION_ID
	return {
		"active_dimension_id": dimension_id,
		"unlocked_dimension_ids": [dimension_id],
		"visited_dimension_ids": [dimension_id],
		"current_story_chapter_id": "",
		"dimensions": {
			dimension_id: {"board": board_data, "generator": generator_data, "orders": order_data}
		},
		"nursery_tray": NURSERY_TRAY_STATE_SCRIPT.new().call("to_data")
	}


# Data for the format 3 sections that a single-board game does not have yet.
func _default_sections() -> Dictionary:
	return {
		"narratives": {
			"story": STORY_STATE_SCRIPT.new().call("to_data"),
			"quests": QUEST_STATE_SCRIPT.new().call("to_data")
		},
		"nursery": NURSERY_STATE_SCRIPT.new().call("to_data"),
		"collections": COLLECTIBLE_STATE_SCRIPT.new().call("to_data"),
		"hubs": HUB_STATE_SCRIPT.new().call("to_data")
	}


func _validate_current_state(
	world_data: Variant,
	progress_data: Variant,
	economy_data: Variant,
	narratives_data: Variant,
	nursery_data: Variant,
	collections_data: Variant,
	hubs_data: Variant,
	catalog: ItemCatalog
) -> Dictionary:
	if catalog == null:
		return _failure("A validated item catalog is required for save snapshots.")
	var content_error: String = _ensure_content(catalog)
	if not content_error.is_empty():
		return _failure(content_error)
	var progress: Variant = PROGRESS_STATE_SCRIPT.new()
	if not bool(progress.call("load_data", progress_data)):
		return _failure("Invalid saved progress: %s" % str(progress.get("error_message")))
	var economy: Variant = ECONOMY_STATE_SCRIPT.new()
	if not bool(economy.call("load_data", economy_data)):
		return _failure("Invalid saved economy: %s" % str(economy.get("error_message")))
	if (
		typeof(narratives_data) != TYPE_DICTIONARY
		or not _has_exact_keys(narratives_data, ["story", "quests"])
	):
		return _failure("Invalid saved narratives: expected exactly story and quests.")
	var story: Variant = STORY_STATE_SCRIPT.new()
	if not bool(story.call("load_data", narratives_data["story"])):
		return _failure("Invalid saved story: %s" % str(story.get("error_message")))
	var quests: Variant = QUEST_STATE_SCRIPT.new()
	if not bool(quests.call("load_data", narratives_data["quests"])):
		return _failure("Invalid saved quests: %s" % str(quests.get("error_message")))
	var nursery: Variant = NURSERY_STATE_SCRIPT.new()
	if not bool(nursery.call("load_data", nursery_data)):
		return _failure("Invalid saved nursery: %s" % str(nursery.get("error_message")))
	var tray_capacity: int = 4
	if _nursery_catalog != null:
		tray_capacity = HubEffects.tray_capacity(
			nursery.get("installed_upgrade_ids"), _nursery_catalog
		)
	var world: Variant = WORLD_STATE_SCRIPT.new()
	if not bool(world.call(
		"load_data", world_data, catalog, _generator_catalog, _order_catalog, null, tray_capacity
	)):
		return _failure("Invalid saved world: %s" % str(world.get("error_message")))
	var collections: Variant = COLLECTIBLE_STATE_SCRIPT.new()
	if not bool(collections.call("load_data", collections_data)):
		return _failure("Invalid saved collections: %s" % str(collections.get("error_message")))
	var hubs: Variant = HUB_STATE_SCRIPT.new()
	if not bool(hubs.call("load_data", hubs_data)):
		return _failure("Invalid saved hubs: %s" % str(hubs.get("error_message")))
	if _introduction_catalog != null:
		var ids: Array = hubs.get("seen_introduction_ids")
		ids.append_array(hubs.get("pending_introduction_ids"))
		for id: String in ids:
			if not _introduction_catalog.has_introduction(id):
				return _failure("Invalid saved hubs: unknown introduction ID '%s'." % id)
	return {
		"ok": true,
		"progress": progress.call("to_data"),
		"economy": economy.call("to_data"),
		"world": world.call("to_data"),
		"narratives": {"story": story.call("to_data"), "quests": quests.call("to_data")},
		"nursery": nursery.call("to_data"),
		"collections": collections.call("to_data"),
		"hubs": hubs.call("to_data"),
		"error": ""
	}


func _validate_state(
	board_data: Variant,
	progress_data: Variant,
	generator_data: Variant,
	order_data: Variant,
	economy_data: Variant,
	catalog: ItemCatalog
) -> Dictionary:
	if catalog == null:
		return _failure("A validated item catalog is required for save snapshots.")
	var content_error: String = _ensure_content(catalog)
	if not content_error.is_empty():
		return _failure(content_error)
	var board: Variant = BOARD_STATE_SCRIPT.new()
	if not bool(board.call("load_data", board_data, catalog)):
		return _failure("Invalid saved board: %s" % str(board.get("error_message")))
	var progress: Variant = PROGRESS_STATE_SCRIPT.new()
	if not bool(progress.call("load_data", progress_data)):
		return _failure("Invalid saved progress: %s" % str(progress.get("error_message")))
	var generator: Variant = GENERATOR_STATE_SCRIPT.new()
	if not bool(generator.call("load_data", generator_data, _generator_catalog)):
		return _failure("Invalid saved generator: %s" % str(generator.get("error_message")))
	var orders: Variant = ORDER_STATE_SCRIPT.new()
	if not bool(orders.call("load_data", order_data, _order_catalog)):
		return _failure("Invalid saved orders: %s" % str(orders.get("error_message")))
	var economy: Variant = ECONOMY_STATE_SCRIPT.new()
	if not bool(economy.call("load_data", economy_data)):
		return _failure("Invalid saved economy: %s" % str(economy.get("error_message")))
	var board_error: String = str(generator.call("check_board", board, catalog, _generator_catalog))
	if not board_error.is_empty():
		return _failure("Invalid saved generator: %s" % board_error)
	return {
		"ok": true,
		"board": board.call("to_data"),
		"progress": progress.call("to_data"),
		"generator": generator.call("to_data"),
		"orders": orders.call("to_data"),
		"economy": economy.call("to_data"),
		"error": ""
	}


# Loads the default generator/order definitions against catalog unless shared ones were set.
func _ensure_content(catalog: ItemCatalog) -> String:
	if _nursery_catalog != null:
		return _content_error
	if _content_item_catalog == catalog and _generator_catalog != null and _nursery_catalog != null:
		return _content_error
	_content_item_catalog = catalog
	_content_error = ""
	if not _content_injected:
		var generators: GeneratorCatalog = GENERATOR_CATALOG_SCRIPT.new()
		if not generators.load_from_file(catalog):
			_generator_catalog = null
			_content_error = "Generator definitions are unavailable: %s" % generators.error_message
			return _content_error
		var orders: OrderCatalog = ORDER_CATALOG_SCRIPT.new()
		if not orders.load_from_file(catalog):
			_generator_catalog = null
			_content_error = "Order definitions are unavailable: %s" % orders.error_message
			return _content_error
		_generator_catalog = generators
		_order_catalog = orders
	var nursery: NurseryCatalog = NURSERY_CATALOG_SCRIPT.new()
	if not nursery.load_from_file():
		_generator_catalog = null
		_content_error = "Nursery upgrade definitions are unavailable: %s" % nursery.error_message
		return _content_error
	_nursery_catalog = nursery
	return ""


func _digest(payload: Dictionary) -> String:
	var context: HashingContext = HashingContext.new()
	if context.start(HashingContext.HASH_SHA256) != OK:
		return ""
	if context.update(JSON.stringify(payload, "", true).to_utf8_buffer()) != OK:
		return ""
	return context.finish().hex_encode()


func _has_exact_keys(value: Dictionary, expected_keys: Array[String]) -> bool:
	if value.size() != expected_keys.size():
		return false
	for key: String in expected_keys:
		if not value.has(key):
			return false
	return true


func _is_integer_value(value: Variant) -> bool:
	if typeof(value) == TYPE_INT:
		return true
	if typeof(value) != TYPE_FLOAT:
		return false
	var number: float = float(value)
	return is_finite(number) and number == floor(number)


func _failure(message: String) -> Dictionary:
	return {"ok": false, "snapshot": {}, "error": message}
