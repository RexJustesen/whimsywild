extends RefCounted

const ItemArtScript = preload("res://scripts/ui/item_art.gd")

const SEED_PATH: String = "res://assets/sprites/items/moonflower_seed.png"
const SPROUT_PATH: String = "res://assets/sprites/items/moonflower_sprout.png"
const BLOOM_PATH: String = "res://assets/sprites/items/moonflower_bloom.png"
const VERDANT_ASSET_ID: String = "environment_verdant_hollow_background"
const LIFECYCLES: Array[String] = [
	"planned", "prompt_prepared", "generated", "awaiting_review", "approved", "integrated", "validated"
]


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	ItemArtScript.use_manifest(null)
	tests_run += 1
	_test_lanternshroom_sprites_resolve_through_the_manifest(failures)
	tests_run += 1
	_test_only_approved_or_later_assets_load(failures)
	tests_run += 1
	_test_unapproved_entry_blocks_the_path_convention(failures)
	tests_run += 1
	_test_convention_is_the_fallback_then_null(failures)
	tests_run += 1
	_test_latest_approved_revision_wins(failures)
	tests_run += 1
	_test_portraits_require_approval_and_prefer_the_expression(failures)
	tests_run += 1
	_test_backgrounds_load_on_demand_and_release(failures)
	tests_run += 1
	_test_nursery_stage_art_falls_back_to_stage_zero(failures)
	ItemArtScript.use_manifest(null)
	return {"tests_run": tests_run, "failures": failures}


func _test_lanternshroom_sprites_resolve_through_the_manifest(failures: Array[String]) -> void:
	ItemArtScript.use_manifest(null)
	for item_id: String in [
		"lanternshroom_spore", "lanternshroom_pinhead", "lanternshroom_button",
		"lanternshroom_cap", "lanternshroom_great_lantern", "moonflower_seed"
	]:
		var texture: Texture2D = ItemArtScript.item_texture(item_id)
		if texture == null or texture.get_size() != Vector2(192, 192):
			failures.append("manifest art: %s did not resolve to a 192x192 sprite." % item_id)
	if ItemArtScript.item_texture("lanternshroom_spore").resource_path.contains("botanicals/lanternshroom") == false:
		failures.append("manifest art: the Lanternshroom spore must load from its manifest canonical_path.")
	for item_id: String in ["no_such_item"]:
		if ItemArtScript.item_texture(item_id) != null:
			failures.append("manifest art: %s has no art and must fall back to text." % item_id)


func _test_only_approved_or_later_assets_load(failures: Array[String]) -> void:
	for lifecycle: String in LIFECYCLES:
		var manifest: AssetManifest = _manifest([_entry("probe_sprite", "botanical_sprite", "gate_probe", lifecycle, SEED_PATH)], failures)
		ItemArtScript.use_manifest(manifest)
		var expected: bool = AssetManifest.lifecycle_rank(lifecycle) >= AssetManifest.lifecycle_rank("approved")
		if (ItemArtScript.item_texture("gate_probe") != null) != expected:
			failures.append("lifecycle gate: a '%s' sprite must %s." % [lifecycle, "load" if expected else "not load"])
		var background: AssetManifest = _manifest([_entry("probe_background", "environment", "gate_world", lifecycle, "res://assets/illustrations/dimensions/verdant_hollow.png")], failures)
		ItemArtScript.use_manifest(background)
		if (ItemArtScript.background_texture("probe_background") != null) != expected:
			failures.append("lifecycle gate: a '%s' background must %s." % [lifecycle, "load" if expected else "not load"])
		ItemArtScript.release_background()


func _test_unapproved_entry_blocks_the_path_convention(failures: Array[String]) -> void:
	# assets/sprites/items/moonflower_sprout.png exists, but a manifest entry says it is not approved.
	var manifest: AssetManifest = _manifest([_entry("sprout_review", "botanical_sprite", "moonflower_sprout", "awaiting_review", "res://assets/sprites/items/review_copy.png")], failures)
	ItemArtScript.use_manifest(manifest)
	if ItemArtScript.item_texture("moonflower_sprout") != null:
		failures.append("lifecycle gate: an unapproved manifest entry must not fall back to the path convention.")


