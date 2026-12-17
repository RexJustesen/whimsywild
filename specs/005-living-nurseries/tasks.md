---

description: "Task list for Living Nurseries (feature 005)"
---

# Tasks: Living Nurseries

**Input**: Design documents from `/specs/005-living-nurseries/`

**Prerequisites**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md), [data-model.md](data-model.md), [contracts/](contracts/), [quickstart.md](quickstart.md)

**Tests**: Included. The constitution requires automated tests for important gameplay logic and reliable versioned saves; each story lists its test tasks first. Run commands are in [quickstart.md](quickstart.md). Only one Godot process may run at a time; run `Godot --headless --editor --path . --quit` after adding any `class_name` script.

**Organization**: Tasks are grouped by user story. `data-model.md` is the canonical source for field constraints; tasks cite it as `data-model.md Entity.field` and restate a constraint only where a task narrows it.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: can run in parallel (different files, no dependency on an unfinished task)
- **[Story]**: US1 to US6 map to the user stories in spec.md
- **APPROVAL**: a director gate. Nothing after it that depends on the approved artwork may integrate until the director records approval. Agents never mark artwork approved.

## Story Map

| Story | Priority | Goal | Spec |
|---|---|---|---|
| US1 | P1 | See the Nursery come back to life | FR-001 to FR-006 |
| US2 | P1 | Reach the board from the hub with one tap | FR-007 to FR-011 |
| US3 | P2 | Interact with restored features that matter | FR-012 to FR-016 |
| US4 | P2 | Always know the next goal | FR-017 to FR-020 |
| US5 | P2 | Every dimension has its own hub | FR-021 to FR-025 |
| US6 | P3 | The story happens in the hubs | FR-026 to FR-028 |

---

## Phase 1: Setup

**Purpose**: baseline, scaffolding and art rules. No behavior changes.

- [X] T001 Record the baseline: run the full suite, `tools/validate_content.gd` and 3 trials of `tools/cross_process_reopen.gd`, and write the counts (expected 44 suites, 962 passed, `CONTENT OK`) at the top of the new 005 entry in `docs/PRODUCTION_CHANGELOG.md`; stop and report if the baseline is not green.
- [X] T002 [P] Create empty `data/hubs.json`, `data/goals.json` and `data/introductions.json` (each `[]`) and add the optional manifest keys `hubs`, `goals`, `introductions` to `data/content_manifest.json`; the loader reading them is T013.
- [X] T003 [P] Add a "Hub scenes" section to `docs/ART_BIBLE.md`: a backdrop (720 x 1280 design, open ground, no baked area content) plus freestanding transparent piece vignettes; piece export at most 384 px on the long edge; naming `hub_<hub_id>_<area_id>_<state>`; budgets from research.md R12; one piece per generation request with the approved Lanternshroom sheet as the sole style reference (research.md R10).
- [X] T004 [P] Add a hub-batch section to the review checklist in `art/pending-approval/asset-batch-template/` (piece alpha, transparent border, size budget, anchor-fit preview on the composed hub, readability at 360 x 640, provenance, proposed usage, limitations).

---

## Phase 2: Foundational (blocks every user story)

**Purpose**: catalogs, validators, Save Format 5, the Nursery board slice, derived effects and the session contract. No UI.

**CRITICAL**: no user story work starts until T020 is done.

### Content catalogs and validation

