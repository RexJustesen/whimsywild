extends RefCounted

# Prototype sprites approved by the director (see docs/ASSET_REGISTER.md). Every lookup
# returns null when a file is missing so callers can fall back to text.

const ITEM_DIR: String = "res://assets/sprites/items/"
const MARKS_DIR: String = "res://assets/sprites/marks/"

static var _cache: Dictionary = {}


static func item_texture(item_id: String) -> Texture2D:
	return _load("%s%s.png" % [ITEM_DIR, item_id])


static func mark_icon(currency_id: String) -> Texture2D:
	return _load("%s%s_icon.png" % [MARKS_DIR, currency_id])


static func mark_large(currency_id: String) -> Texture2D:
	return _load("%s%s_large.png" % [MARKS_DIR, currency_id])


static func _load(path: String) -> Texture2D:
	if _cache.has(path):
		return _cache[path]
	var texture: Texture2D = null
	if ResourceLoader.exists(path):
		texture = load(path) as Texture2D
	_cache[path] = texture
	return texture
