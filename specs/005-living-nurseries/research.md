# Research: Living Nurseries

Decisions that resolve the plan's unknowns. Each was checked against the current repository (feature 004 state: 44 suites, 962 passing). Nothing here assumes a system that does not exist.

## R1. What is a "hub", technically?

- **Decision**: A hub is a data record (`data/hubs.json`) keyed by a **hub id** that is either `nursery` or an existing dimension id. The saved board, generator and order chain slices that `WorldState` already keeps per dimension become keyed by hub id, so the Nursery gets its own slice with no new storage concept. `DimensionCatalog` is not changed (still six dimensions); `HubCatalog` knows the seventh id, `nursery`.
- **Rationale**: `WorldState` already stores one slice per key and validates keys only as snake_case ids plus "visited". Adding a seventh key is the smallest change that gives the Nursery a board (spec Clarification 5) without touching the unlock graph of the six dimensions.
- **Alternatives**: (a) Add `nursery` as a seventh dimension: rejected, it would break the six-dimension tests, the reachability graph and the differentiation docs. (b) A separate Nursery board object outside `WorldState`: rejected, it would duplicate the transactional save path in `GameSession._perform_action`.

## R2. Where does restoration state live?

- **Decision**: Nothing new is stored for visuals or goals. An area's visual state, a feature's level, an effect's presence and a goal's completion are all **derived on demand** from state that already persists: `nursery.installed_upgrade_ids`, `narratives.story.completed_scene_ids`, `narratives.quests`, `economy`, and `world.unlocked_dimension_ids`. Upgrade ids stay globally unique across hubs.
- **Rationale**: FR-004 requires restoration to never disagree with installed upgrades; derivation guarantees it. SC-007 ("the effect disappears when the level is not installed") is automatic. It removes the need to migrate area state.
- **Alternatives**: A stored per-area state map (`decor_slot_states` already exists in `NurseryState`): rejected as a source of truth because it can drift from `installed_upgrade_ids`. `decor_slot_states` stays unused and is reserved.

## R3. What must be persisted that is new?

- **Decision**: Format 4 added the Nursery board slice and `hubs.seen_introduction_ids`. The director approved Format 5 to add `hubs.pending_introduction_ids`, an ordered queue of fired but unacknowledged introductions. Format 4 migrates with an empty pending queue; Formats 1–3 continue through their existing migrations. Preserve each original stored digest for commit matching.
- **Rationale**: Project rule: new saved state needs a format bump with a deterministic migration, and `SaveStore` matches commits through `source_digest`. Putting `seen_introduction_ids` in a new section rather than in `story` keeps the existing exact-field validators of format 3 sections unchanged.
- **Alternatives**: Store seen introductions in `StoryState.seen_character_ids`: rejected (different meaning, exact-field validator). Skip persistence and re-show tips each launch: rejected (violates FR-019 "once").

## R4. Migration of an existing player (SC-006)

- **Decision**: On 3→4: add an empty `hubs` section; add a fresh Nursery slice (starter board with generator, crate, a fresh Nursery order chain `nursery_first_request` onward); keep the Verdant Hollow slice, its orders and the tray exactly as saved; set `active_dimension_id` to `nursery`; keep `verdant_hollow` unlocked and visited. Unlock state is not reduced. The tray stays in `world.nursery_tray`.
- **Rationale**: Never removes progress (FR-014, edge cases). A migrated player who already completed Verdant orders is not asked to repeat them, and Nursery orders have different ids so no reward is paid twice.
- **Risk**: The Nursery chain adds Marks supply beyond what the 004 reachability report assumed; the report must be re-run and the placeholder economy re-reviewed (task, not a blocker).
- **Fixture set**: Migration tests use four named fixtures: (1) fresh format-3, (2) mid-play format-3, (3) format-3 with a nearly-full tray, and (4) format-3 with completed Verdant scene/order/story state. Each fixture has an exact expected Format-4 payload; migrations only add `hubs` and `world.dimensions.nursery`, preserve every existing value, and keep the source digest.

## R5. New-game flow and the gateway

- **Decision**: A new game starts in the Nursery hub with only `nursery` unlocked. The opening is two scenes (letter, Wick greeting). The first order is on the Nursery board (`nursery_first_request`, a Moonflower bloom, requester Hortense). A new first upgrade, **Mend the Gateway** (gateway area, level 1), carries the existing `unlock_gateway` effect for `verdant_hollow`. The existing seven upgrades are re-homed to areas/levels (R6).
- **Rationale**: Matches Clarification 5 (Verdant reached through the gateway after the first gateway upgrade) and gives a real first goal that is also tappable in the scene.
- **Alternatives**: Keep Verdant unlocked from the start: rejected because it removes the purpose of the first gateway upgrade and the sense of travel.

