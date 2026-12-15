# Implementation Plan: Complete Worldbuilding Bible

**Branch**: `004-worldbuilding-bible` | **Date**: 2026-12-15 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/004-worldbuilding-bible/spec.md`

## Summary

Transform the approved world bible into a validated, data-driven Godot content system while preserving the existing board, session transaction, save/recovery, and portrait UI architecture. The implementation will add a root content registry plus focused catalogs for dimensions, characters, narrative, botanicals, upgrades, collectibles, and assets. Existing JSON loaders and GDScript catalog classes are the preferred pattern. Runtime state is added to the versioned save snapshot without replacing the staged-action transaction model.

The plan separates four concerns:

1. **Canonical creative data**: dimensions, characters, scenes, botanical families, item chains, quests, orders, and collectibles.
2. **Reusable runtime logic**: unlocking, travel, dialogue progression, dimension board restoration, quest state, and upgrades.
3. **Approved production assets**: 2D textures, portraits, backgrounds, and animation metadata imported only after approval.
4. **Validation**: ID uniqueness, cross-reference integrity, save migration, missing-art detection, and dimension isolation.

## Technical Context

**Language/Version**: GDScript on Godot 4.8 stable

**Primary Dependencies**: Existing `ItemCatalog`, `GeneratorCatalog`, `OrderCatalog`, `BoardState`, `BoardRules`, `GameSession`, `SaveSnapshot`, `SaveStore`, and `BoardView` classes

**Storage**: Existing versioned local save JSON plus read-only JSON content manifests in `res://data/`

**Testing**: Godot headless custom runner in `tests/run_tests.gd`; focused suites in `tests/test_*.gd`

**Target Platform**: Android-first portrait mobile, with Windows development and validation

**Project Type**: 2D Godot game content and runtime integration

**Performance Goals**: Preserve the existing sub-100 ms accepted-action target on the reference Windows view; load only the active dimension, nursery, and narrative assets

**Constraints**: Strictly 2D, offline/local-first, data separated from gameplay logic, approved artwork only in production, 720x1280 logical portrait baseline

**Scale/Scope**: Six initial dimensions, first complete dimension slice, reusable hundreds-to-thousands asset/content catalogs

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Plan compliance |
| --- | --- |
| Strictly 2D, Godot 4/GDScript | PASS - no native 3D or alternate framework is introduced |
| Android-first and local-first | PASS - active-dimension loading and local save state are planned |
| Modular and data-driven | PASS - JSON catalogs and GDScript validators remain the pattern |
| Reliable versioned saves | PASS - save format must bump for added dimension/narrative state and migrate format 2 deterministically |
| Automated testing | PASS - content and persistence validation are mandatory |
| Production approval gate | PASS - all generated artwork remains pending until explicit approval |
| 2D, readable, cohesive art | PASS - asset manifests include sprite size, alpha, palette and mobile preview requirements |

No constitution violation is required. The plan does not authorize paid assets, new services, economy changes, production artwork integration, or releases.

## Project Structure

### Documentation

```text
specs/004-worldbuilding-bible/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
└── checklists/requirements.md
```

### Source Code

```text
data/
├── content_manifest.json
├── dimensions.json
├── characters.json
├── stories.json
├── botanical_families.json
├── botanicals/
│   └── <dimension_id>.json
├── generators.json
├── orders.json
├── quests.json
├── collectibles.json
├── nursery_upgrades.json
└── moonflower_items.json

scripts/
├── game/
│   ├── dimension_catalog.gd
│   ├── dimension_state.gd
│   ├── character_catalog.gd
│   ├── dialogue_catalog.gd
│   ├── story_state.gd
│   ├── quest_catalog.gd
│   ├── quest_state.gd
│   ├── botanical_catalog.gd
│   ├── collectible_catalog.gd
│   ├── nursery_catalog.gd
│   ├── nursery_state.gd
│   └── content_registry.gd
├── persistence/
│   └── save_snapshot.gd
└── ui/
    ├── dimension_view.gd
    ├── dialogue_view.gd
    ├── nursery_view.gd
    └── asset_manifest_view.gd

assets/
├── sprites/
│   ├── shared/
│   ├── characters/
│   ├── botanicals/
│   ├── generators/
│   ├── marks/
│   ├── ui/
│   └── dimensions/
└── illustrations/
    ├── story/
    └── dimensions/

tests/
├── test_content_registry.gd
├── test_dimension_state.gd
├── test_story_state.gd
├── test_narrative_catalog.gd
├── test_asset_contract.gd
└── test_save_snapshot.gd
```

