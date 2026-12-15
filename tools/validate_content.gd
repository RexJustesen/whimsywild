extends SceneTree

# Headless content preflight: loads res://data/content_manifest.json through ContentRegistry and
# exits nonzero with the registry's first problem. Run:
#   Godot --headless --path . --script res://tools/validate_content.gd


func _initialize() -> void:
	var registry: ContentRegistry = ContentRegistry.new()
	if not registry.load_from_file():
		printerr("CONTENT INVALID: %s" % registry.error_message)
		quit(1)
		return
	print("CONTENT OK: %d dimensions, %d characters, %d families, %d species, %d scenes, %d quests, %d assets." % [
		registry.dimensions.get_all_definitions().size(), registry.characters.get_all_definitions().size(),
		registry.botanicals.get_all_families().size(), registry.botanicals.get_all_species().size(),
		registry.dialogue.get_all_scenes().size(), registry.quests.get_all_definitions().size(),
		registry.assets.get_all_entries().size()
	])
	quit(0)