- [X] T005 [P] Add the categories `hub_backdrop` and `hub_piece` to `AssetManifest.CATEGORIES` in `scripts/game/asset_manifest.gd`, with the entity-id rule from data-model.md ("Asset manifest" section: `hub_piece` entity id is `<hub_id>_<area_id>`); extend `tests/test_asset_manifest.gd` with an accepted and a rejected entry.
- [X] T006 [P] Add the `completed_order` prerequisite type (data-model.md "Prerequisite") to `scripts/game/prerequisite.gd` and `scripts/game/world_progress.gd` (true when the order id is in any hub's `completed_order_ids`); update `specs/004-worldbuilding-bible/contracts/prerequisite.schema.json` (type enum and `target_id` requirement); cover true, false and unknown-id cases in `tests/test_prerequisite.gd`.
- [X] T007 [P] Implement `scripts/game/hub_catalog.gd` (`HubCatalog`): load and validate every constraint of data-model.md `Hub.id`, `Hub.display_name`, `Hub.kind`, `Hub.backdrop_asset_id`, `Hub.board_owner_id`, `Hub.design_size`, `Hub.board_icon_rect`, `Hub.areas`, `Hub.residents`, `Area.id`, `Area.display_name`, `Area.anchor_rect`, `Area.pieces`, `Area.feature_id`, `Resident.character_id`, `Resident.area_id`, `Resident.anchor`, `Resident.visible_when`, `Resident.scene_id`; require `Hub.board_owner_id == Hub.id`; reject overlapping anchors and a board icon smaller than 96 x 96; generate a runtime placeholder hub for any dimension without a record (never saved); the placeholder has the visible text "This dimension's hub is still in progress.", retains the board icon and travel control, and has no areas, residents or restoration targets; write `tests/test_hub_catalog.gd` covering each rejection and the placeholder.
- [X] T008 [P] Implement `scripts/game/goal_catalog.gd` (`GoalCatalog`): validate data-model.md `Goal.id`, `Goal.hub_id`, `Goal.order`, `Goal.title`, `Goal.description`, `Goal.reveal_when`, `Goal.completed_when`, `Goal.highlight_area_id`, `Goal.offer_scene_id`, `Goal.reward_text`; derive the current goal and progress text from a `WorldProgress` state; write `tests/test_hub_goals.gd` (reveal order, completion, no goal left, `completed_order`, `balance_at_least` progress text).
- [X] T009 [P] Implement `scripts/game/introduction_catalog.gd` (`IntroductionCatalog`): validate data-model.md `Introduction.id`, `Introduction.trigger`, `Introduction.title`, `Introduction.text`; write the validation cases into `tests/test_introductions.gd`.
- [X] T010 [P] Extend `scripts/game/nursery_catalog.gd` for the optional upgrade fields data-model.md `Upgrade.hub_id`, `Upgrade.area_id`, `Upgrade.feature_id`, `Upgrade.feature_level`, `Upgrade.piece_state_id`, `Upgrade.effects`, `Upgrade.effect_text` and the effect types in data-model.md `Effect`; validate feature levels contiguous from 1 and chained by an `installed_upgrade` prerequisite; keep legacy records and `unlock_effects` loading; write `tests/test_upgrade_features.gd`.
- [X] T011 [P] Extend `scripts/game/order_catalog.gd` and `scripts/game/order_state.gd` for data-model.md `Order.requires_upgrade_id`: validate it resolves, reject a wait cycle, and allow `active_order_id` to be `null` while a chain waits; add the waiting-chain cases to `tests/test_order_catalog.gd` and `tests/test_order_state.gd`.
- [X] T012 [P] Implement `scripts/game/hub_state.gd` (`HubState`) holding exactly data-model.md `hubs.seen_introduction_ids` (0 to 64 unique ids) with `to_data`/`load_data` and exact-key validation through `StateValidation`; write `tests/test_hub_state.gd`.
- [X] T013 Wire the three new catalogs into `scripts/game/content_registry.gd` and `data/content_manifest.json` loading, and add every cross-reference check from data-model.md section 4 (hub to area to feature to upgrade to goal to asset to scene to character, plus order and effect references); extend `tools/validate_content.gd` output (`CONTENT OK` line lists hubs, goals, introductions); add rejection cases to `tests/test_content_registry.gd`. Depends on T005 to T012.

### Persistence and world

- [X] T014 Implement Save Format 4 in `scripts/persistence/save_snapshot.gd` and `scripts/persistence/save_store.gd`: `FORMAT_VERSION` 4, the `hubs` section, deterministic 3-to-4 migration exactly as data-model.md "Migration 3 to 4" (and 2 to 4, 1 to 4 through 3, one stored digest), recovery prompt behavior unchanged; define one canonical Format-4 fixture and write `tests/test_save_format_4.gd` against it (exact keys and Nursery slice, 3→4/2→4/1→4, existing progress untouched, round trip, corrupt `hubs` rejected). Depends on T012.
- [X] T015 Let `scripts/game/dimension_state.gd` and `scripts/game/world_state.gd` accept the hub id `nursery` as an active, unlocked, visited and slice key while still validating the six dimension ids against the catalog; add `WorldActions.fresh_slice("nursery")` in `scripts/game/world_actions.gd` (starter board with Moonflower generator and outbound crate, orders starting at `nursery_first_request`); generalise `switch_dimension` to hub ids as `enter_hub`; extend `tests/test_world_state.gd` and `tests/test_world_actions.gd`. Depends on T007, T011, T014.
- [X] T016 Implement `scripts/game/hub_effects.gd` (`HubEffects`): derive from `installed_upgrade_ids` the tray capacity (4 + installed `tray_capacity` slots, maximum 8), generator extra output, and released order chains, per data-model.md "Derived runtime values"; make `NurseryTrayState` take its capacity from the derived value instead of the constant in `scripts/game/nursery_tray_state.gd`; apply extra output deterministically in the generator activation path (`scripts/game/generator_state.gd`, `scripts/game/session.gd`); write `tests/test_hub_effects.gd` proving each effect applies when installed and is absent from a state without the upgrade. Depends on T010, T011, T015.
- [X] T016a Implement director-approved Save Format 5: persist `hubs.pending_introduction_ids` per data-model.md, migrate Format 4 without inventing interaction history, preserve the original commit digest and existing recovery behavior, and test exact fields, invalid queues, migration and reopen. Depends on T014.
- [X] T017 Implement the session contract in `scripts/game/session.gd` exactly as `contracts/hub-session.md`: the read calls (`hub_view`, `area_sheet`, `current_goal`, `goal_list`, `tips`, `pending_introduction`, `tray_capacity`, `waiting_orders`) and the write calls (`enter_hub`, `mark_introduction_seen`; `install_upgrade` also applies effects and releases a waiting order chain inside the same `_perform_action` transaction); write `tests/test_hub_session.gd` for guarantees 1 to 6 of the contract. Depends on T013, T015, T016 and T016a.
- [X] T018 Extend the reachability validator in `scripts/game/progression_reachability.gd` to cover hub goals (every hub's goal chain reachable, no goal gated on an unreachable upgrade) and to count the Nursery order chain in Marks supply; add cases to `tests/test_progression_reachability.gd`; update the `NOTE:` output of `tools/validate_content.gd`. Depends on T013.
- [X] T019 [P] Add a hub-art check to `tools/validate_content.gd`: every `hub_piece` and `hub_backdrop` entry at `approved` or later has an existing PNG, alpha, a transparent border for pieces, and fits the size budget in research.md R12; entries below `approved` are skipped. Depends on T005.
- [X] T020 Checkpoint: run the full suite, `tools/validate_content.gd` and `tools/cross_process_reopen.gd` (3 trials); the old Nursery screen still works unchanged and all baseline tests pass; record counts in `docs/PRODUCTION_CHANGELOG.md`. Depends on T013 to T019. The unchanged legacy Nursery view passed its six standalone tests; it is no longer the default shell screen.

**Checkpoint**: foundation ready; UI and content work can begin. T014 changes the save format; do not run the game against your real save until T014 and its migration tests pass.

---

## Phase 3: User Story 1 - See the Nursery come back to life (P1) MVP part 1

**Goal**: the Nursery is one open scene whose areas visibly change when upgrades are installed by tapping them; placeholders stand in for unapproved art.

**Independent Test**: new game, earn the first upgrade's Marks (test helper), tap the area, install; the area's state changes from neglected to restored in the scene and nothing else changes; reopening shows the same state.

### Tests for US1

- [ ] T021 [P] [US1] Write `tests/test_hub_view.gd`: every area of the Nursery hub renders at its anchor; neglected pieces show labelled placeholders when art is unapproved; an installed upgrade changes exactly its area; no unapproved texture is ever loaded (FR-005); the install celebration appears once (FR-006). Include a before/after visual-state matrix for every authored upgrade, asserting only the assigned area changes and that a reviewer can identify it in under 5 seconds (SC-001).
- [X] T022 [P] [US1] Write `tests/test_area_sheet.gd`: tapping an area shows cost, requirement text and effect text from `session.area_sheet`; confirming installs through the session; an unaffordable or locked upgrade shows exactly its missing Marks or prerequisite.

### Content and implementation for US1

- [X] T023 [US1] Author the Nursery hub in `data/hubs.json`: six areas (courtyard, greenhouse, reception, gateway room, seed storage, research loft) with non-overlapping anchors on the 720 x 1280 stage, a `board_icon_rect` in the bottom-right quadrant, piece ids for `neglected`, `restored` and `upgraded` per research.md R6, and no residents yet. Satisfies data-model.md `Hub.areas` and `Area.pieces`.
- [X] T024 [US1] Re-home the existing upgrades in `data/nursery_upgrades.json` to the Nursery areas with `hub_id`, `area_id`, `feature_id`, `feature_level`, `piece_state_id` and `effect_text` per research.md R6; add the first-release gateway upgrade `mend_the_gateway` (unlocks `verdant_hollow` through an `unlock_gateway` effect, requires `completed_order` of `nursery_first_request`); keep every existing id, Marks cost and the `advance_stage` effect; the two later upgrades (second gate, conservatory) stay legacy records. Satisfies data-model.md `Upgrade.feature_level` and `Upgrade.piece_state_id`.
- [X] T025 [US1] Add `ItemArt.hub_piece_texture(hub_id, area_id, state_id)` and `ItemArt.hub_backdrop_texture(hub_id)` to `scripts/ui/item_art.gd`: manifest-first, approved-only, null when missing, with explicit release on hub exit (budget in research.md R12); extend `tests/test_item_art_manifest.gd`.
- [ ] T026 [US1] Implement `scripts/ui/hub_view.gd` (`HubView`): backdrop, areas at anchors with state pieces or placeholders, tap targets of at least 96 px, `area_requested` signal, install celebration highlight; verify the complete layout at 360 x 640 so every area, the goals view, board icon, resident tap and confirmation sheet is reachable without overlap or covered scene detail (SC-010); replace `scripts/ui/nursery_view.gd` and delete the separate upgrade list page. Satisfies FR-001 to FR-006 and FR-002 (no upgrade list).
- [X] T027 [US1] Implement `scripts/ui/area_sheet.gd` (`AreaSheet`): cost, requirements, effect text, confirm and cancel; the only write it makes is `session.install_upgrade`.
- [ ] T028 [US1] Wire `HubView` into `scripts/ui/game_shell.gd` as the HUB screen in place of the Nursery screen, keeping the existing BOARD, dimension-selection and dialogue screens working; update `tests/test_game_shell.gd` and replace `tests/test_nursery_view.gd`, `tests/test_input_parity.gd` and `tests/test_dialogue_view.gd` expectations that referenced the old screen.
- [ ] T029 [US1] Make `tools/capture_screens.gd` capture the hub in four states (new game, first upgrade installed, three installed, all first-release installed) at 360 x 640 and 720 x 1280 for director review, and capture every upgrade's before/after pair for the SC-001 visual-state matrix; document the output folder in `docs/PRODUCTION_CHANGELOG.md`.

### Art for US1 (parallel with T021 to T029; only anchors from T023 are needed)

- [ ] T030 [P] [US1] Prepare the style batch `art/pending-approval/018-nursery-hub-style/`: the Nursery hub backdrop (one request, open ground with clear pads for six areas, no baked area content) and one test piece (courtyard neglected) generated with the approved Lanternshroom sheet as the only reference; contact sheet, `asset-manifest.json`, `ART_REVIEW.md` (state honestly that the agent cannot view images), anchor-fit preview composed by program.
- [ ] T031 [US1] **APPROVAL G1** (director): hub visual style and the Nursery backdrop. Record approval or the requested changes in `art/pending-approval/018-nursery-hub-style/ART_REVIEW.md`. Depends on T030.
- [ ] T032 [US1] Prepare `art/pending-approval/019-nursery-pieces-first/`: exactly four pieces (courtyard restored, courtyard upgraded, greenhouse neglected, greenhouse restored), one request each, transparent. Depends on T031.
- [ ] T033 [US1] **APPROVAL G2** (director): the four first pieces. Depends on T032.
- [ ] T034 [US1] Prepare `art/pending-approval/020-nursery-pieces-rest/`: every remaining Nursery piece in the T023 list, one request each, with contact sheet and manifest. Depends on T033.
- [ ] T035 [US1] **APPROVAL G3** (director): the full Nursery set. Depends on T034.
- [ ] T036 [US1] After each approval, promote only the approved assets to `assets/sprites/hubs/nursery/` and `assets/illustrations/hubs/nursery_backdrop.png`, register them as `integrated` in `data/assets.json` with provenance, update `docs/ASSET_REGISTER.md`, run `tools/validate_content.gd` (T019 checks) and the suite. Never overwrite approved art. Depends on T031, T033, T035.

**Checkpoint**: US1 is demonstrable with placeholders (T028) and with art after T036.

---

## Phase 4: User Story 2 - Reach the board from the hub with one tap (P1) MVP part 2

**Goal**: the game opens to the hub; a bottom-right icon opens that hub's board; one tap returns; a new game starts in the Nursery with its own board and first order.

**Independent Test**: new game to hub, one tap to the board, merge once, one tap back; board state unchanged by the trip; reopening opens the hub.

### Tests for US2

- [ ] T037 [P] [US2] Write `tests/test_hub_navigation.gd`: the board icon is at `board_icon_rect`, at least 96 x 96, bottom-right quadrant; hub to board and back is one tap each way; the hub is the screen after launch and after reopening (FR-010); the board icon shows a ready badge when the active order's items are on the board (FR-009); a tap while a save is in flight or a scene is open is declined with a message and never duplicated.
- [ ] T038 [P] [US2] Write `tests/test_new_game_flow.gd`: a new game starts in the `nursery` hub with only `nursery` unlocked, a starter board with generator and crate, and the active order `nursery_first_request`; completing it pays 4 bronze Marks exactly once.

### Implementation for US2

- [X] T039 [US2] Author the Nursery order chain in `data/orders.json` (`nursery_first_request` requested by `hortense_mossop`, delivery `dimension_board`, Moonflower bloom x1, 4 bronze Marks, then a second and third request with the same rewards pattern as the Verdant chain but distinct ids) with `dimension_id` `nursery`; keep every existing Verdant order unchanged. Marks amounts remain placeholders. Satisfies data-model.md `Order.requires_upgrade_id` (not used here).
- [X] T040 [US2] Start a new game in the `nursery` hub: change the default hub in `scripts/game/world_state.gd` and `scripts/game/session.gd` (`DEFAULT_DIMENSION_ID` becomes the hub default), so new saves begin with only `nursery` unlocked; confirm migrated saves keep Verdant unlocked (T014).
- [ ] T041 [US2] Add the board icon to `HubView` (bottom-right, sprite from the approved outbound-crate and generator art, ready badge) and a return-to-hub control in `scripts/ui/board_view.gd` replacing the Nursery button; route HUB, BOARD and TRAVEL screens in `scripts/ui/game_shell.gd`; update `tests/test_board_view.gd` and `tests/test_game_shell.gd`.
- [ ] T042 [US2] Preserve board feel: confirm response-time and text-size tools still pass for the board opened from the hub (`tools/measure_response.gd`, `tools/measure_text.gd` in a real window) and record the results in `specs/005-living-nurseries/quickstart.md` under a "Measured" heading.
- [ ] T043 [US2] Update `tools/cross_process_reopen.gd` for the hub flow (play the opening, install the first upgrade by tapping its area, play the Nursery board, return to the hub, reopen) and run 10 trials; record the result. Ten headless, signal-driven trials passed with recovery selection; real input and the planned opening remain unverified.

**Checkpoint (milestone M1)**: US1 + US2 give a first playable hub with placeholders. **STOP and review with the director** (T029 screenshots plus a playthrough) before continuing.

---

## Phase 5: User Story 3 - Interact with restored features that matter (P2)

**Goal**: restored features are tappable, explain themselves, and apply one of the three first-release effects while installed.

**Independent Test**: install one feature level; see its named effect change play; use a save from before the install and see the effect absent.

### Tests for US3

- [ ] T044 [P] [US3] Extend `tests/test_hub_effects.gd` with end-to-end cases through `GameSession`: generator extra output on a real board (with an empty cell and with none), tray capacity boundaries of 4, 6, and 8 across a save and reload (including `tray_capacity.slots` 1 and 4 and total-capacity capping), a waiting order chain released by the install in the same transaction and never twice, and a failed save changing nothing.
- [ ] T045 [P] [US3] Extend `tests/test_area_sheet.gd` so a restored feature shows its named effect and next level (cost and effect text) and a maxed feature shows no install action.

### Implementation for US3

- [ ] T046 [US3] Author the first-release effects in `data/nursery_upgrades.json` using the `effects` field: greenhouse level 1 and 2 (`generator_extra_output` for `moonflower_generator`, extra 1), seed storage level 1 and 2 (`tray_capacity` slots 2 each), reception level 1 and 2 (`unlock_orders` with exactly one explicit order chain per upgrade); Marks costs stay placeholders; each upgrade has `effect_text` in plain words.
- [ ] T047 [US3] Add gated reception orders to `data/orders.json` (`requires_upgrade_id` naming the reception upgrades, each reception upgrade mapping to exactly one explicit order chain, requested by hub residents already defined in characters) so a chain waits until the player installs the upgrade; add cases to `tests/test_order_catalog.gd`.
- [ ] T048 [US3] Show effects in the UI: `AreaSheet` effect and next-level text, a small feature chip on restored areas in `HubView`, tray size shown from `session.tray_capacity()` in `scripts/ui/board_view.gd` and the tray panel, and a "waiting for the reception desk" line when a chain waits.
- [ ] T049 [US3] Make the restored gateway open travel: tapping the gateway area opens the dimension selection screen (`scripts/ui/dimension_view.gd`) once `mend_the_gateway` is installed; before that, tapping shows its requirement.
- [ ] T050 [US3] Re-run `tools/validate_content.gd` and the reachability report; update `docs/bible/nursery-progression.md` so the first-release upgrade list, effects and the placeholder Marks costs match the data.

**Checkpoint**: three effects are visible and testable without any approved art.

---

## Phase 6: User Story 4 - Always know the next goal (P2)

**Goal**: a goals book in the hub shows the current goal, progress and reward, points at the next area, and one-time introductions replace the long opening.

**Independent Test**: a new player with no instructions states the current goal, what Marks are for, and what the board icon does.

### Tests for US4

- [ ] T051 [P] [US4] Write `tests/test_goals_book.gd`: current goal, requirement progress, reward text, next area highlight, goal list with done flags, completing a goal offers its scene exactly once (FR-018), and an empty list after the last goal.
- [ ] T052 [P] [US4] Extend `tests/test_introductions.gd`: each introduction plays once and is recorded in `hubs.seen_introduction_ids`, appears under Tips in first-seen order, and survives save and reload; no card appears while a scene is open.
- [ ] T053 [P] [US4] Write `tests/test_opening_flow.gd`: a new game plays exactly two scenes (`nursery_opening_01`, `nursery_arrival_02`) and then the hub is interactive with the first area highlighted (SC-003).

### Implementation for US4

- [ ] T054 [US4] Author `data/goals.json` for the Nursery hub: about 8 ordered goals in plain language (fulfill the first order, clear the courtyard, mend the gateway, travel to Verdant Hollow, and so on) with `highlight_area_id`, `reward_text` and `offer_scene_id` where a scene applies. Satisfies data-model.md `Goal.order` and `Goal.title`.
- [ ] T055 [US4] Author `data/introductions.json`: seven introductions, one per trigger in the data-model, each at most 160 characters, explaining Marks, orders, the generator, the crate, the tray and installing an upgrade in plain words. Satisfies data-model.md `Introduction.trigger` and `Introduction.text`.
- [ ] T056 [US4] Implement `scripts/ui/goals_book.gd` (current goal, list, Tips) and `scripts/ui/introduction_card.gd` (single Got it button); show the goals book from a book icon in the hub; fire introductions from the session's `pending_introduction()` through `scripts/ui/game_shell.gd`.
- [ ] T057 [US4] Shorten the opening in `data/stories.json`: `nursery_arrival_02` becomes the Wick greeting that states the first goal and its `next_scene_id` becomes `null`; move the tutorial text of `nursery_first_visitor_03`, `nursery_first_journey_04`, `nursery_first_discovery_05` and `nursery_order_06` into goal descriptions and introductions or trim each to one or two lines; keep scene ids, speakers and canon, and keep `nursery_opening_01` at three lines (an input-parity test depends on it); update `tests/test_session_progression.gd`, `tests/test_game_shell.gd` and `tests/test_dialogue_view.gd` for the new chain.
- [ ] T058 [US4] Remove the automatic nursery tutorial text that duplicates the new introductions from `scripts/ui/game_shell.gd` and make `docs/bible/scenes-opening.md` and `docs/bible/chapters.md` match the new scene order.

**Checkpoint**: the first-hour flow is clear without reading a long intro. Director playthrough (T078) is part of the polish phase.

---

## Phase 7: User Story 5 - Every dimension has its own hub (P2)

**Goal**: Verdant Hollow becomes a complete hub reached through the gateway; the other four dimensions use marked placeholder hubs; hubs are independent.

**Independent Test**: unlock Verdant Hollow, travel there, complete its first goal, see one area restored; return to the Nursery and see nothing changed there.

### Tests for US5

- [ ] T059 [P] [US5] Write `tests/test_hub_independence.gd`: installing in one hub never changes another hub's board, generator, orders, goals or areas across a save and reload (FR-023); entering a hub twice keeps its board; a locked hub returns its requirement text; the five non-Verdant dimensions open placeholder hubs without error (FR-025).
- [ ] T060 [P] [US5] Extend `tests/test_dimension_exclusivity.gd` so a hub's board still accepts only its native items and the crate, including the Nursery board (Moonflower, crate) and Verdant Hollow.

### Implementation for US5

- [ ] T061 [US5] Author the Verdant Hollow hub in `data/hubs.json` (four areas such as council hall, lantern grove, hedge market, waygate, with anchors, a bottom-right `board_icon_rect` and piece ids) satisfying data-model.md `Hub.areas` and `Area.anchor_rect`.
- [ ] T062 [US5] Add Verdant Hollow upgrades to `data/nursery_upgrades.json` (level 1 per area, `hub_id` `verdant_hollow`, Marks costs placeholder, `effect_text`), Verdant goals to `data/goals.json`, and Verdant-hub introductions only if a new mechanic appears; keep exclusivity (feature 004) valid.
- [ ] T063 [US5] Make `HubView` data-driven for any hub id and route `scripts/ui/dimension_view.gd` choices through `session.enter_hub`; for dimensions without a hub record show the labelled placeholder text, retain the travel control and board icon, and provide no areas, residents or restoration targets; update `tests/test_dimension_view.gd`.
- [ ] T064 [US5] Re-run the reachability validator and update the known-unreachable `NOTE:` list in `tools/validate_content.gd` and `docs/bible/nursery-progression.md`; the four later dimensions remain intentionally unreachable.
- [ ] T065 [P] [US5] Prepare `art/pending-approval/021-verdant-hub-set/`: the Verdant Hollow hub backdrop and the piece set from T061, one request each, using the approved Verdant Hollow background and the Lanternshroom sheet as style references (separately, never as stacked references); contact sheet, manifest, review notes. Depends on T061.
- [ ] T066 [US5] **APPROVAL G4** (director): Verdant Hollow hub identity and its set. Depends on T065.
- [ ] T067 [US5] Promote the approved Verdant assets to `assets/sprites/hubs/verdant_hollow/` and `assets/illustrations/hubs/verdant_hollow_backdrop.png`, register them in `data/assets.json` and `docs/ASSET_REGISTER.md`, run `tools/validate_content.gd` and the suite. Depends on T066.

**Checkpoint (milestone M2)**: two complete hubs with approved art, independent saves.

---

## Phase 8: User Story 6 - The story happens in the hubs (P3)

**Goal**: residents stand in the hub where they belong; tapping one starts their scene; chapters are gated by restoration.

**Independent Test**: restore the area tied to a chapter; the chapter's character appears in the hub and speaks a skippable scene; the board is two taps away afterwards.

### Tests for US6

- [ ] T068 [P] [US6] Write `tests/test_hub_residents.gd`: a resident appears only when `visible_when` holds, tapping offers exactly their next unlocked scene, a completed scene removes the offer, a scene returns the player to the hub with the next goal visible (FR-027), and chapter prerequisites use restored areas or completed goals (FR-028).

### Implementation for US6

- [ ] T069 [US6] Add residents to `data/hubs.json` for the Nursery and Verdant Hollow (Wick, Hortense, Burdock, Fitch, Junie and others per `data/characters.json`), each with `area_id`, `anchor`, `visible_when` and `scene_id`; satisfies data-model.md `Resident.visible_when` and `Resident.scene_id`.
- [ ] T070 [US6] Render residents in `scripts/ui/hub_view.gd` with approved portraits or sprites (`ItemArt.portrait_texture`), a name chip fallback, and a tap that calls `session.begin_scene`; re-use `scripts/ui/dialogue_view.gd` unchanged.
- [ ] T071 [US6] Gate story chapters by restoration in `data/stories.json` chapter `prerequisites` (installed upgrades and completed goals) and confirm `docs/bible/chapters.md` and `docs/bible/cross-references.md` agree; add skip for already-seen scenes in `scripts/ui/dialogue_view.gd` with a test in `tests/test_dialogue_view.gd`.
- [ ] T072 [US6] Stage generated resident sprites only if a full-body piece is missing for a resident (Wick's full-body sprite already exists): prepare `art/pending-approval/022-hub-residents/` with one request per missing resident, contact sheet and manifest, then **APPROVAL** (director) before any integration.

---

## Phase 9: Polish and Cross-Cutting

- [ ] T073 [P] Update `docs/CREATIVE_BIBLE.md`, `docs/bible/nursery.md`, `docs/bible/nursery-progression.md` and the Verdant Hollow dimension doc with the hub layout, areas, features, goals and effects exactly as authored.
- [ ] T074 [P] Update `docs/ASSET_REGISTER.md` and `docs/PRODUCTION_STATUS.md` (hub art status per gate, rights `unreviewed`, honest note that no agent viewed the generated images).
- [ ] T075 Migration verification: test four named format-3 fixtures (fresh, mid-play, nearly-full tray, completed Verdant) against exact canonical Format-4 payloads, then copy the backed-up live save from `%APPDATA%\Godot\app_userdata\Whimsywild\_backup_save_2026-12-15` to a temp folder and load it through Save Format 4 without touching the original (hash before and after); confirm every existing value, the Verdant board, Marks, story and upgrades survive and exactly the Nursery slice plus `hubs` section are added; record the result. Never run against the live profile. Depends on T014.
- [ ] T076 Re-run `tools/cross_process_reopen.gd` for 10 trials after all stories and record the count; run the response-time and text-size tools again for the hub and board.
- [ ] T077 Android readiness: write `docs/ASSET_PIPELINE.md` section "Hub texture budget" from research.md R12, compute decoded sizes of all approved hub textures with a tool, and list the device test steps; do not claim Android completion until a device or emulator run records memory and frame time.
- [ ] T078 Ten-person onboarding playtest: recruit 10 representative first-time testers, give no instruction beyond the opening and UI, clear or isolate each test profile (back up personal data), and record for each tester the time, whether the goal was stated correctly, whether Marks were explained correctly, whether the bottom-right board icon was explained correctly, and every confusion in `docs/PRODUCTION_CHANGELOG.md`; mark SC-002 passing only if at least 8 of 10 meet all three understanding checks within 10 minutes.
- [ ] T079 Run `/speckit-analyze` on 005 and resolve findings before declaring any milestone complete; run the full quickstart from `specs/005-living-nurseries/quickstart.md` and report only what was actually executed.
- [ ] T080 Rights review for new generated hub art stays open (project task T131 of feature 004); list every new asset as `license_status: unreviewed` and state that this blocks any release claim.

---

## Dependencies and Execution Order

### Phase dependencies

- **Setup (1)** has no dependencies.
- **Foundational (2)** depends on Setup and **blocks every story**.
- **US1 (3)** depends on Foundational. **US2 (4)** depends on US1 (shares `HubView` and the shell). **M1 review** follows US2.
- **US3 (5)**, **US4 (6)** and **US5 (7)** depend on US2; US3 and US4 can run in parallel. US5 needs the US1 piece pipeline (T025, T026) but not US3 or US4.
- **US6 (8)** depends on US5 (Verdant residents) and on US4 (scene trimming).
- **Polish (9)** depends on the stories being delivered.

### Critical path

T001 → T005 to T013 → T014 → T015 → T016 → T016a → T017 → T020 → T023 to T028 → T039 to T041 → **M1** → T046 to T049 → T054 to T058 → T061 to T067 → **M2**.

### Parallel opportunities

- Setup T002 to T004 together. Foundational T005 to T012 together (different files). T019 parallel to T014 to T018.
- Art batches T030, T032, T034 and T065 run in parallel with code once anchors (T023, T061) exist; only the approval gates are sequential.
- Test tasks T021 and T022, T037 and T038, T044 and T045, T051 to T053, T059 and T060 run together within their story.
- US3 and US4 run in parallel after M1.

### Approval checkpoints (director)

G1 hub style and Nursery backdrop (T031) · G2 four first pieces (T033) · G3 full Nursery set (T035) · G4 Verdant Hollow identity and set (T066) · resident art (T072) · M1 playthrough review · rights review blocks release (T080). Agents never mark artwork approved and never integrate pending art.

### High-risk dependencies

1. **T014 Save Format 4**: a migration bug can corrupt a real save. Mitigation: T075, backup, tests with real-shaped fixtures, never run the game on the live save until migration tests pass.
2. **T016 derived tray capacity** versus the save validator and **T017 order-gating transaction**.
3. **Generated-piece consistency** across about 27 requests with one reference only; unviewable by the agent, so director review of composed screenshots is the real check.
4. **T028 and T041**: roughly 960 existing tests and the cross-process tool assume today's shell; update them in the same tasks, never leave the suite red.

### Milestones

- **First playable content milestone (M1)**: after T043. A new game opens to the Nursery hub with placeholders, one-tap board, first order, first install visibly changing an area, three effects not yet required.
- **Complete content milestone (M2)**: after T067 and T071. Two hubs with approved art, goals, effects, introductions and residents.
- **Release-candidate check (M3)**: after Polish with Android still reported as not run unless it actually ran.

## Implementation Strategy

**MVP first**: Setup, Foundational, US1 and US2 (to M1), then stop for the director's review. Each later story ships independently and keeps the build green: US3 (effects) and US4 (guidance) next, then US5 (Verdant hub and art), then US6 (residents). At every checkpoint run the full suite, `tools/validate_content.gd` and a reopen trial, and keep the game playable.

## Notes

- Task counts: 80 tasks. Phase 1: 4. Phase 2: 16. US1: 16. US2: 7. US3: 7. US4: 8. US5: 9. US6: 5. Polish: 8.
- Do not commit unless the director asks; include the Co-authored-by trailer when committing.
- Mark a task `[X]` only after verification.
