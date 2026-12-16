---

description: "Executable tasks for the Core Merge Gameplay Experience"
---

# Tasks: Core Merge Gameplay Experience

**Input**: Design documents from `/specs/003-core-merge-gameplay/`

**Prerequisites**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md), [data-model.md](data-model.md), [contracts/](contracts/), [quickstart.md](quickstart.md)

**Tests**: The specification requires automated coverage for merge, movement, capacity, generator, order, currency, save/load, touch/mouse parity, and layout behavior.

**Organization**: Tasks are grouped by user story so each increment can be implemented and verified independently.

**Status (2026-12-16)**: 73 of 73 tasks are complete. T071 was completed by the director's first-launch playthrough (elapsed time not recorded). The headless runner reported 240 passed and 0 failed across 21 suites at the feature's close; the current project suite is larger (see the production changelog). Evidence and its limits are in [quickstart.md](quickstart.md); Android remains an open gate (T066).

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Prepare implementation inputs without changing gameplay behavior.

- [X] T001 Review existing Moonflower board, session, snapshot, and UI contracts in `scripts/game/`, `scripts/persistence/`, `scripts/ui/`, `data/`, and `tests/`
- [X] T002 Create `data/generators.json` and `data/orders.json` with placeholder/test data documented in `specs/003-core-merge-gameplay/research.md`
- [X] T003 [P] Add feature implementation references to `specs/003-core-merge-gameplay/quickstart.md` if the runnable commands or validation steps change

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core state and save structures that all user stories require.

**⚠️ CRITICAL**: No user-story implementation begins until this phase is complete.

- [X] T004 Add reusable generator catalog parsing and validation in `scripts/game/generator_catalog.gd` for `Generator Definition.id`, `display_name`, `level`, `output_item_id`, `activation_cost`, and `cooldown_seconds` constraints in [data-model.md](data-model.md)
- [X] T005 [P] Add reusable order catalog parsing and validation in `scripts/game/order_catalog.gd` for `Order Definition.id`, `requester_role`, `required_items`, `reward_currency_id`, `reward_amount`, and `replacement_order_id` constraints in [data-model.md](data-model.md)
- [X] T006 [P] Add `scripts/game/economy_state.gd` with exact validation of `Economy State.balances`, including known currency keys and nonnegative integer values from [data-model.md](data-model.md)
- [X] T007 [P] Add `scripts/game/generator_state.gd` with validation of `Generator State.generator_id`, `level`, `remaining_cooldown_seconds`, and `active` from [data-model.md](data-model.md)
- [X] T008 [P] Add `scripts/game/order_state.gd` with validation of `Order State.active_order_id` and `completed_order_ids` from [data-model.md](data-model.md)
- [X] T009 Extend `scripts/persistence/save_snapshot.gd` to represent format 2 and preserve exact `Save Snapshot Format 2` fields plus SHA-256 integrity from [data-model.md](data-model.md)
- [X] T010 Implement explicit format 1 migration in `scripts/persistence/save_snapshot.gd` for [data-model.md](data-model.md) `Format 1 Migration`, placing the in-board generator at the first empty cell and rejecting a full-board migration without overwriting existing items
- [X] T011 Update `scripts/game/session.gd` to own staged generator, order, and economy state while retaining the existing bounded ordered-save queue
- [X] T012 Update `scripts/persistence/save_store.gd` only as needed to validate migrated snapshots and preserve existing candidate/recovery behavior
- [X] T013 [P] Add `tests/test_data_models.gd` for generator, order, economy, and format migration validation constraints
- [X] T014 [P] Update `tests/test_save_snapshot.gd` with format 1 migration and format 2 exact-field, integrity, unknown-field, and invalid-state cases
- [X] T015 [P] Update `tests/test_session_recovery.gd` to verify staged state is not committed before snapshot construction/confirmation

**Checkpoint**: Data, migration, staged state, queue, and recovery foundations are complete.

---

## Phase 3: User Story 1 - Produce and Merge Moonflowers (Priority: P1) 🎯 MVP

**Goal**: Keep the existing seed/sprout/bloom loop responsive and fully verified as a standalone merge slice.

**Independent Test**: Generate four seeds, merge seeds into sprouts, merge sprouts into a bloom, reject mismatches and terminal pairs, and verify movement/discard behavior without orders or economy UI.

### Tests for User Story 1

