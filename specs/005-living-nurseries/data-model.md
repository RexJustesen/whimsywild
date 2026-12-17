# Data Model: Living Nurseries

Extends the feature 004 data model. Everything listed as **derived** is computed from existing saved state and is never stored. Field names are the exact keys used in JSON and in saves.

## 1. Content (versioned JSON under `data/`)

Registered in `data/content_manifest.json` (`manifest_version` stays 1 with three new optional keys: `hubs`, `goals`, `introductions`). All ids are `^[a-z][a-z0-9_]*$` and unique within their file.

### Hub (`data/hubs.json`)

| Field | Type | Constraint |
|---|---|---|
| `id` | id | `nursery` or an existing dimension id |
| `display_name` | text | 1-60 chars |
| `kind` | enum | `home`, `dimension` |
| `backdrop_asset_id` | id | an `environment` asset in the asset manifest |
| `board_owner_id` | id | equals `id` (the saved slice key) |
| `design_size` | `[w, h]` | fixed `[720, 1280]` in the first release |
| `board_icon_rect` | `[x, y, w, h]` | within the design size, minimum 96 x 96, bottom-right quadrant |
| `areas` | Area[] | 1-12 |
| `residents` | Resident[] | 0-8 |

A dimension with no hub record gets a **placeholder hub** generated at load (one backdrop-less area list empty, a Travel and Board control only), marked `placeholder: true` at runtime, never saved.
Its placeholder goal text is "This dimension's hub is still in progress." It has no areas, residents or restoration targets, but keeps the board icon and travel control available.

### Area (inside a Hub)

| Field | Type | Constraint |
|---|---|---|
| `id` | id | unique within the hub |
| `display_name` | text | |
| `anchor_rect` | `[x, y, w, h]` | inside the design size; areas must not overlap each other or the board icon |
| `pieces` | map state id → asset id | state ids from `neglected`, `restored`, `upgraded`; `neglected` required; each asset id is a `hub_piece` asset |
| `feature_id` | id or null | the feature whose upgrade chain restores this area |

Derived **visual state** of an area: `upgraded` if the highest-level upgrade of its feature that has a defined `upgraded` piece is installed; else `restored` if level 1 is installed; else `neglected`. A state whose piece asset is not approved renders the placeholder.

### Feature and Upgrade (`data/nursery_upgrades.json`, extended)

Existing fields are unchanged (`id`, `display_name`, `category`, `mark_requirements`, `prerequisites`, `visual_asset_state_id`, `narrative_scene_id`, `unlock_effects`). New optional fields; an upgrade without them keeps working as a legacy record.

| Field | Type | Constraint |
|---|---|---|
| `hub_id` | id | an existing hub |
| `area_id` | id | an area of that hub |
| `feature_id` | id | shared by all levels of a feature |
| `feature_level` | int | 1-3; level N>1 must have an installed-upgrade prerequisite on the same feature level N-1 (validated) |
| `piece_state_id` | enum | `restored` or `upgraded`: the state this upgrade puts the area into |
| `effects` | Effect[] | 0-4; superset of `unlock_effects`, which remains readable |
| `effect_text` | text | plain-language line shown before installing and after (FR-013) |

### Effect (inside an Upgrade)

| `type` | Fields | Meaning |
|---|---|---|
| `advance_stage` | `stage` | legacy |
| `unlock_gateway` | `target_id` | legacy; unlocks a dimension |
| `reveal_character` | `target_id` | legacy |
| `generator_extra_output` | `generator_id`, `extra` (1-2) | each activation yields up to `extra` more output items into empty cells |
| `tray_capacity` | `slots` (1-4) | tray capacity increases by `slots`, base 4, maximum 8 total across installed effects; boundary tests cover 1, 4 and total 8 |
| `unlock_orders` | `chain_id` (an order id that exists) | releases orders whose `requires_upgrade_id` names this upgrade |

### Order (`data/orders.json`, extended)

New optional field `requires_upgrade_id` (id of an upgrade). When an order's `replacement_order_id` points to an order that requires an uninstalled upgrade, the chain **waits** (active order null, chain not complete) until the upgrade is installed. Validation: the required upgrade exists; a chain may not wait on an upgrade that itself needs an order inside that chain (cycle check).

### Goal (`data/goals.json`)

| Field | Type | Constraint |
|---|---|---|
| `id` | id | |
| `hub_id` | id | |
| `order` | int | unique within the hub, 1-200 |
| `title` | text | 1-60 chars, plain language |
| `description` | text | 1-140 chars |
| `reveal_when` | Prerequisite[] | all must hold for the goal to be shown (default empty) |
| `completed_when` | Prerequisite | single condition |
| `highlight_area_id` | id or null | an area of the hub, glows while this is the current goal |
| `offer_scene_id` | id or null | a scene offered once when the goal completes |
| `reward_text` | text | what the player gains, plain words |

Derived **current goal**: the lowest `order` goal in the hub whose `reveal_when` holds and whose `completed_when` does not. Derived **goal progress**: the requirement text and the numeric progress for `balance_at_least` and `completed_order`.
Completed-goal state is derived on demand and is never stored in `HubState`.