func _test_convention_is_the_fallback_then_null(failures: Array[String]) -> void:
	ItemArtScript.use_manifest(_manifest([], failures))
	if ItemArtScript.item_texture("moonflower_bloom") == null:
		failures.append("convention: an item the manifest does not list must still load from assets/sprites/items.")
	if ItemArtScript.item_texture("not_an_item") != null:
		failures.append("convention: an unknown item must return null so the text fallback is used.")
	if ItemArtScript.mark_icon("bronze_marks") == null or ItemArtScript.mark_large("gold_marks") == null:
		failures.append("convention: Mark icons must keep loading by their path convention.")


func _test_latest_approved_revision_wins(failures: Array[String]) -> void:
	var first: Dictionary = _entry("revision_one", "botanical_sprite", "revised_item", "integrated", SEED_PATH)
	var second: Dictionary = _entry("revision_two", "botanical_sprite", "revised_item", "generated", SPROUT_PATH)
	second["revision"] = 2
	second["supersedes"] = "revision_one"
	ItemArtScript.use_manifest(_manifest([first, second], failures))
	var texture: Texture2D = ItemArtScript.item_texture("revised_item")
	if texture == null or texture.resource_path != SEED_PATH:
		failures.append("revisions: an unapproved newer revision must not replace the approved one.")
	var approved_second: Dictionary = second.duplicate(true)
	approved_second["lifecycle"] = "integrated"
	approved_second["approved_on"] = "2026-12-15"
	approved_second.merge({"width": 192, "height": 192, "alpha": true})
	ItemArtScript.use_manifest(_manifest([first, approved_second], failures))
	texture = ItemArtScript.item_texture("revised_item")
	if texture == null or texture.resource_path != SPROUT_PATH:
		failures.append("revisions: the newest approved revision must be used.")


func _test_portraits_require_approval_and_prefer_the_expression(failures: Array[String]) -> void:
	ItemArtScript.use_manifest(null)
	var wick_dir: String = "res://assets/sprites/characters/wick_candlewhisk/"
	for expression_id: String in ["neutral", "delighted", "worried"]:
		if ItemArtScript.portrait_texture("wick_candlewhisk", expression_id) == null:
			failures.append("portraits: Wick's approved portrait must load (%s)." % expression_id)
		if ItemArtScript.portrait_path("wick_candlewhisk", expression_id) != "%sportrait_%s.png" % [wick_dir, expression_id]:
			failures.append("portraits: Wick's %s expression must resolve to its own image." % expression_id)
	if ItemArtScript.portrait_path("wick_candlewhisk", "unlisted") != wick_dir + "portrait_neutral.png":
		failures.append("portraits: an unknown Wick expression must fall back to the neutral portrait.")
	if ItemArtScript.portrait_texture("night_visitor", "neutral") != null:
		failures.append("portraits: a character without approved art must not load a portrait.")
	var base: String = "res://assets/sprites/characters/probe/"
	var entries: Array[Dictionary] = [
		_entry("probe_neutral", "character_portrait", "probe", "approved", base + "portrait_neutral.png"),
		_entry("probe_glad", "character_portrait", "probe", "integrated", base + "portrait_glad.png"),
		_entry("probe_sad", "character_portrait", "probe", "generated", base + "portrait_sad.png"),
		_entry("other_neutral", "character_portrait", "other", "planned", "res://assets/sprites/characters/other/portrait_neutral.png")
	]
	ItemArtScript.use_manifest(_manifest(entries, failures))
	if ItemArtScript.portrait_path("probe", "glad") != base + "portrait_glad.png":
		failures.append("portraits: an approved expression image must be chosen for that expression.")
	if ItemArtScript.portrait_path("probe", "sad") != base + "portrait_neutral.png":
		failures.append("portraits: an unapproved expression must fall back to the approved neutral portrait.")
	if ItemArtScript.portrait_path("probe", "unlisted") != base + "portrait_neutral.png":
		failures.append("portraits: an expression without its own image must use the neutral portrait.")
	if not ItemArtScript.portrait_path("other", "neutral").is_empty() or ItemArtScript.portrait_texture("other", "neutral") != null:
		failures.append("portraits: a planned portrait must not be offered.")
	if ItemArtScript.portrait_texture("probe", "glad") != null:
		failures.append("portraits: an approved entry whose file is missing must return null, not fail.")