- [X] T016 [P] [US1] Extend `tests/test_board_rules.gd` with source-equals-target cancellation and invalid target cases
- [X] T017 [P] [US1] Extend `tests/test_board_rules.gd` with full-board seed generation that performs no mutation or cost
- [X] T018 [P] [US1] Extend `tests/test_board_rules.gd` with 100 valid merge cases and 100 invalid-mismatch/terminal cases plus exact source/target mutations
- [X] T019 [P] [US1] Extend `tests/test_board_state.gd` with duplicate, out-of-range, unknown-item, and maximum-size board states
- [X] T020 [P] [US1] Extend `tests/test_input_parity.gd` with mouse/touch equivalence for move, valid merge, invalid merge, and cancellation

### Implementation for User Story 1

- [X] T021 [P] [US1] Refactor `scripts/game/item_catalog.gd` for reusable `Item Definition.id`, `display_name`, `tier`, and `next_id` validation from [data-model.md](data-model.md)
- [X] T022 [US1] Harden `scripts/game/board_rules.gd` for atomic movement, merge, discard, and full-board outcomes using `Board State.width`, `height`, and `cells` constraints from [data-model.md](data-model.md)
- [X] T023 [US1] Extend `scripts/game/session.gd` to stage and save Moonflower board/progression actions through format 2 snapshots while preserving `Player Progress.milestone_completion` and `badge_awarded` from [data-model.md](data-model.md)
- [X] T024 [US1] Update `scripts/ui/board_view.gd` to report distinct generation, move, merge, rejection, cancellation, and board-full feedback
- [X] T025 [US1] Update `scripts/ui/board_input.gd` only if focus loss or touch cancellation leaves transient drag state (no such defect found; the file gained tap-to-activate for the in-board generator instead)
- [X] T026 [US1] Run the focused US1 tests and confirm no board mutation occurs for rejected actions

**Checkpoint**: US1 independently provides generation, movement, merging, discard, and full-board behavior.

---

## Phase 4: User Story 3 - Operate an Interactive Generator (Priority: P1)

**Goal**: Make the persistent Moonflower generator data-driven, configurable, and saveable without waiting or monetization.

**Independent Test**: Activate the generator with valid and full board states, verify exactly one seed/output per accepted activation, and restore generator state after reopen.

### Tests for User Story 3

- [X] T027 [P] [US3] Add `tests/test_generator_state.gd` covering in-board movement/activation, full board, zero cost, cooldown state, invalid generator ID, and duplicate activation delivery
- [X] T028 [P] [US3] Add generator activation cases to `tests/test_save_snapshot.gd` for `Generator State` and format 2 integrity
- [X] T029 [P] [US3] Add `tests/test_session_recovery.gd` cases for failed/retried generator snapshots and producer state restoration

### Implementation for User Story 3

- [X] T030 [P] [US3] Load `data/generators.json` in `scripts/game/generator_catalog.gd` with original in-board `moonflower_generator` outputting `moonflower_seed`
- [X] T031 [US3] Implement `GeneratorState.activate()` per `contracts/gameplay-contracts.md` using `Generator State.remaining_cooldown_seconds` and optional activation cost from [data-model.md](data-model.md)
- [X] T032 [US3] Integrate accepted generator activation into `scripts/game/session.gd` while preserving queue capacity and staged snapshot behavior
- [X] T033 [US3] Update `scripts/ui/board_view.gd` to keep the generator enabled only in ready state and distinguish produced, board-full, pending, and save-failed feedback
- [X] T034 [US3] Persist `Generator State.generator_id`, `level`, `remaining_cooldown_seconds`, and `active` in [data-model.md](data-model.md) snapshots and restore it through `scripts/game/session.gd`
- [X] T035 [US3] Run focused generator/session tests and verify activation cannot mutate live state on save failure

**Checkpoint**: US3 independently provides a persistent, tested, data-driven free generator.

---

## Phase 5: User Story 2 - Fulfill an Order and Earn Progress (Priority: P1)

**Goal**: Give merges a purpose through one visible bloom order and exactly one atomic soft-currency reward.

**Independent Test**: Obtain a bloom, verify missing and sufficient states, fulfill once, verify exact item removal and 4-mark reward, repeat fulfillment, and reopen restored order/economy state.

### Tests for User Story 2

- [X] T036 [P] [US2] Add `tests/test_economy_state.gd` for positive, zero, negative, unknown-currency, integer, and grant-application cases constrained by [data-model.md](data-model.md) `Economy State.balances`
- [X] T037 [P] [US2] Add `tests/test_order_fulfillment.gd` for exact bloom quantity, missing items, already-completed order, unknown order, and atomic rollback
- [X] T038 [P] [US2] Add `tests/test_order_fulfillment.gd` for 100 repeated/duplicate fulfillment attempts that grant exactly one reward and remove items exactly once
- [X] T039 [P] [US2] Add order/economy round-trip cases to `tests/test_save_snapshot.gd`

