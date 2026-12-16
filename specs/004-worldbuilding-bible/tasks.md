# Tasks: Complete Worldbuilding Bible

**Input**: Design documents from `/specs/004-worldbuilding-bible/`

**Prerequisites**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md), [data-model.md](data-model.md), [contracts/](contracts/), [quickstart.md](quickstart.md)

**Organization**: Tasks are grouped by user story and workstream. Approval-gated tasks create pending-review deliverables and must stop before production integration.

**Analysis revision (2026-12-15)**: `/speckit-analyze` corrected existing tasks in place (IDs unchanged) and added T106-T131 in Phase 11; the director's OD-1 approval then added T132-T137. Phase 11 tasks override the phase order where "Dependencies & Execution Order" says so.

## Phase 1: Setup (Shared Infrastructure)

- [X] T001 Create the content scaffolding as valid empty-but-loadable JSON in `data/content_manifest.json`, `data/dimensions.json`, `data/characters.json`, `data/stories.json`, `data/botanical_families.json`, `data/botanicals/verdant_hollow.json`, `data/quests.json`, `data/collectibles.json`, `data/nursery_upgrades.json`, `data/locations.json`, and `data/assets.json`; each root type matches `contracts/content-manifest.schema.json`.
- [ ] T002 [P] Create the production asset directories `assets/sprites/shared/`, `assets/sprites/characters/`, `assets/sprites/botanicals/`, `assets/sprites/generators/`, `assets/sprites/dimensions/`, `assets/sprites/collectibles/`, `assets/sprites/ui/`, `assets/illustrations/story/`, `assets/illustrations/dimensions/`, and `assets/animations/`, each with a `.gitkeep` so Git tracks it; leave the existing `assets/sprites/items/` and `assets/sprites/marks/` untouched.
- [ ] T003 [P] Add the pending asset lifecycle record template in `art/pending-approval/asset-batch-template/` with contact-sheet, preview, metadata, provenance, rights, approval, `revision`/`supersedes`, reference-image, prompt-record, and per-batch image-generation go-ahead (OD-3) fields.
- [ ] T004 [P] Add stable-ID naming and cross-reference examples to `docs/ART_BIBLE.md` and `docs/ASSET_REGISTER.md`.
- [X] T005 Confirm the first implementation slice is Verdant Hollow with Moonflower compatibility and record that decision in `specs/004-worldbuilding-bible/plan.md`.

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Build the shared catalogs and validators that every user story consumes.

- [X] T006 Implement `ContentManifest` loading and exact manifest validation in `scripts/game/content_registry.gd`; cite `data-model.md` `ContentManifest.manifest_version`, `ContentManifest.dimensions`, `ContentManifest.characters`, `ContentManifest.stories`, `ContentManifest.botanical_families`, `ContentManifest.botanical_species`, `ContentManifest.items`, `ContentManifest.generators`, `ContentManifest.orders`, `ContentManifest.quests`, `ContentManifest.collectibles`, `ContentManifest.nursery_upgrades`, `ContentManifest.locations`, and `ContentManifest.assets`.
- [X] T007 [P] Implement stable lowercase snake-case ID validation shared by catalogs in `scripts/game/content_registry.gd`; reject duplicate, empty, display-name-derived, and unknown IDs.
- [X] T008 Implement `DimensionCatalog` for `data/dimensions.json` in `scripts/game/dimension_catalog.gd`, validating `data-model.md` `DimensionDefinition.id`, `DimensionDefinition.status`, `DimensionDefinition.board_width`, `DimensionDefinition.board_height`, and `DimensionDefinition.unlock` (a `Prerequisite` list per `contracts/prerequisite.schema.json`).
- [X] T009 Implement `CharacterCatalog` for `data/characters.json` in `scripts/game/character_catalog.gd`, validating `data-model.md` `CharacterDefinition.id`, `CharacterDefinition.home_dimension_id`, `CharacterDefinition.relationship_ids`, `CharacterDefinition.expression_ids`, `CharacterDefinition.introduction_scene_id`, `CharacterDefinition.quest_ids`, `CharacterDefinition.order_ids`, `CharacterDefinition.portrait_asset_id`, and `CharacterDefinition.sprite_asset_id`.
- [X] T010 Implement `BotanicalCatalog` in `scripts/game/botanical_catalog.gd` loading `data/botanical_families.json` and every path listed in `ContentManifest.botanical_species` (no directory scan), validating `data-model.md` `BotanicalFamily.native_dimension_id`, `BotanicalSpecies.native_dimension_id`, `BotanicalFamily.rarity`, `BotanicalSpecies.rarity` (the `Rarity` enum), and `MergeChainDefinition.item_ids`.
- [X] T011 Implement `DialogueCatalog` for `data/stories.json` in `scripts/game/dialogue_catalog.gd`, validating `data-model.md` `StoryScene.location_id` (against `LocationDefinition.id`), `StoryScene.next_scene_id`, `Dialogue line.speaker_id`, `Dialogue line.text`, and `Dialogue line.expression_id`; scenes are linear and cycles are rejected.
- [X] T012 Implement `QuestCatalog` and `CollectibleCatalog` in `scripts/game/quest_catalog.gd` and `scripts/game/collectible_catalog.gd`; validate `data-model.md` `QuestDefinition.character_id`, `QuestDefinition.objectives`, `QuestDefinition.prerequisites`, `QuestDefinition.reward_data`, `CollectibleDefinition.rarity`, and `CollectibleDefinition.unlock_condition`.
- [X] T013 Implement `NurseryCatalog` for `data/nursery_upgrades.json` in `scripts/game/nursery_catalog.gd`; validate `data-model.md` `NurseryUpgradeDefinition.mark_requirements`, `NurseryUpgradeDefinition.prerequisites`, and `NurseryUpgradeDefinition.visual_asset_state_id`.
- [X] T014 [P] Implement asset lifecycle loading in `scripts/game/asset_manifest.gd` for `data/assets.json`, validating `data-model.md` `AssetManifestEntry.lifecycle` (the seven states), `AssetManifestEntry.format` (png only), `AssetManifestEntry.width`, `AssetManifestEntry.height`, `AssetManifestEntry.alpha`, `AssetManifestEntry.license_status`, `AssetManifestEntry.canonical_path`, and `AssetManifestEntry.revision`/`supersedes` chains.
- [X] T015 Implement `ContentRegistry` cross-reference validation in `scripts/game/content_registry.gd` for dimension, character, plant, item, order, quest, story, collectible, upgrade, and asset IDs.
- [X] T016 [P] Add a format-3 save fixture and format-2-to-format-3 migration tests in `tests/test_save_snapshot.gd`, preserving existing board/progress/generator/order/economy state under `world.dimensions.verdant_hollow` and asserting the format 2 commit record still matches via `source_digest` (`SaveStore` behavior).
- [X] T017 [P] Create the suite files `tests/test_content_registry.gd`, `tests/test_dimension_state.gd`, `tests/test_story_state.gd`, `tests/test_narrative_catalog.gd`, and `tests/test_asset_contract.gd`, each with one passing smoke test that `tests/run_tests.gd` discovers; later tasks extend these files rather than recreate them.