func _test_backgrounds_load_on_demand_and_release(failures: Array[String]) -> void:
	ItemArtScript.use_manifest(null)
	ItemArtScript.release_background()
	if not ItemArtScript.loaded_backgrounds().is_empty():
		failures.append("backgrounds: nothing may be loaded before it is requested.")
	var texture: Texture2D = ItemArtScript.background_texture(VERDANT_ASSET_ID)
	if texture == null or texture.get_size() != Vector2(1024, 1536):
		failures.append("backgrounds: the approved Verdant Hollow background must load at 1024x1536.")
	if _held() != VERDANT_ASSET_ID:
		failures.append("backgrounds: only the requested environment may be held (%s)." % _held())
	for asset_id: String in ["environment_cloudmere_isles", "environment_nursery_stage_1", "ui_bronze_marks_icon", "no_such_asset", ""]:
		if ItemArtScript.background_texture(asset_id) != null:
			failures.append("backgrounds: '%s' is planned, not an environment, or unknown and must not load." % asset_id)
	if _held() != VERDANT_ASSET_ID:
		failures.append("backgrounds: refused lookups must not load or hold anything.")
	ItemArtScript.release_background("environment_cloudmere_isles")
	if _held() != VERDANT_ASSET_ID:
		failures.append("backgrounds: releasing an unheld id must change nothing.")
	ItemArtScript.release_background(VERDANT_ASSET_ID)
	if not ItemArtScript.loaded_backgrounds().is_empty():
		failures.append("backgrounds: a released environment must not stay cached.")


func _test_nursery_stage_art_falls_back_to_stage_zero(failures: Array[String]) -> void:
	ItemArtScript.use_manifest(null)
	if ItemArtScript.nursery_asset_id(0) != "environment_nursery_neglected":
		failures.append("nursery art: stage 0 must resolve to the approved neglected-nursery image.")
	for stage: int in range(1, 7):
		if ItemArtScript.nursery_asset_id(stage) != "environment_nursery_neglected":
			failures.append("nursery art: unapproved stage %d must fall back to stage 0." % stage)
	var dir: String = "res://assets/illustrations/dimensions/"
	var entries: Array[Dictionary] = [
		_entry("stage_zero", "environment", "nursery", "planned", dir + "nursery_stage_0.png"),
		_entry("stage_one", "environment", "nursery", "integrated", dir + "nursery_stage_1.png")
	]
	ItemArtScript.use_manifest(_manifest(entries, failures))
	if ItemArtScript.nursery_asset_id(1) != "stage_one":
		failures.append("nursery art: an approved stage image must be used for its stage.")
	if not ItemArtScript.nursery_asset_id(2).is_empty() or not ItemArtScript.nursery_asset_id(0).is_empty():
		failures.append("nursery art: with no approved stage 0 image the answer must be empty (cream panel).")


func _held() -> String:
	return ",".join(ItemArtScript.loaded_backgrounds())


func _entry(asset_id: String, category: String, entity_id: String, lifecycle: String, path: String) -> Dictionary:
	var entry: Dictionary = {
		"asset_id": asset_id, "category": category, "entity_id": entity_id, "batch_id": "test-batch",
		"revision": 1, "canonical_path": path, "format": "png", "lifecycle": lifecycle,
		"provenance": "unit test", "license_status": "approved"
	}
	var rank: int = AssetManifest.lifecycle_rank(lifecycle)
	if rank >= AssetManifest.lifecycle_rank("approved"):
		entry["approved_on"] = "2026-12-15"
	if rank >= AssetManifest.lifecycle_rank("integrated"):
		entry.merge({"width": 192, "height": 192, "alpha": true})
	if rank >= AssetManifest.lifecycle_rank("validated"):
		entry["mobile_preview_path"] = "art/previews/probe.png"
	return entry


func _manifest(entries: Array[Dictionary], failures: Array[String]) -> AssetManifest:
	var manifest: AssetManifest = AssetManifest.new()
	if not manifest.load_definitions(entries):
		failures.append("test setup: the probe manifest was rejected: %s" % manifest.error_message)
	return manifest