**Structure Decision**: Extend the existing single Godot project and existing class-based JSON catalog pattern. New systems will be independent GDScript classes loaded by `GameSession` and `BoardView`, not global autoloads or a second content framework.

## Architecture Decisions

### Content loading

`ContentRegistry` is the only startup-level cross-catalog entry point. It loads the manifest, each focused catalog, and then validates cross-references. Individual catalog classes remain responsible for data shape and local uniqueness.

Data files use stable JSON identifiers. Display names, copy, palettes, and artwork paths are replaceable presentation metadata. Gameplay logic must not derive behavior from display text.

### Dimensions

Each dimension has a catalog definition and an independent `BoardState` persisted in `DimensionState`. The active dimension is held by `GameSession`; travel switches the active board and uses staged state transitions. A dimension board is initialized once with its own dimensions and generator, then restored on later visits.

The existing `Moonflower` content remains compatible with Verdant Hollow. Cross-dimensional production is valid only if a botanical or generator definition explicitly declares it. The catalog validator rejects an item that is native to one dimension when used in another's default generator or order.

### Characters and narrative

Characters are separate JSON definitions. Dialogue and scenes are declarative JSON containing speaker, text, expression, position, action, and a single next scene (linear in v1); chapter-level `Prerequisite` records decide when a chapter triggers. `DialogueCatalog` validates references and `StoryState` advances by line and scene without game-specific character branches.

Orders, quests, and story triggers reference stable character and scene IDs. Gameplay scripts evaluate only generic prerequisite types and emit generic state changes.

### Botanical content

The existing `ItemCatalog` remains the merge item authority. Botanical catalog data adds family, species, native dimension, rarity, generator, stage art, collection copy, and cross-references. Item chain definitions must resolve to valid terminal/item IDs and exactly one native dimension.

The first content implementation should be Verdant Hollow and Moonflower, followed by schema coverage for all remaining initial dimensions. Full lore and art for the later dimensions should be admitted only after its own approved content slice.

### Progression

Extend `EconomyState` only through the existing bronze/silver/gold marks. Nursery upgrades and dimension unlocks use data-defined prerequisite lists:

- completed quests
- completed story scenes
- nursery upgrade IDs
- mark balances
- optional existing milestone flags

Unlock evaluation is pure and saveable. Missing event participation is never a permanent unlock condition.

### Save architecture

Introduce save format 3. Format 2 remains the migration input. Format 3 keeps `progress` and `economy` at the top level; the single board, generator, and order state move into `world.dimensions.<dimension_id>` (see data-model.md, Save Format 3). Format 3 adds:

- `world`: active and unlocked dimensions, per-dimension boards, generators, and order chains
- `narratives`: story and quest state
- `nursery`: installed upgrades and nursery stage
- `collections`: discovered and owned collectibles

Every meaningful dimension, story, quest, collection, or upgrade action follows `_perform_action` staging clones and queues exactly one snapshot. Format migration must preserve the existing source commit behavior and recalculate the format 3 integrity digest.

### Asset pipeline

Create pending batches under `art/pending-approval/<asset-batch-id>/`. Each batch has a contact sheet, individual previews, dimensions, alpha status, mobile previews, source and license notes, proposed usage, and known limitations.

Asset lifecycle entries are `planned`, `prompt_prepared`, `generated`, `awaiting_review`, `approved`, `integrated`, or `validated`. The runtime must ignore non-approved entries. Explicit approval moves or copies approved files to `assets/`, updates the asset register, and changes the lifecycle.