## R6. Areas, features and levels — mapping onto existing upgrades

- **Decision**: Reuse the existing `nursery_upgrades.json` records. Each gets new fields: `hub_id`, `area_id`, `feature_level` (1-based), `piece_state_id` and `effects[]` (superset of today's `unlock_effects`; the old key stays readable). An **area** has one or more **features**; a feature is an ordered chain of upgrade records linked by `feature_id` and `feature_level`. Installing level N requires level N−1 (a derived `installed_upgrade` prerequisite).
- **First-release Nursery areas (6)**: courtyard, greenhouse, reception, gateway room, seed storage, research loft. Features: courtyard (1 level), greenhouse (generator effect, 2 levels), reception (orders effect, 2 levels), gateway (travel, 2 levels), seed storage (tray effect, 2 levels), research loft (story, 1 level). The conservatory and second gate stay as content for later releases and are not part of the first release.
- **Rationale**: Reuses the validated catalog and the install transaction.

## R7. Effects: exactly three, all derived (spec FR-013)

- **Decision**:
  1. `generator_extra_output {generator_id, extra}`: an activation yields up to `extra` additional output items into empty cells; no randomness. Applied at activation time from `installed_upgrade_ids`.
  2. `tray_capacity {slots}`: `NurseryTrayState` capacity becomes `base + max installed bonus`, capped at 8. The tray save validator reads capacity from the derived value, so a save with more items than the base capacity loads only while the feature is installed (upgrades are never uninstalled).
  3. `unlock_orders {chain_id}`: an order may declare `requires_upgrade_id`. When the active chain's next order requires an upgrade that is not installed, the chain **waits**; installing the upgrade makes the next order active inside the same transaction. This is how "new visitors at the reception desk" ships without concurrent orders.
- **Reception mapping**: each reception upgrade names exactly one order chain through `unlock_orders.chain_id`; level 1 releases one explicitly defined chain and level 2 releases only its explicitly listed replacement chain. It never implies that every visitor or order appears.
- **Tray boundaries**: `tray_capacity.slots` is 1-4 per effect. Base capacity is 4; installed bonuses are summed and capped at 8. There is no upgrade-uninstall path, and hypothetical old saves can never silently lose tray items.
- **Rationale**: Smallest additions that satisfy "influence the game mechanics". No new currency, no timers.
- **Alternatives**: Concurrent order slots (rejected: large change to `OrderState` and the board UI); random bonus output (rejected: untestable and un-explainable); research recipes and collections (deferred by Clarification 3).

## R8. Goals

- **Decision**: Goals are data (`data/goals.json`), ordered per hub, each with a completion `Prerequisite` and an optional reveal `Prerequisite`. The current goal is the first goal of the hub whose completion does not hold. Completion is derived, so goals need no saved state and no migration. A goal may highlight an area, offer a scene, and carry plain-language reward text. One additive `Prerequisite` type is added: `completed_order` (an order id), because "fulfill your first order" cannot be expressed today (only scenes, quests, upgrades, dimensions, balances and milestones exist).
- **Alternatives**: Stored goal state (rejected: can drift, needs migration); reuse `quests.json` (rejected: quests are reward-bearing narrative arcs that the economy counts, goals are guidance).

## R9. Introductions (FR-019) and the opening (FR-020)

- **Decision**: `data/introductions.json`: `{id, trigger, title, text}` with triggers `first_launch_hub`, `first_marks_earned`, `first_order_ready`, `first_generator_tap`, `first_crate_use`, `first_tray_item`, `first_upgrade_installed`. Each plays once (id recorded in `hubs.seen_introduction_ids`) and is listed under "Tips" in the goals view. The opening becomes `nursery_opening_01` (letter) and `nursery_arrival_02` (greeting plus first goal); the other first-session scenes are trimmed to one or two lines each and the explanations move into introductions. Scene ids stay stable; scene 01 keeps three lines (an input-parity test depends on it).
- **Durability amendment**: Queue eligible unseen introduction IDs in the same transaction as the triggering event, in firing order. Acknowledgement moves the ID from pending to seen in one transaction. Format 4 cannot reconstruct historic unrecorded interactions, so its migration does not invent pending events.
- **Rationale**: The director's feedback shows the problem is explanation placement, not canon.

## R10. Hub scene composition and art workflow (Clarification 2)

- **Decision**: A hub layout is data: a backdrop asset id plus areas with a normalized anchor rectangle on a 720×1280 design stage and ordered state pieces (`neglected`, `restored`, `upgraded`). Pieces are **freestanding vignettes on transparent backgrounds** (a cleared fountain plaza, a mended greenhouse) placed over a mostly open backdrop with empty ground, not seamless overlays. Placement is by anchor and fit-scale, so a piece never needs pixel alignment with the backdrop.
- **Rationale**: Image generation here is reliable only for one transparent item per request with an approved sheet as the sole style reference; a newly generated image cannot be used as a reference (failed 4 times), so seamless overlay alignment is not achievable. Vignettes are consistent with the approved board sprites.
- **Placeholders**: Until a piece is approved, the area draws a labelled placeholder panel at its anchor. The whole hub is therefore buildable and testable before any art exists, and art can be integrated area by area.
- **Limitation (honest)**: The agent cannot view generated images. Alignment and consistency are checked by program (size, alpha, bounds) and by director review of composed screenshots. Layout anchors are data, so a misplaced piece is fixed without regeneration.

## R11. UI architecture

- **Decision**: Replace `NurseryView` with a generic `HubView` (hub-driven); `GameShell` screens become HUB, BOARD, TRAVEL. `BoardView` is reused unchanged except its "Nursery" button becomes a return-to-hub control. `DimensionView` remains as the travel map opened by tapping the restored gateway. `DialogueView` is reused. New small views: `GoalsBook`, `AreaSheet` (cost/effect/confirm) and `IntroductionCard`. The board icon is a bottom-right button using the approved generator-or-crate style sprite, with a "ready" badge when `Milestones`/order logic says an order is completable.
- **Rationale**: Reuses the board, feedback and input code that has 962 passing tests; the hub is the only new screen.

## R12. Performance and Android (planning budgets, to be verified on device)

- **Decision**: Hub textures load on entry and release on exit (`ItemArt.background_texture` already does this). Budget per hub: backdrop 720×1280 plus at most 12 piece textures of at most 384 px on the long edge, about 16 MB decoded. Pieces are exported at 2× the design size at most. ETC2/ASTC import remains a T127 decision from feature 004; this feature must not change `project.godot` import settings. Android execution stays an open gate until a device test runs.

## R13. Art volume and approval gates

- **Decision**: First-release art: 2 backdrops (Nursery, Verdant Hollow), about 15 Nursery pieces, about 9 Verdant pieces, a board icon and one introduction-card frame, about 27 generated images, each one request. Approval gates (director): (1) hub style and the Nursery backdrop, (2) four first pieces (courtyard restored, courtyard upgraded, greenhouse neglected, greenhouse restored), (3) the full Nursery set, (4) Verdant Hollow identity and its set. Nothing integrates before its gate; every asset is registered in `data/assets.json` as `integrated` only after approval.

## R14. Risks

- Generated-piece style drift across 27 separate requests (mitigation: approved sheet as sole reference, consistent prompt template, early gate on three pieces).
- The migration changes the first-hour flow for existing saves (mitigation: nothing deleted, covered by migration tests and the existing cross-process tool).
- The cross-process reopen tool and 962 tests assume today's shell; they must be updated in the same tasks that change the shell.
- Marks supply grows (second chain). Economy remains placeholder; reachability validator is re-run.

## R15. Added C1-C12 acceptance controls

- **C1/C2/C3**: onboarding, every-upgrade before/after visual state and 360 x 640 geometry are named acceptance tests in tasks and quickstart.
- **C4**: completed goals are derived, with no separate saved completed-goal record.
- **C5**: each reception upgrade maps to exactly one named order chain.
- **C6**: G2 approves exactly four first pieces, not three.
- **C8/C9**: migration uses one canonical Format-4 fixture plus a four-fixture set (fresh, mid-play, nearly-full tray, completed Verdant).
- **C10**: placeholder hubs retain board/travel controls and show one plain in-progress goal with no areas or residents.
- **C11**: `Hub.board_owner_id` must equal `Hub.id`.
- **C12**: tray capacity base and boundary behavior is 4, 1-4 per effect, and 8 maximum.
