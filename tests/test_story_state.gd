extends RefCounted

# Smoke test only; later tasks extend this suite with StoryState behavior.
# Story catalog validation itself is covered by test_narrative_catalog.gd.

const FIXTURES: Script = preload("res://tests/support/content_fixtures.gd")


func run() -> Dictionary:
	var failures: Array[String] = []
	var registry: ContentRegistry = FIXTURES.loaded_registry()
	var scene: Dictionary = registry.dialogue.get_scene("verdant_arrival_one")
	if scene.is_empty() or not registry.dialogue.has_chapter(str(scene.get("chapter_id", ""))):
		failures.append("the registry should expose the first scene and its chapter.")
	return {"tests_run": 1, "failures": failures}