**Checkpoint**: Shared catalogs load successfully, invalid cross-references fail, format-3 migration is testable, and no user story depends on ad hoc data loading.

## Phase 3: User Story 1 - Reuse a Canonical World Bible (Priority: P1) MVP

**Goal**: Provide one canonical, internally consistent universe reference and validation pipeline.

**Independent Test**: Select any of the six dimensions and trace its definition through character, botanical, story, unlock, and asset references with zero unresolved canonical conflicts.

- [X] T018 [P] [US1] Create `docs/CREATIVE_BIBLE.md` as an index linking every file under `docs/bible/`, and write the canon glossary and stable-ID rules in `docs/bible/glossary.md` covering dimensions, species, characters, items, locations, currencies, gateway terminology, and aliases. This is original authoring: no canonical names, characters, or lore exist in the repository yet.
- [X] T019 [P] [US1] Write the overarching story in `docs/bible/story.md`, including the original owner, dimensional disconnection, inheritance, complete beginning/middle, key future mysteries, and broad-audience boundaries.
- [X] T020 [P] [US1] Write the Verdant Hollow world bible in `docs/bible/dimensions/verdant_hollow.md`, defining history, setting, climate, palette, architecture, inhabitants, humor, native flora, mechanics, collectibles, unlock, and art requirements with a 2D production interpretation, mobile framing, and silhouette note.
- [X] T021 [P] [US1] Write the Cloudmere Isles world bible in `docs/bible/dimensions/cloudmere_isles.md` with a distinct sky-garden identity and unique mechanics.
- [X] T022 [P] [US1] Write the Luminara Deep world bible in `docs/bible/dimensions/luminara_deep.md` with an underwater botanical identity and non-duplicated mechanics.
- [X] T023 [P] [US1] Write the Emberwild world bible in `docs/bible/dimensions/emberwild.md` with its autumnal warmth and distinct habitat/mechanics.
- [X] T024 [P] [US1] Write the Shimmering Expanse world bible in `docs/bible/dimensions/shimmering_expanse.md` with crystal/light mechanics and unique inhabitants.
- [X] T025 [P] [US1] Write the Starfall Gardens world bible in `docs/bible/dimensions/starfall_gardens.md` with celestial/botanical mysteries and distinct progression.
- [X] T026 [US1] Create `data/dimensions.json` entries for all six `DimensionDefinition.*` values from T020-T025, using the fixed IDs from FR-005, board sizes, references, and `Prerequisite` unlock lists per `contracts/dimension.schema.json`; Verdant Hollow has an empty prerequisite list. Unlock amounts are placeholders until T108.
- [X] T027 [US1] Create the relationship map and mystery-thread index in `docs/bible/relationships.md`, linking shared characters, dimension residents, visitors, owner lore, and unresolved mysteries.
- [X] T028 [US1] Add cross-reference tables for character-to-quest, plant-to-generator, dimension-to-story, and collectible-to-unlock relationships in `docs/bible/cross-references.md`.
- [ ] T029 [US1] Add `tests/test_canonical_world_references.gd` to verify all six dimensions, every required dimension field, and every cross-reference in `data/`.
- [X] T030 [US1] Run the headless content suite and resolve every missing, duplicate, cyclic, or contradictory world reference; test command: `Godot --headless --path . --script res://tests/run_tests.gd`.

**Checkpoint**: A reviewer can locate every dimension, character, plant, story, unlock, and asset requirement without external source context.

## Phase 4: User Story 2 - Experience a Complete Nursery Progression (Priority: P1)

**Goal**: Deliver a fully specified and playable nursery-to-first-dimension progression.

**Independent Test**: Load a fresh save, observe the nursery's abandoned state, complete a documented upgrade, travel to Verdant Hollow, fulfill one Moonflower order, and return while preserving board/state.

