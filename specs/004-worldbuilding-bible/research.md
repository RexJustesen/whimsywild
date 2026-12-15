# Phase 0 Research: Creative Content Integration

## Decision: Keep JSON manifests for content, GDScript classes for validation and state

**Rationale**: The existing item, generator, order, board, and snapshot systems already use JSON data and small GDScript catalog/state objects. This is inspectable, testable, mobile-safe, and avoids introducing serialized resource complexity for editor-only content.

**Alternatives considered**:
- Godot custom Resources for every entity: stronger editor integration, but more format and migration work without a demonstrated need.
- Direct hardcoded dictionaries in GDScript: fastest initially, but poor maintainability and impossible to update narrative or botanical content independently.
- A database: unnecessary for the local-first game and content scale.

## Decision: Add a content manifest and cross-catalog registry

**Rationale**: A root manifest gives startup one deterministic list of content files and allows missing or duplicate content to fail before gameplay. `ContentRegistry` validates each catalog and then validates cross-references, while individual catalogs continue to own field validation.

**Alternatives considered**:
- Loading every file in `data/` by convention: error-prone and difficult to validate deterministically.
- One monolithic JSON file: simple initially but unsuitable for character, dimension, or botanical scale.

## Decision: Use stable, lowercase snake-case IDs

**Rationale**: Existing IDs such as `moonflower_seed` are already stable dictionary keys and save values. IDs are immutable gameplay references and must not change when display names or artwork change.

**Pattern**:
- Dimensions: `verdant_hollow`, `cloudmere_isles`, `luminara_deep`, `emberwild`, `shimmering_expanse`, `starfall_gardens`
- Characters: `<dimension>_<role>` or stable proper names
- Plants: `<dimension>_<botanical_name>`
- Items: `<plant_id>_<growth_stage>`
- Scenes: `<dimension>_<chapter>_<number>`
- Assets: `<asset_type>/<stable_id>/<asset_variant>.png`

**Alternatives considered**:
- Display names as IDs: rejected because localization and copy edits would change gameplay references.
- Numeric IDs: rejected because debugging and content review are less readable.

## Decision: Add one persistent board state per dimension

**Rationale**: A dimension map should store which board dimensions, occupied items, generators, and pending snapshot belong to that dimension. Switching dimensions stages the active board and restores the selected dimension board from `dimension_state`.

**Alternatives considered**:
- One shared board with dimension metadata: rejected because it cannot isolate exclusive flora and environments.
- Loading dimension state from one save file per dimension: unnecessary complexity and weaker atomic cross-dimension transactions.

## Decision: Store dimension boards in one format-bumped snapshot

**Rationale**: Existing snapshots are atomic and maintain a digest, so new boards, narrative state, upgrades, quests, and economy must join that transaction boundary. Format 2 cannot remain exact because it currently has one board and no world/narrative fields.

**Alternatives considered**:
- Separate save files per subsystem: rejected because it weakens exactly-one-snapshot semantics and complicates recovery.
- Keep format 2 and add optional fields: rejected because exact-key validation and deterministic migration would become ambiguous.

## Decision: Bump saved content to format 3 with deterministic migration

**Rationale**: Format 3 will be exact-field and add `world`, `narratives`, `nursery`, and `collections`. Format 2 migration creates the Verdant nursery as the initial world, initializes later dimensions as locked, creates empty nursery/quest/collection/narrative state, and preserves the format 2 board as the Moonflower/initial dimension board.

**Alternatives considered**:
- Migrate format 1 directly to format 3: avoid; format 2 should remain the intermediate migration path, preserving existing code and test coverage.
- Reject format 2 saves: rejected because existing player data must preserve.

## Decision: JSON is canonical, approved Godot assets are production resources

**Rationale**: JSON represents IDs and metadata. Textures remain resource files under `assets/` and are resolved through a manifest-aware art loader. This keeps missing assets distinguishable from missing content and permits text fallbacks.

**Alternatives considered**:
- Store base64 artwork in JSON: rejected due to size and poor Godot resource caching.
- Introduce resource classes for all art: only useful after a manifest and approval pipeline show a demonstrated need.

## Decision: Introduce an asset lifecycle manifest, not automatic approval

**Rationale**: A manifest distinguishes `planned`, `prompt_prepared`, `generated`, `awaiting_review`, `approved`, `integrated`, and `validated`. Runtime startup ignores entries that are not approved, and integrated assets must exist in production locations.

**Alternatives considered**:
- Put pending assets beside production assets: rejected because accidental import/reference remains possible.
- Infer approval from directory location: rejected because lifecycle history and rights metadata would be lost.

## Decision: Use the Copilot image-generation capability for original artwork when available

**Rationale**: The environment exposes `image_generation`, so character concepts and concept sheets may be prepared through the approved workflow. Generated content is not production artwork until it has a pending batch, preview, license/rights review, dimensions and director approval.

**Alternatives considered**:
- Download web assets immediately: rejected unless exact individual license and redistribution rights are verified.
- Treat existing generated prototype sprites as production release art: rejected; the asset register marks rights unreviewed.

## Decision: Implement a simple data-driven dialogue state machine

**Rationale**: Dialogue files contain ordered lines and explicit next scene, trigger, and condition references. Runtime state records seen/complete scene IDs and local line indexes. Gameplay logic evaluates declarative prerequisites and emits scenes rather than hardcoding character dialogue.

**Alternatives considered**:
- A general quest engine with arbitrary scripts: rejected because arbitrary downloaded scripts are prohibited and existing scope does not require scripting.
- A hardcoded board-view dialogue switch: rejected because it prevents independent copy edits.

## Decision: First implement Verdant Hollow as the initial new dimension, retain Moonflower compatibility

**Rationale**: Verdant Hollow is the base enchanted woodland and naturally supports the existing Moonflower family. Cloudmere, Luminara, Emberwild, Shimmering Expanse, and Starfall are represented in schemas and navigation catalogs before full implementation.

**Alternatives considered**:
- Implement all six at once: rejected due to unapproved exact lore and art and excessive untestable work.
- Hide unimplemented dimensions: rejected because the architecture and unlock data should cover all initial worlds.

## Decision: No real-time wait, pay-to-win, or event-punishment mechanic

**Rationale**: Unlock conditions are configured achievements or mark thresholds and can remain permanent. Seasonal or optional dimension variants must not be the only route to permanent progression.
