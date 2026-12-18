extends RefCounted

# Art lookup for the UI. Sprites resolve through the asset manifest (data/assets.json) first and
# fall back to the original path convention for prototypes that predate it. An asset whose
# lifecycle is below "approved" is never loaded, and every lookup returns null when art is missing
# so callers can fall back to text or a plain panel.

const ITEM_DIR: String = "res://assets/sprites/items/"
const MARKS_DIR: String = "res://assets/sprites/marks/"
const ITEM_CATEGORIES: Array[String] = ["botanical_sprite", "generator", "collectible"]
const PORTRAIT_CATEGORY: String = "character_portrait"
const ENVIRONMENT_CATEGORY: String = "environment"
const NEUTRAL_EXPRESSION: String = "neutral"
const NURSERY_ENTITY_ID: String = "nursery"

static var _cache: Dictionary = {}
static var _paths: Dictionary = {}
static var _backgrounds: Dictionary = {}
static var _manifest: AssetManifest = null


# Replaces the manifest (tests); null restores the lazily loaded data/assets.json manifest.
static func use_manifest(manifest: AssetManifest) -> void:
	_manifest = manifest
	_cache.clear()
	_paths.clear()
	_backgrounds.clear()


static func item_texture(item_id: String) -> Texture2D:
	var path: String = _item_path(item_id)
	return null if path.is_empty() else _load(path)


static func mark_icon(currency_id: String) -> Texture2D:
	return _load("%s%s_icon.png" % [MARKS_DIR, currency_id])


static func mark_large(currency_id: String) -> Texture2D:
	return _load("%s%s_large.png" % [MARKS_DIR, currency_id])


# The approved portrait for a character: the requested expression when it has its own image, else
# the neutral one, else any approved portrait. Null while no portrait is approved.
static func portrait_texture(character_id: String, expression_id: String = NEUTRAL_EXPRESSION) -> Texture2D:
	var path: String = portrait_path(character_id, expression_id)
	return null if path.is_empty() else _load(path)


# The canonical path chosen by portrait_texture, or "" when the character has no approved portrait.
static func portrait_path(character_id: String, expression_id: String = NEUTRAL_EXPRESSION) -> String:
	var by_name: Dictionary = {}
	var first_path: String = ""
	for entry: Dictionary in _entries():
		if str(entry["entity_id"]) != character_id or str(entry["category"]) != PORTRAIT_CATEGORY:
			continue
		if not _is_approved(entry):
			continue
		var path: String = str(entry["canonical_path"])
		by_name[path.get_file().get_basename()] = path
		if first_path.is_empty():
			first_path = path
	return str(by_name.get("portrait_%s" % expression_id, by_name.get("portrait_%s" % NEUTRAL_EXPRESSION, first_path)))


# Large environment images are loaded only when asked for and held until released.
static func background_texture(asset_id: String) -> Texture2D:
	if _backgrounds.has(asset_id):
		return _backgrounds[asset_id]
	var manifest: AssetManifest = _active_manifest()
	if asset_id.is_empty() or manifest == null or not manifest.has_asset(asset_id):
		return null
	var entry: Dictionary = manifest.get_entry(asset_id)
	if str(entry["category"]) != ENVIRONMENT_CATEGORY or not _is_approved(entry):
		return null
	var path: String = str(entry["canonical_path"])
	if not ResourceLoader.exists(path):
		return null
	var texture: Texture2D = load(path) as Texture2D
	if texture != null:
		_backgrounds[asset_id] = texture
	return texture


# Drops the held image for one environment, or for all of them when no id is given.
static func release_background(asset_id: String = "") -> void:
	if asset_id.is_empty():
		_backgrounds.clear()
	else:
		_backgrounds.erase(asset_id)


# Hub pieces are approved-only transparent overlays. They return null until a production
# piece is registered and approved, so the hub uses a labelled placeholder in the meantime.
static func hub_piece_texture(hub_id: String, area_id: String, state_id: String) -> Texture2D:
	var entity_id: String = "%s_%s" % [hub_id, area_id]
	var suffix: String = "_%s" % state_id
	for entry: Dictionary in _entries():
		if str(entry.get("category", "")) != "hub_piece":
			continue
		if str(entry.get("entity_id", "")) != entity_id:
			continue
		if not str(entry.get("canonical_path", "")).get_basename().ends_with(suffix):
			continue
		if not _is_approved(entry):
			continue
		var path: String = str(entry["canonical_path"])
		if ResourceLoader.exists(path):
			return _load(path)
	return null


static func hub_backdrop_texture(hub_id: String) -> Texture2D:
	var manifest: AssetManifest = _active_manifest()
	if manifest == null:
		return null
	for entry: Dictionary in manifest.get_all_entries():
		if str(entry.get("category", "")) != "hub_backdrop":
			continue
		if str(entry.get("entity_id", "")) != hub_id or not _is_approved(entry):
			continue
		var path: String = str(entry["canonical_path"])
		if ResourceLoader.exists(path):
			var texture: Texture2D = _load(path)
			if texture != null:
				_backgrounds[str(entry["asset_id"])] = texture
			return texture
	return null


static func loaded_backgrounds() -> Array[String]:
	var ids: Array[String] = []
	for asset_id: Variant in _backgrounds.keys():
		ids.append(str(asset_id))
	return ids


# The asset for the nursery at a stage: that stage's approved image, else the stage 0 image, else "".
static func nursery_asset_id(stage: int) -> String:
	var entries: Array[Dictionary] = _entries()
	for candidate: int in [stage, 0]:
		var file_name: String = "nursery_stage_%d.png" % candidate
		for entry: Dictionary in entries:
			if (
				str(entry["entity_id"]) == NURSERY_ENTITY_ID and str(entry["category"]) == ENVIRONMENT_CATEGORY
				and str(entry["canonical_path"]).get_file() == file_name and _is_approved(entry)
			):
				return str(entry["asset_id"])
	return ""


static func _item_path(item_id: String) -> String:
	if _paths.has(item_id):
		return _paths[item_id]
	var listed: bool = false
	var best: Dictionary = {}
	for entry: Dictionary in _entries():
		if str(entry["entity_id"]) != item_id or not ITEM_CATEGORIES.has(str(entry["category"])):
			continue
		listed = true
		if _is_approved(entry) and (best.is_empty() or int(entry["revision"]) > int(best["revision"])):
			best = entry
	var path: String = ""
	if not best.is_empty() and ResourceLoader.exists(str(best["canonical_path"])):
		path = str(best["canonical_path"])
	elif not listed:
		path = "%s%s.png" % [ITEM_DIR, item_id]
	_paths[item_id] = path
	return path


static func _entries() -> Array[Dictionary]:
	var manifest: AssetManifest = _active_manifest()
	if manifest == null:
		return []
	return manifest.get_all_entries()


static func _is_approved(entry: Dictionary) -> bool:
	return not entry.is_empty() and AssetManifest.lifecycle_rank(str(entry["lifecycle"])) >= AssetManifest.lifecycle_rank("approved")


static func _active_manifest() -> AssetManifest:
	if _manifest == null:
		var loaded: AssetManifest = AssetManifest.new()
		if loaded.load_from_file():
			_manifest = loaded
	return _manifest


static func _load(path: String) -> Texture2D:
	if _cache.has(path):
		return _cache[path]
	var texture: Texture2D = null
	if ResourceLoader.exists(path):
		texture = load(path) as Texture2D
	_cache[path] = texture
	return texture
