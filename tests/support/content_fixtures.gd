extends RefCounted

# Inline, minimal but complete content for ContentRegistry and catalog tests. Every call
# returns fresh data so a test can mutate it freely.

const GENERATOR_ID: String = "moonflower_generator"


static func asset(asset_id: String, category: String, entity_id: String) -> Dictionary:
	return {
		"asset_id": asset_id,
		"category": category,
		"entity_id": entity_id,
		"batch_id": "batch_001",
		"revision": 1,
		"canonical_path": "res://assets/test/%s.png" % asset_id,
		"format": "png",
		"lifecycle": "planned",
		"provenance": "Original test fixture.",
		"license_status": "unreviewed"
	}


static func assets() -> Array:
	return [
		asset("verdant_hollow_environment", "environment", "verdant_hollow"),
		asset("cloudmere_environment", "environment", "cloudmere_isles"),
		asset("greenhouse_background", "environment", "greenhouse"),
		asset("wren_portrait", "character_portrait", "wren_gardener"),
		asset("moonflower_card_art", "collectible", "moonflower_card"),
		asset("greenhouse_bench_state", "ui", "greenhouse_bench")
	]


static func dimensions() -> Array:
	return [
		{
			"id": "verdant_hollow",
			"display_name": "Verdant Hollow",
			"status": "canonical",
			"plant_family_ids": ["moonflower_family"],
			"character_ids": ["wren_gardener"],
			"generator_ids": [GENERATOR_ID],
			"item_chain_ids": ["moonflower_chain"],
			"order_ids": ["moonflower_first_request"],
			"quest_ids": ["first_bloom_quest"],
			"collectible_ids": ["moonflower_card"],
			"story_chapter_ids": ["verdant_arrival"],
			"unlock": {"prerequisites": []},
			"board_width": 5,
			"board_height": 6,
			"environment_asset_id": "verdant_hollow_environment"
		},
		{
			"id": "cloudmere_isles",
			"display_name": "Cloudmere Isles",
			"status": "planned",
			"plant_family_ids": [],
			"character_ids": [],
			"story_chapter_ids": [],
			"unlock": {"prerequisites": [{"type": "completed_quest", "target_id": "first_bloom_quest"}]},
			"board_width": 5,
			"board_height": 6,
			"environment_asset_id": "cloudmere_environment"
		}
	]


static func locations() -> Array:
	return [{
		"id": "greenhouse",
		"owner_id": "nursery",
		"display_name": "Greenhouse",
		"background_asset_id": "greenhouse_background"
	}]


static func characters() -> Array:
	return [{
		"id": "wren_gardener",
		"full_name": "Wren Thistledown",
		"home_dimension_id": "verdant_hollow",
		"expression_ids": ["happy", "curious"],
		"introduction_scene_id": "verdant_arrival_one",
		"quest_ids": ["first_bloom_quest"],
		"order_ids": ["moonflower_first_request"],
		"portrait_asset_id": "wren_portrait"
	}]


static func botanical_families() -> Array:
	return [
		{
			"kind": "family",
			"id": "moonflower_family",
			"display_name": "Moonflowers",
			"native_dimension_id": "verdant_hollow",
			"rarity": "common",
			"merge_chain_ids": ["moonflower_chain"],
			"generator_ids": [GENERATOR_ID],
			"character_ids": ["wren_gardener"]
		},
		{
			"kind": "merge_chain",
			"id": "moonflower_chain",
			"family_id": "moonflower_family",
			"item_ids": ["moonflower_seed", "moonflower_sprout", "moonflower_bloom"],
			"tier_to_item_map": {"1": "moonflower_seed", "2": "moonflower_sprout", "3": "moonflower_bloom"},
			"native_dimension_id": "verdant_hollow",
			"generator_id": GENERATOR_ID
		}
	]


static func botanical_species() -> Array:
	return [[{
		"id": "moonflower",
		"display_name": "Moonflower",
		"family_id": "moonflower_family",
		"native_dimension_id": "verdant_hollow",
		"rarity": "common",
		"generator_id": GENERATOR_ID,
		"merge_chain_id": "moonflower_chain",
		"character_ids": ["wren_gardener"],
		"order_ids": ["moonflower_first_request"],
		"quest_ids": ["first_bloom_quest"]
	}]]


