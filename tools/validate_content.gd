extends SceneTree

# Headless content preflight: loads res://data/content_manifest.json through ContentRegistry and
# exits nonzero with the registry's first problem or any progression error. Known-unreachable
# content is printed as NOTE lines and does not fail. Run:
#   Godot --headless --path . --script res://tools/validate_content.gd


func _initialize() -> void:
	var registry: ContentRegistry = ContentRegistry.new()
	if not registry.load_from_file():
		printerr("CONTENT INVALID: %s" % registry.error_message)
		quit(1)
		return
	var art_error: String = _validate_hub_assets(registry.assets)
	if not art_error.is_empty():
		printerr("CONTENT INVALID: %s" % art_error)
		quit(1)
		return
	var report: Dictionary = registry.reachability_report()
	if not (report["errors"] as Array).is_empty():
		for line: Variant in report["errors"]:
			printerr("CONTENT INVALID: %s" % str(line))
		quit(1)
		return
	print("CONTENT OK: %d dimensions, %d characters, %d families, %d species, %d scenes, %d quests, %d hubs, %d goals, %d introductions, %d assets." % [
		registry.dimensions.get_all_definitions().size(), registry.characters.get_all_definitions().size(),
		registry.botanicals.get_all_families().size(), registry.botanicals.get_all_species().size(),
		registry.dialogue.get_all_scenes().size(), registry.quests.get_all_definitions().size(),
		registry.hubs.get_all_definitions().size(), registry.goals.get_all_definitions().size(),
		registry.introductions.introduction_ids().size(), registry.assets.get_all_entries().size()
	])
	for dimension_id: String in registry.placeholder_dimension_ids():
		print("NOTE: Dimension '%s' owns no native items yet; its board uses the default placeholder generator and exclusivity is not enforced there." % dimension_id)
	for line: Variant in report["known_unreachable"]:
		print("NOTE: %s" % str(line))
	quit(0)


func _validate_hub_assets(manifest: AssetManifest) -> String:
	for entry: Dictionary in manifest.get_all_entries():
		var category: String = str(entry.get("category", ""))
		if category not in ["hub_piece", "hub_backdrop"] \
				or AssetManifest.lifecycle_rank(str(entry.get("lifecycle", ""))) \
				< AssetManifest.lifecycle_rank("approved"):
			continue
		var path: String = str(entry.get("canonical_path", ""))
		if path.get_extension().to_lower() != "png":
			return "Approved hub art '%s' must use a PNG file." % str(entry.get("asset_id", ""))
		if not FileAccess.file_exists(path):
			return "Approved hub art '%s' has no production PNG at %s." % [str(entry.get("asset_id", "")), path]
		var image: Image = Image.new()
		var load_error: Error = image.load(ProjectSettings.globalize_path(path))
		if load_error != OK:
			return "Approved hub art '%s' could not load its PNG (%s)." % [
				str(entry.get("asset_id", "")), error_string(load_error)
			]
		if category == "hub_backdrop":
			if image.get_width() != 720 or image.get_height() != 1280:
				return "Hub backdrop '%s' must be exactly 720x1280." % str(entry.get("asset_id", ""))
			continue
		if image.detect_alpha() == Image.ALPHA_NONE:
			return "Approved hub art '%s' must have an alpha channel." % str(entry.get("asset_id", ""))
		if maxi(image.get_width(), image.get_height()) > 384:
			return "Hub piece '%s' exceeds the 384px long-edge budget." % str(entry.get("asset_id", ""))
		if not _has_transparent_border(image):
			return "Hub piece '%s' needs a fully transparent one-pixel border." % str(entry.get("asset_id", ""))
	return ""


func _has_transparent_border(image: Image) -> bool:
	for x: int in range(image.get_width()):
		if image.get_pixel(x, 0).a > 0.0 or image.get_pixel(x, image.get_height() - 1).a > 0.0:
			return false
	for y: int in range(1, image.get_height() - 1):
		if image.get_pixel(0, y).a > 0.0 or image.get_pixel(image.get_width() - 1, y).a > 0.0:
			return false
	return true
