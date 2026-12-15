# Phase 1 Data Model

## ContentManifest

Required fields:
- `manifest_version`: positive integer
- `dimensions`: res:// JSON path
- `characters`: res:// JSON path
- `stories`: res:// JSON path
- `botanical_families`: res:// JSON path
- `botanical_species`: ordered array of res:// JSON paths, one per dimension (for example `res://data/botanicals/verdant_hollow.json`)
- `items`: res:// JSON path
- `generators`: res:// JSON path
- `orders`: res:// JSON path
- `quests`: res:// JSON path
- `collectibles`: res:// JSON path
- `nursery_upgrades`: res:// JSON path
- `locations`: res:// JSON path
- `assets`: res:// JSON path

Validation:
- Directory scanning is never used; every content file is listed explicitly (research.md decision "content manifest").
- No duplicate or missing paths.
- Every path exists and has the expected root type.
- Manifest and catalogs use only the stable `res://` namespace.

## DimensionDefinition

Fields:
- `id`, `display_name`, `subtitle`
- `world_history`, `setting`, `climate`, `palette`
- `architecture_style`, `inhabitant_summary`
- `character_ids`, `plant_family_ids`, `resource_ids`
- `generator_ids`, `item_chain_ids`, `order_ids`, `quest_ids`
- `collectible_ids`, `story_chapter_ids`
- `unlock`: structured requirements
- `environment_asset_id`, `icon_asset_id`
- `board_width`, `board_height`
- `status`: `canonical` or `planned`

Initial IDs:
- `verdant_hollow`
- `cloudmere_isles`
- `luminara_deep`
- `emberwild`
- `shimmering_expanse`
- `starfall_gardens`

`unlock.prerequisites`: a list of `Prerequisite` records (see below). An empty list means the dimension is unlocked in a new game (Verdant Hollow). All prerequisites must hold (logical AND).

No unlock is satisfied by time spent or missed event attendance. Mark thresholds in unlock prerequisites use `balance_at_least` only: unlocking a dimension never spends Marks, so it cannot deadlock against nursery upgrade costs. Mark amounts are placeholders until the director approves the economy.

## DimensionState

Fields:
- `active_dimension_id`
- `unlocked_dimension_ids`
- `visited_dimension_ids`
- `boards`: map of dimension ID to existing board data
- `generator_instances`: map of dimension ID to generator state
- `order_instances`: map of dimension ID to active order state
- `current_story_chapter_id`

Rules:
- Each board is independent.
- Empty unvisited dimensions still have no live board.
- Unlocked dimensions may have a valid board or initialize a fresh board on first entry.
- Plants and generators native to another dimension cannot appear unless a cross-dimensional item definition explicitly declares it.

## CharacterDefinition

Fields:
- `id`, `full_name`, `nickname`
- `character_type`, `home_dimension_id`
- `role`, `personality`, `strengths`, `weaknesses`
- `motivations`, `history`
- `relationship_ids`
- `visual_description`, `clothing`, `silhouette`, `palette`
- `distinguishing_features`, `expression_ids`, `animation_ids`
- `dialogue_voice`, `development`
- `introduction_scene_id`, `example_dialogue_ids`, `quest_ids`, `order_ids`
- `portrait_asset_id`, `sprite_asset_id`

Validation:
- Home dimension may be `nursery` or an existing dimension.
- Every introduction, portrait, sprite, and quest reference must exist or be listed as explicitly pending.
- Names and portrait IDs never become gameplay keys.

## StoryChapter

Fields:
- `id`, `dimension_id`, `title`, `summary`
- `chapter_order`
- `scene_ids`
- `prerequisites`
- `unlock_rewards`

## StoryScene

Fields:
- `id`, `chapter_id`, `location_id`
- `characters_present`
- `objective`, `visual_composition`
- `expressions`, `actions`
- `dialogue_lines`
- `player_interaction`
- `next_scene_id`

Dialogue line fields:
- `speaker_id`
- `text`
- `expression_id`
- `position`
- `action`

Rules:
- Scene IDs are unique across all chapters.
- Lines must reference known characters and expressions.
- Scenes are linear in v1: a scene ends (`next_scene_id` is null) or transitions to exactly one known next scene. Branching choices are out of scope.
- `location_id` MUST reference a `LocationDefinition.id`.
- No arbitrary script or event code is embedded.

