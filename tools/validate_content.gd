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
	var report: Dictionary = registry.reachability_report()
	if not (report["errors"] as Array).is_empty():
		for line: Variant in report["errors"]:
			printerr("CONTENT INVALID: %s" % str(line))
		quit(1)
		return
	print("CONTENT OK: %d dimensions, %d characters, %d families, %d species, %d scenes, %d quests, %d assets." % [
		registry.dimensions.get_all_definitions().size(), registry.characters.get_all_definitions().size(),
		registry.botanicals.get_all_families().size(), registry.botanicals.get_all_species().size(),
		registry.dialogue.get_all_scenes().size(), registry.quests.get_all_definitions().size(),
		registry.assets.get_all_entries().size()
	])
	for dimension_id: String in registry.placeholder_dimension_ids():
		print("NOTE: Dimension '%s' owns no native items yet; its board uses the default placeholder generator and exclusivity is not enforced there." % dimension_id)
	for line: Variant in report["known_unreachable"]:
		print("NOTE: %s" % str(line))
	quit(0)