- [X] T031 [P] [US2] Write the nursery architecture in `docs/bible/nursery.md`: abandoned estate, manor, greenhouse, gateway room, seed storage, research, reception, display, growing areas, and decor.
- [X] T032 [P] [US2] Write the nursery progression map in `docs/bible/nursery-progression.md` with at least six named stages and a visual/narrative purpose, player-facing purpose, unlock effect, and gameplay consequence for each (FR-004).
- [X] T033 [US2] Define nursery upgrade JSON entries in `data/nursery_upgrades.json` using `data-model.md` `NurseryUpgradeDefinition.prerequisites`, `NurseryUpgradeDefinition.mark_requirements`, `NurseryUpgradeDefinition.visual_asset_state_id`, `NurseryUpgradeDefinition.narrative_scene_id`, and `NurseryUpgradeDefinition.unlock_effects`; costs are placeholders until T108. Depends on T032 and T106.
- [X] T034 [P] [US2] Implement `NurseryState` in `scripts/game/nursery_state.gd` for `data-model.md` `NurseryState.installed_upgrade_ids`, `NurseryState.nursery_stage`, `NurseryState.completed_upgrade_ids`, and `NurseryState.decor_slot_states`.
- [X] T035 [US2] Implement `DimensionState` in `scripts/game/dimension_state.gd` for `data-model.md` `DimensionState.active_dimension_id`, `DimensionState.unlocked_dimension_ids`, `DimensionState.visited_dimension_ids`, `DimensionState.boards`, `DimensionState.generator_instances`, `DimensionState.order_instances`, and `DimensionState.current_story_chapter_id`. Depends on T008 and T036.
- [X] T036 [US2] Implement format-3 `world`/`narratives`/`nursery`/`collections` fields and deterministic format-2 migration in `scripts/persistence/save_snapshot.gd` per `data-model.md` Save Format 3 (no top-level `board`, `generator`, or `orders`). **Foundational for US2, US3, and US4: nothing that saves dimension, story, quest, nursery, or collection state starts before this passes T016.**
- [X] T037 [US2] Refactor `scripts/game/session.gd` so one `WorldState` container holds a board, generator, and order chain per dimension and `_perform_action` operates on the active dimension's slice; no behavior change, and all 240 existing tests must still pass. Depends on T036; T114 completes the new actions.
- [X] T038 [US2] Add a locked/unlocked dimension selection view in `scripts/ui/dimension_view.gd` that displays prerequisites, the Marks needed, the upgrade needed, and the destination name without loading inactive environments. Depends on T115.
- [X] T039 [US2] Add a nursery view in `scripts/ui/nursery_view.gd` that swaps approved visual stages and routes to gateway/dimension selection. Depends on T115.
- [ ] T040 [US2] Extend `tests/test_dimension_state.gd` (created by T017) for independent boards, travel round-trips, unlock prerequisites, cross-dimension exclusivity, and exact restoration.
- [ ] T041 [US2] Extend `tests/test_save_snapshot.gd` and create `tests/test_nursery_state.gd` for nursery migration and upgrade tests covering replay-safe grants and no partial upgrades.
- [ ] T042 [US2] Create the Nursery Batch 1 pending concept package in `art/pending-approval/004-nursery-batch-1/` with manor, greenhouse, gateway, reception, mobile framing, contact sheet, and manifest metadata. Depends on T031, T032, and the T003 template; requires the director's recorded image-generation go-ahead (OD-3) before any generation call; otherwise deliver prompts only.
- [ ] T043 [US2] STOP for director approval before any Nursery Batch 1 asset under `art/pending-approval/004-nursery-batch-1/` is copied to `assets/illustrations/dimensions/` or `assets/sprites/dimensions/`.

**Checkpoint**: The nursery and Verdant Hollow travel flow is functional, saveable, and independently testable with placeholder or approved-art fallbacks.

## Phase 5: User Story 3 - Follow a Whimsical but Meaningful Story (Priority: P1)

**Goal**: Turn the narrative bible into declarative scenes, dialogue, quests, and saveable progression.

**Independent Test**: Play from opening arrival through companion introduction, first visitor, Verdant Hollow discovery, and first nursery upgrade using dialogue/scene data only.

- [X] T044 [P] [US3] Write the opening-to-first-unlock chapter outline and reveal sequence in `docs/bible/chapters.md`, preserving the original owner's mystery and leaving long-term threads unresolved (FR-011, SC-010). Original authoring; depends on T019.
- [X] T045 [P] [US3] Write the human-readable opening, arrival, companion, first visitor, dimensional journey, first discovery, first order, first upgrade, and first-unlock scene scripts (actual dialogue, with the FR-014 fields) in `docs/bible/scenes-opening.md`. This is the reviewable source text that T047 converts to JSON. Depends on T044 and T107.
- [X] T046 [US3] Create Story Chapter JSON entries in `data/stories.json` using `data-model.md` `StoryChapter.id`, `StoryChapter.dimension_id`, `StoryChapter.chapter_order`, `StoryChapter.scene_ids`, `StoryChapter.prerequisites`, and `StoryChapter.unlock_rewards`. Depends on T044 and T106.
- [X] T047 [US3] Convert `docs/bible/scenes-opening.md` into Story Scene JSON entries in `data/stories.json` using `data-model.md` `StoryScene.id`, `StoryScene.chapter_id`, `StoryScene.location_id`, `StoryScene.characters_present`, `StoryScene.next_scene_id`, and ordered `Dialogue line.speaker_id`, `Dialogue line.text`, `Dialogue line.expression_id`; add the matching rooms to `data/locations.json`. Depends on T045, T046.
- [X] T048 [P] [US3] Create the shared primary companion character record in `data/characters.json` with every required `CharacterDefinition.*` field and pending portrait/sprite asset IDs. Depends on T107 and T126.
- [X] T049 [US3] Create the original owner, caretaker, visitor, specialist, merchant, comedic, mysterious, and Verdant Hollow resident records in `data/characters.json` (representatives for the other five dimensions are T119-T123). Depends on T048.
- [X] T050 [P] [US3] Implement `StoryState` in `scripts/game/story_state.gd` for `data-model.md` `StoryState.active_scene_id`, `StoryState.active_line_index`, `StoryState.completed_scene_ids`, `StoryState.completed_chapter_ids`, `StoryState.seen_character_ids`, and `StoryState.pending_trigger_ids`.
- [X] T051 [US3] Implement `DialogueView` in `scripts/ui/dialogue_view.gd` to advance ordered data, display expressions, and emit scene completion/narrative trigger results. Depends on T115.
- [X] T052 [US3] Integrate story triggers and quest completion into `scripts/game/session.gd` using `Prerequisite` records rather than character-specific branches. Depends on T036, T037, T050, T106, and T114 (same file; not parallel with them).
- [ ] T053 [US3] Extend `tests/test_narrative_catalog.gd` (created by T017) for missing speakers, expressions, locations, next scenes, duplicate IDs, and cyclic transitions.
- [ ] T054 [US3] Extend `tests/test_story_state.gd` (created by T017) for line advance, scene complete, chapter complete, once-only rewards, and save reopen.
- [ ] T055 [US3] Prepare the opening cinematic and first companion pending batch in `art/pending-approval/005-opening-story-batch/`; include storyboard frames, character expressions, mobile framing, provenance, and review checklist. Follows the staged workflow in T075 (model sheet approved before expression sheet) and the OD-3 go-ahead; depends on T048 and T107.
- [ ] T056 [US3] STOP for director approval of main/recurring characters and important story illustrations before they are integrated into `assets/sprites/characters/` or `assets/illustrations/story/`.