## StoryState

Fields:
- `active_scene_id`
- `active_line_index`
- `completed_scene_ids`
- `completed_chapter_ids`
- `seen_character_ids`
- `pending_trigger_ids`

State transitions:
- Enter scene -> show line 0.
- Advance -> increment line.
- Complete -> remove active scene and apply declarative rewards.
- Trigger -> a chapter whose `StoryChapter.prerequisites` newly hold is added to `pending_trigger_ids`. There is no separate trigger definition.

## BotanicalFamily

Fields:
- `id`, `display_name`, `native_dimension_id`, `category`
- `rarity`, `description`, `silhouette`
- `primary_colors`, `seed_asset_id`
- `growth_stage_ids`, `merge_chain_ids`
- `environment_requirements`
- `generator_ids`, `character_ids`
- `visitor_relevance`, `collection_entry`

## BotanicalSpecies

Fields:
- `id`, `display_name`, `family_id`, `native_dimension_id`
- `rarity`, `description`, `visual_identity`
- `primary_colors`, `silhouette`
- `seed_description`, `growth_stage_ids`, `bloom_description`
- `special_characteristics`, `environment_requirements`
- `generator_id`, `merge_chain_id`
- `character_ids`, `order_ids`, `quest_ids`
- `collection_entry`, `discovery_asset_ids`

Validation:
- Native dimension exists.
- A family cannot define plants outside its native dimension unless marked `cross_dimension_allowed`.
- Merge chain IDs may reference the existing item catalog.
- No duplicate IDs or missing stage assets.

## MergeChainDefinition

Fields:
- `id`, `family_id`, `item_ids`, `tier_to_item_map`
- `native_dimension_id`
- `generator_id`

Rules:
- Reuse existing item catalog validation.
- Items progress tier 1 to terminal tier.
- Generators cannot advance into another generator.
- Chain terminal items are not mergeable.
- Item IDs in dimension-exclusive chains must resolve native dimension data.

## QuestDefinition

Fields:
- `id`, `dimension_id`, `character_id`
- `title`, `description`
- `objectives`: list of `{type, target_id, count}`; `type` is one of `fulfill_order`, `produce_item`, `merge_to_item`, `complete_scene`; `count` is a positive integer
- `prerequisites`: list of `Prerequisite`
- `reward_data`: Marks only (`currency_id`, `amount`); a quest never grants a board item
- `related_order_ids`, `related_story_scene_ids`

## QuestState

Fields:
- `active_quest_ids`
- `completed_quest_ids`
- `progress_by_quest_id`

Rules:
- Progress is exact and monotonic.
- Completion applies only once.
- Missing required items or blocked save never grants partial rewards.

## CollectibleDefinition

Fields:
- `id`, `dimension_id`, `display_name`, `category`
- `description`, `rarity`, `art_asset_id`
- `unlock_condition`: a single `Prerequisite` or a `discover_item` record naming an item ID that must appear on the board
- `collection_page`

## CollectibleState

Fields:
- `owned_collectible_ids`
- `discovery_order_by_id`: positive integers drawn from a strictly increasing counter held in this state. The snapshot generation is not used, because it restarts on fresh start and is part of the digest being computed.

## NurseryUpgradeDefinition

Fields:
- `id`, `display_name`, `category`
- `prerequisites`: list of `Prerequisite`
- `mark_requirements`: bronze/silver/gold amounts that are **spent** atomically when the upgrade is installed (the only place Marks are spent in this feature)
- `visual_asset_state_id`
- `narrative_scene_id`
- `unlock_effects`

## NurseryState

Fields:
- `installed_upgrade_ids`
- `nursery_stage`
- `completed_upgrade_ids`
- `decor_slot_states`

## AssetManifestEntry

Fields:
- `asset_id`, `category`, `entity_id`
- `batch_id`: the `art/pending-approval/<batch>/` batch the asset came from
- `revision`: positive integer; `supersedes`: previous revision's asset ID or null (version history; earlier revisions are never deleted)
- `canonical_path`, `source_path`
- `format` (production files are `png` only; editable sources stay in `source_path`), `width`, `height`, `alpha`
- `lifecycle`, `provenance`, `license_status`
- `generation_prompt_path`, `reference_asset_ids`: the prompt record and approved reference images used to keep identity consistent
- `approved_on`: date of the director's approval, or null
- `attribution`, `mobile_preview_path`
- `limitations`