### Implementation for User Story 2

- [X] T040 [P] [US2] Load `data/orders.json` in `scripts/game/order_catalog.gd` with `Order Definition.id`, `requester_role`, `required_items`, `reward_currency_id`, `reward_amount`, and `replacement_order_id` fields from [data-model.md](data-model.md)
- [X] T041 [P] [US2] Implement `EconomyState` balance and grant validation for `Economy State.balances`
- [X] T042 [US2] Implement `OrderState.fulfill()` so `Order State.active_order_id`, `completed_order_ids`, `required_items`, and reward fields are staged atomically from [data-model.md](data-model.md)
- [X] T043 [US2] Implement exact board item removal and replacement order state in `scripts/game/order_state.gd`
- [X] T044 [US2] Add `GameSession.fulfill_order(order_id, confirmed)` to `scripts/game/session.gd` with save-ready, capacity, and duplicate checks
- [X] T045 [US2] Update `scripts/ui/board_view.gd` with order name/request quantity/reward display, fulfillment control, and pending-versus-confirmed soft-currency balance
- [X] T046 [US2] Show fulfilled, missing-item, already-complete, and save-failed feedback through existing UI status and feedback components
- [X] T047 [US2] Run focused order/economy/session tests and verify no partial board or balance mutation

**Checkpoint**: US2 independently proves visible order fulfillment and exact once-only reward behavior.

---

## Phase 6: User Story 4 - Resume the Complete Gameplay State (Priority: P1)

**Goal**: Restore board, generator, order, currency, and progression together with conservative recovery and format migration.

**Independent Test**: Perform all gameplay actions, close/reopen, and compare every format 2 state; inject format 1, corrupt, ambiguous, failed-write, and preservation-failure cases.

### Tests for User Story 4

- [X] T048 [P] [US4] Extend `tests/test_save_snapshot.gd` with format 2 generator/order/economy round trips and format 1 migration
- [X] T049 [P] [US4] Extend `tests/test_save_recovery.gd` with corrupt/incompatible snapshot, unknown item, missing field, and ambiguity cases
- [X] T050 [P] [US4] Extend `tests/test_session_recovery.gd` with complete gameplay-state reopen, save failure, retry, candidate selection, and fresh-start preservation
- [X] T051 [P] [US4] Add cross-process reopen coverage to `tests/test_persistent_board.gd` for board, generator, order, economy, milestones, and badge (in-process scene reopen is in the suite; true two-process coverage is `tools/cross_process_reopen.gd`)

### Implementation for User Story 4

- [X] T052 [US4] Finalize format 2 validation and format 1 migration in `scripts/persistence/save_snapshot.gd` for every `Save Snapshot Format 2` field and `Format 1 Migration` rule from [data-model.md](data-model.md)
- [X] T053 [US4] Finalize `_apply_snapshot()` in `scripts/game/session.gd` to restore every `Save Snapshot Format 2` state atomically, including `Player Progress.milestone_completion` and `badge_awarded`
- [X] T054 [US4] Update initial-state creation in `scripts/game/session.gd` to include format 2 generator, economy, order, and [data-model.md](data-model.md) `Player Progress` defaults
- [X] T055 [US4] Preserve existing save-store candidate and preservation behavior while migrated snapshots are written or selected
- [X] T056 [US4] Update save status UI in `scripts/ui/board_view.gd` to distinguish pending, confirmed, failed, and not-yet-available progress
- [X] T057 [US4] Run close/reopen and fault-injected persistence tests and document any platform limitation in `specs/003-core-merge-gameplay/quickstart.md`

**Checkpoint**: US4 independently proves exact state restoration and conservative save recovery.

---

## Phase 7: User Story 5 - Operate on Mobile and Windows (Priority: P2)

**Goal**: Keep the complete loop readable and operable through mouse and touch-equivalent input at portrait mobile sizes.

**Independent Test**: Run at 360×640, verify board/order/generator/status visibility and 48×48 targets, then perform mouse and touch-equivalent actions and layout checks.

### Tests for User Story 5

- [X] T058 [P] [US5] Extend `tests/test_portrait_layout.gd` with 360×640 bounds for every essential control, 48×48 target sizes, 14-pixel ordinary text height, 4.5:1 normal contrast, and 3:1 large-text contrast (rendered ink height is measured from real frames by `tools/measure_text.gd`; the test asserts bounds, targets, font floor, and contrast)
- [X] T059 [P] [US5] Extend `tests/test_input_parity.gd` for all order, generator, discard, merge, move, and canceled-drag pointer paths (the order and discard controls are buttons; the pointer paths are generator tap, move, merge, rejected drops, and cancellation)
- [X] T060 [P] [US5] Add rendered-state and target-bound cases to `tests/test_board_view.gd` for pending, confirmed, failed, fulfillment, and rejection labels