**Checkpoint**: The opening scene and first visitor/upgrade arc play from data, resume after save, and contain no hardcoded character dialogue.

## Phase 6: User Story 4 - Author Distinct Botanical Content (Priority: P1)

**Goal**: Build a validated, dimension-exclusive botanical catalog and merge-chain pipeline.

**Independent Test**: Load all botanical families and trace one Verdant Hollow seed through its merge chain, generator, order, collection, and approved/placeholder art.

- [X] T057 [US4] Add the existing Moonflower family/species metadata to `data/botanical_families.json` and `data/botanicals/verdant_hollow.json`, including `data-model.md` `BotanicalFamily.native_dimension_id`, `BotanicalSpecies.native_dimension_id`, `BotanicalSpecies.rarity`, and collection text. Existing approved Moonflower content, so it needs no bible gate.
- [X] T058 [US4] Convert Moonflower seed/sprout/bloom/generator relationships into a merge chain in `data/botanical_families.json`, citing `data-model.md` `MergeChainDefinition.item_ids`, `MergeChainDefinition.tier_to_item_map`, `MergeChainDefinition.native_dimension_id`, and `MergeChainDefinition.generator_id`, referencing existing IDs without duplicating item catalog data.
- [X] T059 [US4] Extend the existing `moonflower_generator` entry in `data/generators.json` (it already exists; do not add a second) with `dimension_id: verdant_hollow`, and extend `scripts/game/generator_catalog.gd` to read and validate that field. Existing generator tests must still pass.
- [X] T060 [P] [US4] Create a botanical family template in `docs/BOTANICAL_ENCYCLOPEDIA.md` with every `BotanicalFamily.*` and `BotanicalSpecies.*` field, a 2D production interpretation, mobile size, and silhouette note, and a `collectible-only` marker for flora that has no merge chain (FR-018).
- [X] T061 [US4] Add five or more distinct planned botanical families to `data/botanical_families.json`, one per remaining dimension, as `planned` data only; each needs a unique silhouette concept, not a recolor. Depends on T107 and T057.
- [ ] T062 [US4] Extend `ItemCatalog` in `scripts/game/item_catalog.gd` with optional validated `family_id`/`native_dimension_id` metadata (its `get_definition` returns a fixed field set today) while retaining existing chain validation.
- [ ] T063 [US4] Add a botanical-to-board integration report in `scripts/game/botanical_catalog.gd` for missing `BotanicalFamily.seed_asset_id`, `BotanicalSpecies.growth_stage_ids`, `BotanicalSpecies.generator_id`, `BotanicalSpecies.merge_chain_id`, and native-dimension mismatch.
- [ ] T064 [US4] Add `BotanicalCatalog` item-to-family lookup used by art resolution. This task does not edit `scripts/ui/item_art.gd`; T071 owns that file.
- [ ] T065 [US4] Create `tests/test_botanical_catalog.gd` and `tests/test_merge_chain_consistency.gd` for duplicate IDs, missing stages, unknown native dimensions, cross-dimensional violations, cycles, terminal blooms, invalid rarity, and a family whose silhouette description duplicates another family's.
- [ ] T066 [US4] Extend `tests/test_catalog.gd` to verify Moonflower remains compatible with Verdant Hollow and cannot be default-produced by unrelated dimensions (enforcement itself is T116).
- [ ] T067 [US4] Prepare the Verdant/Moonflower family pending batch in `art/pending-approval/006-moonflower-production-batch/` with seed, sprout, bloom, generator association, rare-variant study, transparent cutouts, and mobile previews. Uses the existing approved batch 003 sprites as the reference image so family identity carries over; depends on T129 and the OD-3 go-ahead.
- [ ] T068 [US4] STOP for director approval of the botanical family and first/final plant artwork before copying to `assets/sprites/botanicals/verdant_hollow/` or changing the item art manifest.

**Checkpoint**: A complete botanical family can be traced from data to board item, generator, order, save, and art fallback.

## Phase 7: User Story 5 - Prepare Original Approved Artwork (Priority: P2)

**Goal**: Establish a repeatable reviewed asset lifecycle that never treats generated art as approved.

**Independent Test**: Build one pending batch, inspect its preview and lifecycle, reject or approve it, and confirm only approved/validated assets reach production references.

- [ ] T069 [P] [US5] Extend `scripts/game/asset_manifest.gd` (created by T014) with revision-history validation: `supersedes` must name an earlier revision of the same asset, earlier revisions are never deleted, and an `approved` or later entry must have `approved_on`.
- [X] T070 [P] [US5] Add `data/assets.json` entries for the existing Moonflower/generator/marks prototype files at their current paths under `assets/sprites/items/` and `assets/sprites/marks/` (paths are not moved), with `batch_id` 002/003, `license_status` `unreviewed`, and lifecycle `integrated` because the director approved them on 2026-12-14.
- [X] T071 [US5] Update `scripts/ui/item_art.gd` (single owner of this file) to resolve art through `data/assets.json` `canonical_path` for entries that are `approved` or later, falling back to the existing path convention for the approved prototypes and then to text. `tests/test_board_view.gd` sprite assertions must still pass. Depends on T014, T070.
- [ ] T072 [US5] Create the pending-batch review checklist in `art/pending-approval/asset-batch-template/` covering contact sheet, individual preview, dimensions, alpha, grayscale value check, mobile readability, provenance, usage, and limitations; checks that can be automated call `tools/validate_assets.gd` (T128).
- [ ] T073 [US5] Update `docs/ASSET_REGISTER.md` with lifecycle, approval history, source, attribution, license, integration path, and rights status for every existing and new asset.
- [ ] T074 [US5] Extend `tests/test_asset_contract.gd` (created by T017) for missing files, pending assets, unreviewed licenses, wrong dimensions, alpha mismatch, and invalid production paths.
- [ ] T075 [US5] Write the staged art workflow in `art/pending-approval/007-art-workflow-reference/`: style anchor from approved batches 002/003; model sheet (turnaround, silhouette, palette swatch) with director approval before anything else; expression sheet generated using the approved model sheet as an input reference; poses; cutout via `tools/export_sprite.gd`; validation via `tools/validate_assets.gd`; a consistency checklist (head-to-body ratio, outline weight, light direction); prompt records; rejection handling. Covers characters, portraits, expressions, botanicals, environments, UI, story art, and animation; do not integrate.
- [ ] T076 [US5] STOP for the director to approve production asset batches individually; no batch integration occurs without a recorded approval, a `tools/promote_asset.gd` (T130) run, and an updated `docs/ASSET_REGISTER.md`.