The image-generation tool available to the workspace may be used for original concept sheets and individual crop concepts. It does not grant approval or license clearance. Existing prototype sprites remain provisional until rights review.

## Asset Organization

```text
assets/sprites/shared/<asset_id>.png
assets/sprites/characters/<character_id>/portrait/<expression>.png
assets/sprites/characters/<character_id>/sprites/<pose>.png
assets/sprites/botanicals/<family_id>/<item_id>.png
assets/sprites/generators/<generator_id>.png
assets/sprites/dimensions/<dimension_id>/icon.png
assets/sprites/dimensions/<dimension_id>/board_decal.png
assets/sprites/collectibles/<collectible_id>.png
assets/sprites/ui/<asset_id>.png
assets/illustrations/story/<scene_id>.png
assets/illustrations/dimensions/<dimension_id>.png
assets/animations/<entity_id>/<animation>/<frame_id>.png
```

The approved prototype sprites stay where they are (`assets/sprites/items/`, `assets/sprites/marks/`) and are never moved or overwritten; `scripts/ui/item_art.gd` and `tests/test_board_view.gd` depend on those paths. New art resolves through the asset manifest's `canonical_path`, with the existing path convention kept only as the fallback for the approved prototypes.

Name files from stable IDs, not display names. Use transparent PNG for mobile sprites, 192 px source for board sprites, 96/128 px marks, and avoid texture sheets unless independent animation frames are required. Validate transparency, dimensions, silhouette, contrast, and mobile size at import.

## Performance and Mobile

- Load only active dimension catalog, environment, board sprites, and active story assets.
- Cache active and shared assets; clear or release inactive dimension textures.
- Preload no more than the active screen's portraits and story illustration.
- Keep background illustrations below a documented size budget and test Android memory before release.
- Preserve `gl_compatibility`, portrait canvas, and low-resolution logical layout conventions.
- Keep save JSON bounded; large asset data is never embedded in snapshots.
- Dimension board and narrative state must remain in the snapshot but no unselected dimension artwork should be loaded.

## Implementation Sequence

1. **Creative and ID validation**
   - Freeze the six dimension IDs and existing approved Moonflower IDs.
   - Add registry/cross-reference and asset lifecycle contracts.
2. **Content data architecture**
   - Implement `ContentManifest` and `ContentRegistry`.
   - Split botanical and dimension definitions into the first data slices.
3. **Save format**
   - Add format 3 fields and deterministic format 2 migration.
   - Add tests for exact fields, migration, partial-state rejection, and candidate recovery.
4. **Dimension architecture**
   - Implement `DimensionCatalog` and `DimensionState`.
   - Add nursery/dimension navigation and independent boards.
5. **Nursery environment foundation**
   - Implement upgrade state and first nursery view from existing approved estate concept.
6. **Character and dialogue foundation**
   - Implement character and scene catalogs, dialogue view, and story state.
7. **First botanical integration**
   - Complete Verdant Hollow/Moonflower data and art metadata.
   - Reuse existing item/generator/order systems.
8. **Quests and collectibles**
   - Implement generic quest and collectible state.
9. **Artwork production**
   - Produce pending concept batches; no integration before approval.
10. **Visitor and story integration**
    - Replace placeholder requester role for approved characters.
    - Connect scenes, orders, and quest completion.
11. **Marks and unlocks**
    - Integrate configurable nursery upgrades and dimension unlock evaluation.
12. **Remaining dimensions**
    - Implement each as a separate approved slice with local catalog, art, board, and narrative content.
13. **Full validation**
    - Run content, save, visual, mobile, and Windows/Android test gates.

## Testing Strategy

### Automated content tests

- Manifest path and root-type validation.
- ID uniqueness across all entity namespaces.
- Missing and invalid dimension references.
- Duplicate and unknown character references.
- Missing or cyclic dialogue scene references.
- Unknown expression, location, portrait, or asset references.
- Missing botanical families and native dimensions.
- Invalid merge chains and unreachable item tiers.
- Unknown order/quest reward and item IDs.
- Incorrect or cyclic unlock dependencies.
- Cross-dimensional item production prohibited unless explicitly allowed.
- Lifecycle asset entries cannot be integrated while pending.
- Missing canonical production files reported explicitly.