### Implementation for User Story 5

- [X] T061 [P] [US5] Add a clearly temporary order/reward panel to `scripts/ui/board_view.gd` without introducing production artwork
- [X] T062 [US5] Extend `scripts/ui/board_layout.gd` to include order and reward regions while preserving existing 48×48 target and 360×640 layout bounds
- [X] T063 [US5] Apply distinct text/shape feedback for merge, rejection, fulfillment, save pending, and save failure in `scripts/ui/board_view.gd`
- [X] T064 [US5] Verify mouse/touch normalized input remains identical through `scripts/ui/board_input.gd`
- [X] T065 [US5] Run 20-attempt timing checks for generation, movement, merge, and rejection on Windows and record first-feedback timing plus the 95%/100 ms result in `specs/003-core-merge-gameplay/quickstart.md`
- [X] T066 [US5] Leave Android export setup and device execution as an explicit gate; do not mark them passed by Windows/headless checks

**Checkpoint**: US5 independently demonstrates portrait readability and mouse/touch parity.

---

## Phase 8: Polish & Cross-Cutting Concerns

**Purpose**: Complete documentation, full-suite validation, and remaining quality gates.

- [X] T067 [P] Update `specs/003-core-merge-gameplay/quickstart.md` with final runnable test commands and actual Windows/Android verification status
- [X] T068 [P] Document temporary placeholder and test economy values in `docs/ASSET_REGISTER.md` or `docs/PRODUCTION_STATUS.md` without integrating artwork
- [X] T069 Run `& $Godot --headless --editor --path (Get-Location).Path --quit` and resolve import/runtime issues
- [X] T070 Run `& $Godot --headless --path (Get-Location).Path --script res://tests/run_tests.gd` and confirm zero GDScript runtime errors
- [X] T071 Run a clean first-launch human smoke test through generation, merge, order, reward, close, and reopen; record whether it completed within 10 minutes without assistance and run the same underlying loop automatically where reproducible (DONE 2026-12-16: the director played a clean first launch and reported it done, with feedback that the story is "a little confusing" and that nursery upgrades show no visual change; the elapsed time and per-step results were not recorded, so SC-001's 10-minute figure is not independently evidenced. The automated loop passes 10/10 cross-process trials)
- [X] T072 [P] Review `specs/003-core-merge-gameplay/spec.md`, `plan.md`, `data-model.md`, and tasks for no excluded systems or production-art integration
- [X] T073 Record remaining Android, audio, rendered-text, and physical-device limitations in `docs/PRODUCTION_STATUS.md`

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies.
- **Foundation (Phase 2)**: Depends on setup and blocks every user story.
- **User Stories (Phase 3+)**: Depend on foundation.
- **US1, US3, US2, US4, and US5**: US1 is the MVP and should complete first; US2 consumes board and economy foundations; US3 adds generator state; US4 validates save integration; US5 follows stable UI behavior.
- **Polish (Phase 8)**: Starts after all intended stories pass.

### User Story Dependencies

- **US1 (P1)**: Independent after foundation.
- **US3 (P1)**: Independent after foundation; integrates with US1 board actions.
- **US2 (P1)**: Independent after foundation; integrates with US1 bloom production and US4 snapshots.
- **US4 (P1)**: Depends on foundation plus US1/US2/US3 state implementations.
- **US5 (P2)**: Integrates only after US1/US2/US3 UI states exist.

## Parallel Opportunities

- T003 and T005-T008 are independent setup/model tasks after T001.
- Tests in a story can be added together before implementation.
- Catalog, state, and economy files can be created in parallel once field constraints are confirmed.
- US1, US2, and US3 implementation can proceed in separate file groups after foundation, but final session/UI integration should be combined and tested.
- US5 layout and input tests can run alongside documentation updates after the core UI exists.

## Implementation Strategy

### MVP First (US1)

1. Complete setup and foundation.
2. Complete US1 merge-board behavior.
3. Stop and run US1 tests.
4. Demonstrate seed generation, movement, merge, discard, and board-full handling.

### Incremental Delivery

1. Add US3 generator state.
2. Add US2 order/economy behavior.
3. Add US4 complete save restoration.
4. Add US5 portrait/mobile validation.
5. Finish full-suite and documentation validation.

## Format Validation

All tasks use the required checkbox, sequential Task ID, optional `[P]` marker, story label in user-story phases, and exact file paths. Setup and polish tasks omit story labels.