**Checkpoint**: A pending or rejected asset cannot enter production, and approved assets have provenance and mobile-validation evidence.

## Phase 8: Dimensional, Character, and Environment Production Batches

**Purpose**: Add repeatable production tasks for the remaining six workstreams without mixing unapproved art into the game.

- [ ] T077 [P] Create a shared-character Batch 2 backlog in `art/pending-approval/008-shared-character-batch/` for companion silhouette, full body, portrait, expression, clothing, animation, and dialogue-integration specs; model sheet first. Depends on T048, T107, and T075.
- [ ] T078 [P] Create a Verdant Hollow environment Batch 2 backlog in `art/pending-approval/009-verdant-hollow-batch/` for background (at most 1080 x 1920), props, portal, generator, local characters, and local UI. Depends on T020 and T107.
- [ ] T079 [P] Create a Portal/Gateway Batch 2 backlog in `art/pending-approval/010-gateway-art-batch/` for reusable portal states and distinct dimension thumbnails. Depends on T118.
- [ ] T080 Create Dimension Character Batches 3-6 for Cloudmere, Luminara, Emberwild, Shimmering Expanse, and Starfall in `art/pending-approval/011-dimension-character-batches/`, one subdirectory per dimension. Each dimension starts only after its character designs are approved (T119-T123).
- [ ] T081 Create remaining botanical batch manifests for Cloudmere, Luminara, Emberwild, Shimmering Expanse, and Starfall in `art/pending-approval/012-dimension-botanical-batches/`, one family manifest per dimension; a family's item chain (T119-T123) is defined first.
- [ ] T082 Create dimension environment batch manifests for Cloudmere, Luminara, Emberwild, Shimmering Expanse, and Starfall in `art/pending-approval/013-dimension-environment-batches/`, one subdirectory per dimension; a dimension's visual identity is approved first.
- [ ] T083 Create Batch 4 story illustration, expression sheet, animation, collectible, mark, and nursery-upgrade manifests in `art/pending-approval/014-progression-art-batches/`; expression sheets start only from an approved character model sheet.
- [ ] T084 Add approval-gate records for all Batch 2-4 assets in `docs/ASSET_REGISTER.md`; mark every file pending until explicit director approval.
- [ ] T085 STOP at each major environment, character, botanical family, portal, and story illustration approval point; never overwrite an approved asset.

## Phase 9: Godot Integration and Production Completion

**Purpose**: Convert validated data and approved assets into a complete playable increment.

- [X] T086 [P] Add `DimensionCatalog` startup loading to `scripts/game/session.gd` (and screen wiring in `scripts/ui/game_shell.gd`), preserving existing Moonflower loading and fallback behavior. Depends on T115.
- [X] T087 [P] Add character portrait and expression presentation to `scripts/ui/dialogue_view.gd`, loading approved entries only.
- [X] T088 Add visitor/order character presentation to `scripts/ui/board_view.gd` by replacing placeholder requester-role data with approved `CharacterDefinition.id` references (not `[P]`: it shares `board_view.gd` with other tasks); falls back to `requester_role` until the character is approved. Depends on T109.
- [X] T089 [P] Verify approved botanical sprites resolve through the T071 manifest path (no further `item_art.gd` edits) and extend the sprite assertions in `tests/test_board_view.gd`.
- [X] T090 Implement Mark spending for nursery upgrades and unlock evaluation using `Prerequisite` (T106) in `scripts/game/economy_state.gd`, `scripts/game/nursery_state.gd`, and `scripts/game/dimension_state.gd`; Marks are spent only by upgrades, and dimension unlocks read balances without spending. Depends on T108.
- [X] T091 Implement quest/objective state in `scripts/game/quest_state.gd` for `data-model.md` `QuestState.active_quest_ids`, `QuestState.completed_quest_ids`, and `QuestState.progress_by_quest_id`, with the four objective types (`fulfill_order`, `produce_item`, `merge_to_item`, `complete_scene`) fed from session action results and once-only completion rewards, staged through `scripts/game/session.gd`. Depends on T106 and T114.
- [X] T092 Implement collectible discovery state in `scripts/game/collectible_catalog.gd` and `scripts/game/session.gd` for `data-model.md` `CollectibleState.owned_collectible_ids` and `CollectibleState.discovery_order_by_id` (counter-based, not snapshot generation).
- [X] T093 Integrate approved nursery visual stages into `scripts/ui/nursery_view.gd` through the screen shell (T115) without auto-loading later-dimension environments; `scenes/main.tscn` only swaps its root script to the shell.
- [ ] T094 Integrate approved dimension environments as separate scenes or resource loaders, one active dimension at a time.
- [ ] T095 Add save/recovery coverage for format 3 in `tests/test_save_recovery.gd`, `tests/test_session_recovery.gd`, and `tests/test_persistent_board.gd`.
- [ ] T096 Add complete player progression tests in `tests/test_world_progression.gd` for opens, dialogue, orders, upgrades, unlocks, travel, and save reopen.
- [ ] T097 Add cross-process dimension-board reopen trials to `tools/cross_process_reopen.gd` for active and non-active dimensions.
- [ ] T098 Add image and content validation to `tests/test_asset_contract.gd` and a headless startup preflight in `scripts/game/content_registry.gd`.

## Phase 10: Polish & Cross-Cutting Concerns