### State and persistence tests

- Each dimension board loads, saves, leaves, and restores exactly.
- Switching dimensions cannot mutate or duplicate the active board.
- Format 2 migration initializes format 3 state once.
- Format 3 exact-key validation rejects unknown or partial data.
- Story, quest, nursery, collection, economy, and board updates stage atomically.
- Save interruption cannot partially grant or unlock.
- Recovery candidates preserve complete format 3 state.

### UI tests

- Dimension travel, active state, and locked state are visible.
- Dialogue copy advances and closes consistently.
- Nursery upgrades show requirements and current state.
- Marks, unlock requirements, and discovery status remain readable at 360x640.
- Approved asset fallback remains text-safe if a file is missing.

### Platform tests

- Windows headless suite and isolated profile reopen.
- 360x640 portrait layout and mouse/touch parity.
- Android export preparation and device/emulator smoke test only after export setup.
- Texture and save-size budgets measured before each dimension release.

## Risk Assessment

| Risk | Mitigation |
| --- | --- |
| Creative bloat before exact lore approval | Implement schemas and Verdant/Moonflower first; keep later dimensions planned |
| Save format migration loss | Keep format 2 migration explicit; test exact state and integrity digest |
| Cross-dimension board state leakage | One board map keyed by dimension and catalog-native item validation |
| Pending artwork accidentally integrated | Approval lifecycle and asset contract tests block runtime references |
| Rights ambiguity | Preserve pending state and generated-output rights record; no release clearance |
| Android memory growth | Lazy-load active dimension, unload inactive textures, track texture budgets |
| Dialogue and quest hardcoding | Declarative scene, prerequisite, and objective data with generic state classes |
| Save complexity and queue saturation | Reuse `_perform_action` staging and existing bounded ordered snapshot queue |

## File Impact Analysis

### Existing files to extend

- `scripts/game/session.gd`: add dimension, story, quest, nursery, and collection staged state.
- `scripts/persistence/save_snapshot.gd`: add format 3 exact-field validation and format 2 migration.
- `scripts/game/item_catalog.gd`: add optional native-dimension/family metadata only while preserving existing chain validation.
- `scripts/game/generator_catalog.gd`: add dimension and botanical family references.
- `scripts/game/order_catalog.gd`: add requester character ID and dimension while preserving requester-role compatibility.
- `scripts/game/progress_state.gd`: keep existing milestone compatibility, with new world state separate rather than overloaded.
- `scripts/game/economy_state.gd`: preserve known marks and add configuration only if approved.
- `scripts/ui/board_view.gd`: add dimension and nursery navigation without moving merge rules.
- `scenes/main.tscn`: retain the entry scene and add or swap child views only when implemented.
- `docs/ASSET_REGISTER.md`: record lifecycle, licenses, approval, and integration.
- `docs/ART_BIBLE.md`: update exact approved decisions only after director review.

### New files

- Data catalogs and JSON contracts described above.
- Dimension, content, character, story, quest, collectible, nursery, and asset lifecycle classes.
- Dimension, dialogue, nursery, and asset manifest UI views.
- Focused Godot test suites.

### Files not to change

- `BoardRules` merge semantics unless an existing defect is found.
- `BoardInput` mouse/touch normalization unless a dimension UI introduces a demonstrated edge case.
- `SaveStore` recovery behavior except for format-neutral snapshot integration.
- Pending artwork directories or approved prototype assets before the separate approval gates.

## Analysis Corrections (2026-12-15)

Added after `/speckit-analyze`; these refine, and do not replace, the decisions above.

### Session and state refactor (the largest integration risk)

`GameSession` (`scripts/game/session.gd`, 590 lines) owns exactly one `BoardState`, `GeneratorState`, `OrderState`, and order chain, and `SaveSnapshot` validates exactly one of each. Per-dimension state therefore requires a refactor, not an addition. Plan: introduce a `WorldState` container holding one board, generator, and order chain per dimension, make `_perform_action` operate on the active dimension's slice, and prove no behavior change with the existing 240 tests before adding any dimension feature. Format 3 and `WorldState` are foundational and precede the nursery, story, and botanical stories.