Lifecycle is one of:
`planned`, `prompt_prepared`, `generated`, `awaiting_review`, `approved`, `integrated`, `validated`

Rules:
- Pending assets cannot be referenced by integrated scenes.
- Approved assets may be copied/moved to production only after explicit director approval.
- `integrated` requires an existing production resource path.
- `validated` requires transparent-alpha, dimension, mobile-preview, and missing-reference checks.

## Prerequisite

One record shape used by `DimensionDefinition.unlock`, `StoryChapter.prerequisites`, `QuestDefinition.prerequisites`, `NurseryUpgradeDefinition.prerequisites`, and `CollectibleDefinition.unlock_condition`. See `contracts/prerequisite.schema.json`.

Fields:
- `type`: one of `completed_quest`, `completed_scene`, `installed_upgrade`, `unlocked_dimension`, `balance_at_least`, `milestone_complete`
- `target_id`: the quest, scene, upgrade, or dimension ID (required for the first four types)
- `currency_id`, `amount`: required for `balance_at_least`; `currency_id` is a known Mark currency and `amount` a positive integer
- `index`: required for `milestone_complete`; the existing three-milestone index (0 to 2)

Rules:
- Evaluation is pure and reads only saved state.
- The unlock graph MUST be acyclic and every dimension MUST be reachable from the starting dimension.

## LocationDefinition

Fields:
- `id`, `owner_id` (`nursery` or a dimension ID), `display_name`
- `background_asset_id`

Rules:
- Every `StoryScene.location_id` resolves to one location.
- Nursery rooms (greenhouse, gateway room, seed storage, research, reception, display) are locations owned by `nursery`.

## OrderDefinition (extension of the existing `data/orders.json`)

Existing fields are preserved (`id`, `requester_role`, `required_items`, `reward_currency_id`, `reward_amount`, `replacement_order_id`). Added fields:
- `dimension_id`: the dimension whose board the order is fulfilled on, or `nursery` for tray orders
- `delivery_location`: `dimension_board` (fulfilled on the board of `dimension_id`) or `nursery_tray` (fulfilled from the nursery order tray)
- `requester_character_id`: optional until the character is approved; `requester_role` remains the display fallback
- Each dimension owns one order chain; the initial order is the first definition for that `dimension_id`.
- A `dimension_board` order's required items MUST be native to `dimension_id`. A `nursery_tray` order may require items native to any dimension, because the tray holds items sent through outbound crates (approved decision OD-1).

## OutboundCrate and NurseryTray (approved OD-1)

`OutboundCrate`: one fixed board item of kind `crate` per dimension board, placed like the generator. Only a finished item may be dropped on it; the crate never holds items.

`NurseryTrayState` (saved under `world.nursery_tray`):
- `slots`: ordered list of `{item_id, origin_dimension_id}`; capacity is a fixed small integer (placeholder 4)
- Rules: sending an item is one atomic action (remove from board, append to tray, one snapshot); a full tray rejects the drop and changes nothing; fulfilling a tray order removes exactly the required items; no item ever returns to a board.

## Rarity

`BotanicalFamily.rarity`, `BotanicalSpecies.rarity`, and `CollectibleDefinition.rarity` use one enum: `common`, `uncommon`, `rare`, `legendary`. The values are a proposal until the director approves the discovery classification.

## Save Format 3

Format 3 is exact-field and contains:
- `format_version`
- `generation`
- `progress`, `economy`
- `world`: dimension states and active dimension. Per-dimension `board`, `generator`, and `orders` live only under `world.dimensions.<dimension_id>`; format 3 has no top-level `board`, `generator`, or `orders`.
- `narratives`: story state and quest state
- `nursery`: nursery state
- `collections`: collectible state
- `integrity`

Format 2 migration:
- Preserves the existing board and Moonflower/generator/order/economy/progress data, moving board, generator, and orders under `world.dimensions.verdant_hollow`.
- Keeps matching commit records valid by retaining the stored file's `source_digest` (existing `SaveStore` behavior).
- Creates an initial active nursery dimension and marks Verdant Hollow as available rather than presuming a user-facing unlock.
- Initializes format 3 world/narrative/upgrade/collectible state.
- Recalculates and records the format 3 digest.