- [ ] T099 Run the Godot editor import (`Godot --headless --editor --path . --quit`) so new `class_name` scripts register; `.godot/` is generated and ignored, so commit nothing from it.
- [ ] T100 Run `Godot --headless --path . --script res://tests/run_tests.gd` and resolve all content, save, UI, and runtime failures.
- [ ] T101 Run 360x640 portrait layout and mouse/touch parity checks using `tools/measure_response.gd`, `tools/measure_text.gd`, and `tests/test_portrait_layout.gd`.
- [ ] T102 Run Android export prerequisites (including the T127 texture-import decision), emulator/device smoke tests, and texture-memory checks against the T127 budgets; do not claim Android completion before actual execution.
- [ ] T103 Re-run cross-process close/reopen validation with at least one dimension switch and one format-3 candidate recovery.
- [ ] T104 Update `docs/PRODUCTION_STATUS.md`, `docs/ASSET_REGISTER.md`, and `specs/004-worldbuilding-bible/quickstart.md` with observed test evidence and remaining limitations.
- [ ] T105 Complete a continuity review across `docs/bible/`, `data/`, `assets/`, `scripts/`, and `specs/004-worldbuilding-bible/`, including a tone check (whimsical, broad-audience, FR-012); record all unresolved conflicts.

## Phase 11: Analysis Remediation (added 2026-12-15)

**Purpose**: Close gaps found by `/speckit-analyze`. Ordering overrides are listed under "Corrected Execution Order".