### Application shell

`scenes/main.tscn` is a single `BoardView` that builds its whole UI in code (835 lines). Nursery, dimension selection, dialogue, and board cannot be added to it without a router. Plan: a thin `scripts/ui/game_shell.gd` owns screen switching and becomes the main scene's script; `BoardView` stays instantiable on its own so `tests/test_board_view.gd` and the other 20 suites keep working unchanged.

### Provisional Marks semantics (needs director approval)

Marks are earned by orders and quests, spent only by nursery upgrades (`mark_requirements`), and only read as thresholds by dimension unlocks (`balance_at_least`). Today `data/orders.json` ends after one gold Mark, so any upgrade costing more is unreachable until more Marks are authored. Every Mark cost must be satisfiable from authored orders and quests with at least 25% slack, checked automatically by a reachability validator. All amounts are placeholders until approved (constitution: major economy changes).

### Approved decisions (director, 2026-12-15)

- **OD-1 approved: outbound crate.** Each dimension board has one outbound crate cell. Dragging a finished item onto it removes the item from that board and places it in a nursery order tray, where visitor orders that need plants from other dimensions are fulfilled. The tray keeps each item's origin dimension, so exclusivity is preserved. Tasks T132 to T136.
- **OD-2 approved: Marks semantics.** Marks are earned by orders and quests, spent only by nursery upgrades, and read as thresholds by dimension unlocks. The semantics are approved; every amount remains a placeholder to be tuned against reachability tests (T110, T112).
- **OD-3 approved: image-generation credits.** Image generation may be used for pending batches. Nothing generated is approved automatically.

### Open decisions that needed the director (now resolved above)

- **OD-1 Cross-dimension delivery.** Visitors want plants native to other dimensions, but each board is isolated and there is no inventory. Recommendation adopted: an "outbound crate" cell on each board that sends one finished item to a nursery order tray, so delivery stays a board action and needs no new inventory screen.
- **OD-2 Marks economy.** The semantics and amounts above.
- **OD-3 Image-generation spend.** The tool may consume credits per call. Each batch needs an explicit go-ahead recorded in its manifest before generation.

### Dimension exclusivity enforcement

Exclusivity is enforced at four points, not one: a generator's output item must be native to the generator's dimension; a dimension's board must reject items not native to it on load; an order's required items must be native to its `dimension_id`; quest rewards never grant board items. `BoardState.load_data` currently accepts any item in the global catalog, so the per-dimension check is new work.

### Texture and Android policy

Existing imports are lossless (`compress/mode=0`, no mipmaps) and `project.godot` has no ETC2/ASTC import setting, which Android export requires for compressed targets. Decode budget (provisional, to be measured on a device): at most 64 MB of decoded textures for the active scene (RGBA8 is 4 bytes per pixel); board sprites 192 x 192 (0.14 MB); portraits at most 512 x 512 (1 MB); a full-screen background at most 1080 x 1920 (8 MB). Only the active dimension's art is loaded.

### Staged art generation

Whole-image generation drifts. Each character and plant family goes through approved stages, and each stage uses the approved prior stage as an input reference image: (1) style anchor from approved batches 002 and 003; (2) model sheet (turnaround, silhouette, palette swatch) and director approval; (3) expression sheet generated from the approved model sheet; (4) poses and sprites; (5) a deterministic cutout and export tool produces separate transparent PNGs; (6) an automated validator checks size, alpha, and background. Rejected revisions are kept and linked by `supersedes`.

### Originality and rights

`docs/references/` contains Gossip Harbor wiki captures. FR-022 therefore needs an explicit originality review (name and identity collision check against those files) before any canon name is finalized. Generated-art rights remain unreviewed for batches 001 to 003; a rights review must complete before any release build.

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
| --- | --- | --- |
| None | The implementation uses the existing catalog, staged-session, and save architecture | There is no constitution exception to track |