### Prerequisite (`contracts/prerequisite.schema.json` from 004, extended)

One additive type: `completed_order` with `target_id` (an order id), true when that order is in `orders.completed_order_ids` of any hub. Existing types are unchanged.

### Resident / Placement (inside a Hub)

| Field | Type | Constraint |
|---|---|---|
| `character_id` | id | an existing character with a portrait or a sprite entry |
| `area_id` | id | an area of the hub |
| `anchor` | `[x, y]` | inside the area's rect |
| `visible_when` | Prerequisite[] | |
| `scene_id` | id or null | the scene offered on tap; must be unlocked by its chapter prerequisites |

### Introduction (`data/introductions.json`)

| Field | Type | Constraint |
|---|---|---|
| `id` | id | |
| `trigger` | enum | `first_launch_hub`, `first_marks_earned`, `first_order_ready`, `first_generator_tap`, `first_crate_use`, `first_tray_item`, `first_upgrade_installed` |
| `title` | text | 1-40 chars |
| `text` | text | 1-160 chars |

Introductions never block play: a card with a single Got it button.
The catalog contains at most 64 definitions, so every authored introduction can fit in the combined pending and seen history.

### Asset manifest

`AssetManifest.CATEGORIES` gains `hub_backdrop` and `hub_piece`. A `hub_piece` entry requires `entity_id` = `<hub_id>_<area_id>` and its state is the file stem suffix (`_neglected`, `_restored`, `_upgraded`). Lifecycle rules are unchanged (`approved` or later is loadable; `integrated` needs width, height and alpha).

## 2. Saved state (Save Format 5)

Format 4 top-level keys, with an extended `hubs` section:

```
format_version, generation, progress, economy, world, narratives, nursery, collections, hubs, integrity
```

`hubs` is exactly `{"seen_introduction_ids": [id, ...], "pending_introduction_ids": [id, ...]}`. Each ordered list has 0–64 unique ids; together they contain at most 64 distinct ids, with no overlap. Each id must be known when introduction content is loaded, otherwise any valid id. Pending IDs are queued in trigger order and move to the end of the seen list on acknowledgement.

### Migration 4 → 5

Verify the Format 4 snapshot and its digest, retain its entire state and seen-ID order, add an empty `pending_introduction_ids` list, and preserve the original stored digest for commit matching. Historical interactions that Format 4 did not record cannot be reconstructed; do not invent pending introductions. Formats 1–3 migrate through their existing transformations to Format 5.

Changes inside existing sections, with no new keys:

- `world.dimensions` may contain the key `nursery` (a board/generator/orders slice like any dimension). `DimensionState` accepts `nursery` as an active, unlocked and visited id; the six dimension ids are still validated against the dimension catalog.
- `world.nursery_tray.slots`: maximum length is the derived tray capacity (4 to 8), not the constant 4.
- `world.dimensions.<id>.orders`: unchanged shape; `active_order_id` may be `null` while the chain is waiting on an upgrade.
- `nursery.installed_upgrade_ids` now also holds upgrade ids from dimension hubs.

### Migration 3 → 4 (deterministic)

1. Set `format_version` 4; keep the stored file's digest as `source_digest`.
2. Add `hubs: {"seen_introduction_ids": []}`.
3. If `world.dimensions.nursery` is absent: add a fresh slice (starter board with the Moonflower generator and outbound crate, orders at `nursery_first_request`, which is fresh and not completed).
4. Set `world.active_dimension_id` to `nursery`; add `nursery` to `unlocked_dimension_ids` and `visited_dimension_ids` (appended, order preserved).
5. Never remove or reorder any existing slice, upgrade, scene, Marks balance, order or tray item.
6. Format 1 and 2 saves migrate through 3 then 4 with one stored digest.

Round-trip and reopen tests must prove the same exact state for 10 consecutive trials (SC-005).

## 3. Derived runtime values

| Value | Source |
|---|---|
| area visual state | installed upgrades of the area's feature |
| feature level | highest installed `feature_level` for the feature |
| tray capacity | `4 + sum(tray_capacity.slots)` over installed upgrades, maximum 8 |
| generator extra output | max `extra` over installed matching effects |
| waiting order chain | active order null and next order's `requires_upgrade_id` not installed |
| board-ready badge | the active order's required items are all on the board |
| current goal | first incomplete revealed goal |
| tips list | introductions whose id is in `seen_introduction_ids` |

## 4. Validation summary (all at content load, all with tests)

- hub ids resolve; area anchors inside the design size and non-overlapping; board icon not overlapped.
- every piece asset exists with category `hub_piece`; every area has a `neglected` piece entry (placeholder allowed at runtime until approved).
- every upgrade's `hub_id`/`area_id`/`feature_id` resolve; feature levels are contiguous from 1 and chained by prerequisites.
- every effect's referenced generator, order, dimension and character exists; dimension exclusivity (feature 004) still holds.
- goals: unique `order` per hub; `highlight_area_id`, `offer_scene_id` resolve; the goal chain of each hub is **reachable** (extend the T112 reachability validator).
- introductions unique; triggers valid; text lengths within limits.
- orders: `requires_upgrade_id` resolves; no wait cycle.
- no hub or goal text hard-coded in scripts.