- [X] T106 [P] [US2] Implement the pure `Prerequisite` evaluator in `scripts/game/prerequisite.gd` for `data-model.md` `Prerequisite.type`, `Prerequisite.target_id`, `Prerequisite.currency_id`, `Prerequisite.amount`, and `Prerequisite.index`, validating against `contracts/prerequisite.schema.json`, and add `tests/test_prerequisite.gd`. Acceptance: each of the six types passes and fails correctly and a cyclic unlock graph is rejected. Blocks T033, T046, T052, T090, T091.
- [X] T107 [US1] Director approval of the creative bible, art direction, Wick's model sheet, the neglected Nursery, Verdant Hollow and the Lanternshroom family recorded 2026-12-15 ("I approve everything else"). Names, designs, lore and the six dimensions are now approved canon. Unblocks T045, T048, T055, T061, T077, T078, T119-T124.
- [X] T108 [US2] Director approved the Marks semantics on 2026-12-15 (earned by orders and quests, spent only by upgrades, read as thresholds by unlocks). Individual Mark amounts in `data/nursery_upgrades.json`, `data/dimensions.json`, and `data/orders.json` stay placeholders until tuned against the T110/T112 reachability tests. Unblocks T090.
- [X] T109 [US4] Extend `scripts/game/order_catalog.gd`, `scripts/game/order_state.gd`, and `scripts/game/generator_catalog.gd` for per-dimension chains (`OrderDefinition.dimension_id`, optional `OrderDefinition.requester_character_id`, `requester_role` retained), keeping `data/orders.json` and all existing order tests valid. Depends on T037; blocks T088, T110.
- [ ] T110 [US2] Author the Verdant Hollow order chain in `data/orders.json` so total obtainable Marks cover every upgrade cost needed to unlock the second dimension with at least 25% slack, and extend `tests/test_order_fulfillment.gd`. Today the only chain ends after 4 bronze, 3 silver, and 1 gold. Depends on T109, T033.
- [X] T111 [US3] Author at least three Verdant Hollow quests in `data/quests.json` and at least four collectibles in `data/collectibles.json` (all prerequisites and objectives valid per T106) and add cross-reference tests. Depends on T012, T106, T107.
- [X] T112 [US2] Add a progression reachability validator in `scripts/game/content_registry.gd` and `tests/test_progression_reachability.gd`: the unlock graph is acyclic, every dimension is reachable from Verdant Hollow, every Mark cost is satisfiable from authored orders and quests, and no content is unreachable. Acceptance: deliberately breaking a cost or prerequisite fails the suite. Depends on T106, T110, T111.
- [ ] T113 [P] [US2] Write `docs/PROGRESSION_GRAPH.md` with the dependency graph of all six dimension unlocks, Mark costs per step, the story chapter gating each unlock, and flagged placeholders. Depends on T026, T033.
- [X] T114 [US2] Complete the session actions in `scripts/game/session.gd`: `switch_dimension`, install upgrade, advance story, update quest progress, and collect, each staged on cloned state and queued as exactly one snapshot; extend `tests/test_session_recovery.gd` for save failure mid-action. Depends on T037, T034, T050.
- [X] T115 [US2] Create `scripts/ui/game_shell.gd` (screen switching between nursery, dimension selection, board, and dialogue) and point `scenes/main.tscn` at it; `BoardView` stays instantiable standalone, `tests/test_board_view.gd` still passes, and add `tests/test_game_shell.gd`. Depends on T037.
- [X] T116 [US4] Enforce dimension exclusivity in `scripts/game/content_registry.gd`, `scripts/game/world_state.gd`, and `scripts/game/board_state.gd` loading: a generator's output must be native to its dimension, a dimension board rejects non-native items on load, an order's required items must be native to its `dimension_id`, and quest rewards never grant items; add `tests/test_dimension_exclusivity.gd`. Depends on T062, T109.
- [X] T117 [US2] Director decision on OD-1 recorded 2026-12-15: **outbound crate** approved (one crate cell per board sends one finished item to a nursery order tray). Implementation is T132-T136; v1 `dimension_board` orders still work unchanged.
- [X] T118 [P] [US1] Write the dimension differentiation matrix in `docs/bible/differentiation.md` (environment, palette hue range, silhouette vocabulary, inhabitant type, board mechanic) and fail the review if any two dimensions share more than one axis (SC-007). Depends on T020-T025.
- [X] T119 [P] [US1] Write the Cloudmere Isles content package in `docs/bible/dimensions/cloudmere_isles-content.md`: at least two characters, one botanical family with a full item chain and silhouette, a generator concept, visitor requests, a quest arc, and a collectible set, each with 2D interpretation and mobile size (FR-006, FR-008, FR-016 to FR-020, SC-002). Depends on T107.
- [X] T120 [P] [US1] Write the Luminara Deep content package in `docs/bible/dimensions/luminara_deep-content.md` with the same required parts as T119. Depends on T107.
- [X] T121 [P] [US1] Write the Emberwild content package in `docs/bible/dimensions/emberwild-content.md` with the same required parts as T119. Depends on T107.
- [X] T122 [P] [US1] Write the Shimmering Expanse content package in `docs/bible/dimensions/shimmering_expanse-content.md` with the same required parts as T119. Depends on T107.
- [X] T123 [P] [US1] Write the Starfall Gardens content package in `docs/bible/dimensions/starfall_gardens-content.md` with the same required parts as T119. Depends on T107.
- [X] T124 [US3] Write the remaining FR-013 scenes in `docs/bible/scenes-milestones.md`: first dimension unlock, a nursery milestone, at least one owner-mystery revelation, and a future-dimension hook, each with the FR-014 fields and actual dialogue; convert to `data/stories.json` after T047. Depends on T107.
- [X] T125 [P] [US1] Write `docs/bible/future-and-scope.md`: deliberate unresolved mysteries, post-launch and seasonal story opportunities (missing an event never blocks permanent progression), future content boundaries, and explicit exclusions (FR-029, FR-030, SC-010).
- [ ] T126 [P] [US1] Complete an originality review: add `tests/test_originality_names.gd` that reads `docs/references/gossip-harbor-*.html` and fails when a canonical character, plant, or dimension name from `data/` or `docs/bible/` appears in them, and record the manual identity-similarity review in `docs/bible/originality-review.md` (FR-022). Depends on T018; blocks T048 and T061.
- [ ] T127 [P] [US5] Write the texture import and memory policy in `docs/ASSET_PIPELINE.md`: confirm whether to enable ETC2/ASTC import in `project.godot` for Android (existing imports are lossless, `compress/mode=0`), per-asset-class size and decode budgets (provisional values in plan.md), and import settings per asset class. Record the decision; do not change `project.godot` until it is validated by T102.
- [ ] T128 [P] [US5] Create `tools/validate_assets.gd` (Godot `Image`): checks size, alpha present, transparent border, premultiplied/fix-alpha-border expectations, grayscale value contrast, and the decoded-size budget, and exits nonzero on failure; add a passing and a failing fixture to `tests/test_asset_contract.gd`.
- [ ] T129 [P] [US5] Create `tools/export_sprite.gd`: a deterministic background-removal and export tool producing the 192 px board sprite and 96/128 px icon variants from a source PNG (the batch 002/003 cutouts were made ad hoc and no script exists in `tools/`). Acceptance: running it on the batch 003 bloom source reproduces `assets/sprites/items/moonflower_bloom.png` within a documented tolerance.
- [ ] T130 [US5] Create `tools/promote_asset.gd`: copies an `approved` asset from `art/pending-approval/` to its `canonical_path`, sets the manifest lifecycle to `integrated`, appends to `docs/ASSET_REGISTER.md`, and refuses any asset that is not `approved`, has an existing production file (never overwrite approved art), or fails `tools/validate_assets.gd`. Depends on T014, T128.
- [ ] T131 [US5] STOP: complete a rights review of generated output for batches 001 to 003 and every later batch in `docs/RIGHTS_REVIEW.md` (the register says generated-output terms are unreviewed); no release build proceeds until every integrated asset has `license_status` `approved`. Blocks T102's release claim.
- [ ] T132 [US2] Add the outbound crate and nursery tray to the data model and contracts: `contracts/outbound-crate.schema.json`, `ItemCatalog` item kind `crate`, order `delivery_location`, and `world.nursery_tray` in `data-model.md` Save Format 3 (already specified there). Depends on T036.
- [X] T133 [US2] Implement `scripts/game/nursery_tray_state.gd` (`NurseryTrayState.slots`, capacity placeholder 4) and the atomic crate-drop action in `scripts/game/session.gd`: a finished item dropped on the crate leaves the board and enters the tray in exactly one snapshot; a full tray, a non-finished item, or a save failure changes nothing. Add `tests/test_outbound_crate.gd`. Depends on T037, T114, T132.
- [X] T134 [US2] Add `crate` cell handling to `scripts/ui/board_view.gd` and `scripts/ui/board_input.gd` (drag onto crate = send; feedback "SENT" / "TRAY FULL") and a tray panel in `scripts/ui/nursery_view.gd`. Mouse and touch parity tests extend `tests/test_input_parity.gd`. Depends on T133, T115.
- [ ] T135 [US2] Support `nursery_tray` orders in `scripts/game/order_catalog.gd` and `scripts/game/order_state.gd`: fulfil from tray contents only, atomically, with the reward granted once; extend `tests/test_order_fulfillment.gd`. Depends on T109, T133.
- [ ] T136 [US4] Extend `scripts/game/content_registry.gd` and `tests/test_dimension_exclusivity.gd` so a tray order may require items from any dimension, but a board order and a generator may not; the tray records `origin_dimension_id` so provenance is never lost. Depends on T116, T135.
- [ ] T137 [US5] Prepare the outbound-crate artwork as a pending batch in `art/pending-approval/015-outbound-crate-batch/`: one crate design that reads at 48 px, in the approved style, plus an "empty/sending" state pair. Depends on T075.

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies.
- **Foundational (Phase 2)**: Depends on Setup; blocks all user stories.
- **User Story phases (3-7)**: Depend on Foundational and may proceed in parallel after the shared schemas are stable.
- **Production batches (Phase 8)**: Depend on relevant approved definitions and can run in parallel.
- **Godot integration (Phase 9)**: Depends on content, state, and approved-art gates relevant to each increment.
- **Polish (Phase 10)**: Depends on all selected production and integration tasks.

### User Story Dependencies