static func stories() -> Array:
	return [
		{
			"kind": "chapter",
			"id": "verdant_arrival",
			"dimension_id": "verdant_hollow",
			"title": "Arrival",
			"chapter_order": 1,
			"scene_ids": ["verdant_arrival_one", "verdant_arrival_two"]
		},
		scene("verdant_arrival_one", "verdant_arrival_two"),
		scene("verdant_arrival_two", null)
	]


static func scene(scene_id: String, next_scene_id: Variant) -> Dictionary:
	return {
		"kind": "scene",
		"id": scene_id,
		"chapter_id": "verdant_arrival",
		"location_id": "greenhouse",
		"characters_present": ["wren_gardener"],
		"objective": "Meet Wren.",
		"visual_composition": "Wren stands among the moonflowers.",
		"expressions": ["happy"],
		"actions": [],
		"dialogue_lines": [{"speaker_id": "wren_gardener", "text": "Welcome!", "expression_id": "happy"}],
		"player_interaction": "",
		"next_scene_id": next_scene_id
	}


static func quests() -> Array:
	return [{
		"id": "first_bloom_quest",
		"dimension_id": "verdant_hollow",
		"character_id": "wren_gardener",
		"title": "First Bloom",
		"objectives": [{"type": "fulfill_order", "target_id": "moonflower_first_request", "count": 1}],
		"reward_data": {"currency_id": "bronze_marks", "amount": 2},
		"related_story_scene_ids": ["verdant_arrival_one"]
	}]


static func collectibles() -> Array:
	return [{
		"id": "moonflower_card",
		"dimension_id": "verdant_hollow",
		"display_name": "Moonflower Card",
		"rarity": "common",
		"art_asset_id": "moonflower_card_art",
		"unlock_condition": {"type": "discover_item", "target_id": "moonflower_bloom"}
	}]


static func nursery_upgrades() -> Array:
	return [{
		"id": "greenhouse_bench",
		"display_name": "Greenhouse Bench",
		"mark_requirements": {"bronze_marks": 5},
		"visual_asset_state_id": "greenhouse_bench_state",
		"narrative_scene_id": "verdant_arrival_two",
		"prerequisites": [{"type": "unlocked_dimension", "target_id": "verdant_hollow"}]
	}]


static func items() -> Array:
	return [
		{"id": "moonflower_seed", "display_name": "Moonflower Seed", "tier": 1, "next_id": "moonflower_sprout"},
		{"id": "moonflower_sprout", "display_name": "Moonflower Sprout", "tier": 2, "next_id": "moonflower_bloom"},
		{"id": "moonflower_bloom", "display_name": "Moonflower Bloom", "tier": 3, "next_id": null},
		{"id": GENERATOR_ID, "display_name": "Moonflower Generator", "tier": 1, "next_id": null, "kind": "generator"}
	]


static func generators() -> Array:
	return [{
		"id": GENERATOR_ID,
		"display_name": "Moonflower Generator",
		"level": 1,
		"board_item_id": GENERATOR_ID,
		"output_item_id": "moonflower_seed"
	}]


static func orders() -> Array:
	return [{
		"id": "moonflower_first_request",
		"requester_role": "Visitor",
		"required_items": {"moonflower_bloom": 1},
		"reward_currency_id": "bronze_marks",
		"reward_amount": 4,
		"replacement_order_id": null,
		"dimension_id": "verdant_hollow",
		"requester_character_id": "wren_gardener"
	}]


# Raw content keyed like the content manifest; botanical_species is an array of per-file arrays.
static func content() -> Dictionary:
	return {
		"items": items(),
		"generators": generators(),
		"orders": orders(),
		"assets": assets(),
		"dimensions": dimensions(),
		"locations": locations(),
		"characters": characters(),
		"botanical_families": botanical_families(),
		"botanical_species": botanical_species(),
		"stories": stories(),
		"quests": quests(),
		"collectibles": collectibles(),
		"nursery_upgrades": nursery_upgrades()
	}


static func empty_new_content() -> Dictionary:
	var raw: Dictionary = content()
	for field: String in [
		"assets", "dimensions", "locations", "characters", "botanical_families",
		"stories", "quests", "collectibles", "nursery_upgrades"
	]:
		raw[field] = []
	raw["botanical_species"] = [[]]
	for order: Dictionary in raw["orders"]:
		order.erase("dimension_id")
		order.erase("requester_character_id")
	return raw


# A ContentRegistry loaded from content(); the caller can read its catalogs as dependencies.
static func loaded_registry() -> ContentRegistry:
	var registry: ContentRegistry = ContentRegistry.new()
	registry.load_content(content())
	return registry