- **US1 (P1)**: Foundational only; provides the canonical IDs used by every other story. T107 (bible approval) is its exit gate.
- **US2 (P1)**: Depends on US1, T036/T037 (format 3 and the `WorldState` refactor), T106, and T115.
- **US3 (P1)**: Depends on US1 **and on T036, T037, T114** (story state is saved in format 3 and staged in the session; it is not independent of US2's save work), T106, and the T107 gate.
- **US4 (P1)**: Depends on US1, T062, T109, and T116 for exclusivity; Moonflower tasks (T057-T059) need no gate.
- **US5 (P2)**: Depends on T014 and the US1 canonical IDs; independent of gameplay integration.

### Corrected Execution Order

T036 and T037 are foundational, so they run immediately after Phase 2 and before any US2/US3/US4 state work. Then:

1. T106, T109, T114, T115 (shared engine pieces) can run in parallel once T037 is done.
2. T107 (bible approval) must complete before T045, T048, T055, T061, T077, T078, T119-T124.
3. T108 (economy approval) must complete before T090; T117 (OD-1 decision) before any cross-dimension delivery work.
4. T126 (originality review) runs before T048 and T061 finalize names.
5. T127-T130 (asset policy and tools) run before the first generated batch is promoted (T076).
6. T131 (rights review) runs before any release claim in T102.

### Critical Path

1. T001-T017 data and test scaffolding.
2. T036, T037 (format 3 and `WorldState`) with T016 passing.
3. T018-T030 and T118 bible, then the **T107 approval gate**.
4. T106, T109, T114, T115 engine pieces.
5. T057-T059 and T062 Moonflower on Verdant Hollow (first playable content milestone, see below).
6. T044-T054 story and dialogue, then T031-T041 nursery and dimension selection.
7. T108 approval, then T090, T110-T112 progression.
8. T069-T076 and T127-T131 asset lifecycle, tools, and Batch 1 approvals.
9. T086-T098 integration and save testing.
10. T099-T105 release and QA gates.

### Milestones

- **First playable content milestone**: Verdant Hollow plays end to end in a format-3 save: Moonflower generate/merge/fulfill on its own persistent board, the opening scenes from data, one nursery upgrade installed with Marks, and travel out and back with the board intact. Tasks: T001-T017, T036, T037, T106, T109, T114, T115, T057-T059, T044-T054, T033, T110. Art may be prototype or placeholder.
- **Complete creative content milestone**: every dimension has bible content, characters, a full item chain, requests, a quest arc, and collectibles documented (T018-T028, T118-T125), data validated by the registry and reachability validator (T029, T112), and the first dimension integrated with approved art (T067, T068, T076, T130).

### Approval Checkpoints

- Creative bible (names, lore, dimension identities): T107.
- Marks economy and amounts: T108.
- Cross-dimension delivery (OD-1): T117.
- Image-generation spend (OD-3): recorded per batch in the T003 template before T042, T055, T067, and later batches.
- Nursery Batch 1: T043.
- Opening and recurring-character art: T056.
- Botanical family/first/final plant art: T068.
- Production asset batches: T076 (promotion by T130).
- Major dimensions, characters, story illustrations, and nursery art: T085.
- Generated-art rights: T131.
- Final release: T102 and T105.

### High-Risk Dependencies

- Format 3 and the `WorldState` refactor (T036, T037) touch the 590-line session, the 318-line snapshot validator, and every existing test; they must pass all 240 existing tests before any other state is added.
- No canonical content exists yet: T018-T028 are original authoring, not finalization, and T107 gates everything that bakes names into data.
- Marks supply today is finite (one order chain ending at 4 bronze, 3 silver, 1 gold); T110 and T112 must prove costs are reachable.
- Character approval must precede expression/portrait batching.
- Dimension identity approval must precede complete environment and local-character production.
- Botanical chain approval must precede individual merge-stage artwork.
- Pending assets must remain outside `assets/` until explicit approval, a clean `tools/validate_assets.gd` run, and a `tools/promote_asset.gd` promotion.
- Generated-art rights are unreviewed (T131).

---

## Parallel Opportunities

- Dimension bible files T020-T025 and content packages T119-T123 are separate files and can run in parallel after T018 defines naming rules.
- Characters (T048, T049) share `data/characters.json`, chapters and scenes (T046, T047) share `data/stories.json`, and the botanical tasks (T057, T058, T061) share `data/botanical_families.json`; none of those are parallel with each other.
- After T037, T106, T109, T114, and T115 can proceed in parallel, then US2, US3, and US4 content tasks; tasks that edit `session.gd` (T037, T052, T114) and `board_view.gd` (T086, T088) are sequential.
- T127-T129 asset tooling can proceed in parallel with all gameplay work.
- Cross-reference tests T029, T040, T053, T065, and T074 can be written before each implementation slice.

## Parallel Example: User Story 1

```text
T020 Verdant Hollow bible          -> docs/bible/dimensions/verdant_hollow.md
T021 Cloudmere Isles bible         -> docs/bible/dimensions/cloudmere_isles.md
T022 Luminara Deep bible           -> docs/bible/dimensions/luminara_deep.md
T023 Emberwild bible               -> docs/bible/dimensions/emberwild.md
T024 Shimmering Expanse bible      -> docs/bible/dimensions/shimmering_expanse.md
T025 Starfall Gardens bible        -> docs/bible/dimensions/starfall_gardens.md
```

## Parallel Example: User Story 4

```text
T060 Botanical encyclopedia template  -> docs/BOTANICAL_ENCYCLOPEDIA.md
T065 Contract and consistency tests   -> tests/test_botanical_catalog.gd
T062 ItemCatalog metadata             -> scripts/game/item_catalog.gd
```

---

## Implementation Strategy

### MVP First

1. Complete Phases 1-2.
2. Complete US1 canonical IDs and Verdant Hollow content.
3. Complete US2 nursery/dimension state.
4. Complete US3 opening/companion scenes.
5. Complete US4 Moonflower botanical integration.
6. STOP and validate the first playable slice using `quickstart.md`.

### Incremental Delivery

1. Foundation and canonical world bible.
2. Verdant Hollow plus Moonflower as first playable dimension.
3. Nursery upgrades and dimension unlocking.
4. Approved character, dialogue, portrait, and story integration.
5. Remaining five dimension slices one at a time.
6. Production art, Android, and complete progression validation.

## Notes

- [P] tasks are independent file-level work; approval-gated tasks are still sequential with director review.
- User Story labels identify P1/P2 implementation slices for traceability.
- Every task has an exact affected file or directory and a verifiable output.
- Existing approved prototype sprites remain provisional until rights review.
- No production artwork integration or release action is implied by this task list.
