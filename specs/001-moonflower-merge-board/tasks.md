---
description: "Implementation tasks for the first playable Moonflower merge board"
---

# Tasks: Moonflower Merge Board

**Input**: [spec.md](spec.md), [plan.md](plan.md), [data-model.md](data-model.md), [contracts](contracts/slice-contracts.md), [research.md](research.md), and [quickstart.md](quickstart.md).

**Tests**: Required by FR-019 and the constitution. Write each story's focused tests before its implementation and confirm the new cases fail for the intended missing behavior.

**Review gate**: [gameplay-recovery.md](checklists/gameplay-recovery.md) is reviewer-owned and currently unchecked. Generating tasks does not approve it; `/speckit-implement` must handle its checklist gate without changing reviewer-owned markers. Preserve all pending art and the separate approval gate.

## Format and Paths

- `[P]` means the task can run concurrently with other marked tasks at the same stated checkpoint: different files and no dependency on unfinished work in that group.
- `[US1]` through `[US4]` identify the specification's user stories. Paths are relative to the repository root.
- The project and blank scene already exist; do not reinitialize them or introduce paid tools or unnecessary dependencies.

## Phase 1: Setup

**Purpose**: Establish isolated, dependency-free testing without modifying player saves.

- [X] T001 Create the headless `SceneTree` runner in `tests/run_tests.gd` with discoverable test suites, a summary, and a nonzero exit on failure as specified in `specs/001-moonflower-merge-board/quickstart.md`.
- [X] T002 [P] Create isolated test data and injectable storage failure helpers in `tests/support/test_fixtures.gd`; prohibit writes to real player save paths.

---

## Phase 2: Foundational Prerequisites

**Purpose**: Define shared catalog, board, and progress state needed by the story increments.

- [X] T003 [P] Add catalog validation tests for missing, duplicate, cyclic, unknown, and terminal-tier definitions in `tests/test_catalog.gd`.
- [X] T004 [P] Create editable Moonflower tier definitions in `data/moonflower_items.json` using the canonical [data-model.md](data-model.md) fields `Item Definition.id`, `Item Definition.display_name`, `Item Definition.tier`, and `Item Definition.next_id`.
- [X] T005 Implement data-driven catalog loading and validation in `scripts/game/item_catalog.gd` against [data-model.md](data-model.md) fields `Item Definition.id`, `Item Definition.display_name`, `Item Definition.tier`, and `Item Definition.next_id`; surface invalid definitions without silent substitution.
- [X] T006 Implement configurable board state and validation in `scripts/game/board_state.gd` using [data-model.md](data-model.md) fields `Board.width`, `Board.height`, and `Board.cells`, including exclusive occupancy and invalid-configuration reporting.
- [X] T007 Define shared initial and validated milestone state in `scripts/game/progress_state.gd` using [data-model.md](data-model.md) fields `Progress.milestone_completion` and `Progress.badge_awarded`; keep event-triggered progression for US3.

**Checkpoint**: Catalog and shared state can be exercised with fixtures. No production artwork is integrated.

---

## Phase 3: User Story 1 — Grow a Moonflower (P1, MVP)

**Goal**: Provide a portrait, mouse/touch-operable board with generation, movement, merges, discard, and clear feedback.

**Independent Test**: In a fresh temporary session, generate four seeds, merge to two sprouts and one bloom, and verify cells, visual/audio feedback, invalid drops, full-board handling, and confirmed discard. This isolated MVP is not the complete persistent feature.

### Tests for User Story 1

- [X] T008 [P] [US1] Add deterministic generation, movement, valid/invalid merge, terminal-tier, full-board, occupancy, and supported/unsupported board-dimension tests in `tests/test_board_rules.gd`.
- [X] T009 [P] [US1] Add selection, drag cancellation, outside-board release, focus loss, and discard-confirmation contract tests in `tests/test_board_interaction.gd`.

### Implementation for User Story 1

- [X] T010 [P] [US1] Implement row-major generation, movement, pair merging, invalid drops, and confirmed discard in `scripts/game/board_rules.gd` against the board-action contract in `specs/001-moonflower-merge-board/contracts/slice-contracts.md`.
- [X] T011 [P] [US1] Implement distinct non-color-only success/rejection feedback and a locally generated placeholder merge sound in `scripts/ui/merge_feedback.gd`; do not import pending or unlicensed assets.
- [X] T012 [US1] Build the fixed generator, dimension-driven placeholder board with a 5-by-6 default, selection controls, and basic feedback layout in `scenes/main.tscn` using `scripts/ui/board_view.gd`; retain the existing portrait project settings.
- [X] T013 [US1] Normalize mouse/touch actions and drag cancellation in `scripts/ui/board_input.gd`, avoiding duplicate actions from emulated input and connecting them to `scripts/game/board_rules.gd`.
- [X] T014 [US1] Connect full-board messaging, discard confirmation, and merge feedback to the board controls in `scripts/ui/board_view.gd` and `scenes/main.tscn`.

**Checkpoint**: US1 is independently playable with temporary state; persistence and the full feature's completion gates remain outstanding.

---

## Phase 4: User Story 2 — Resume Progress (P1)

**Goal**: Preserve state locally and safely handle save, restore, and recovery failures.

**Independent Test**: With isolated fixtures, persist and restore board/progress states after each action; inject save, commit, backup, and reopen failures and verify the specified retry, quit, preservation, and no-silent-reset behavior.

### Tests for User Story 2

- [X] T015 [P] [US2] Add versioned snapshot round-trip and invalid-data tests in `tests/test_save_snapshot.gd`, covering dimensions, item IDs, cells, milestones, badge, versions, and integrity.
- [X] T016 [P] [US2] Add storage fault and interruption tests in `tests/test_save_recovery.gd`, including identical-looking on-disk states after reported commit success versus failure, the same conservative choice after either outcome, a valid snapshot without a valid commit record, candidates with indeterminate order, choosing each candidate, initial-state saving, preservation before retry and resuming play, preservation failure, prior-valid-data protection, and isolated recovery fixtures.
- [X] T017 [P] [US2] Add session-level tests in `tests/test_session_recovery.gd` for overlapping actions, FIFO persistence, failed-head retry with later snapshots retained, pending indicators, the 32-snapshot limit including an in-flight write, rejection before mutation at saturation with correct saving feedback, pending-save and failure quit warnings, initial-save failure, confirmed fresh start, and blocked mutation after failure.

### Implementation for User Story 2

- [X] T018 [US2] Implement data-only snapshot serialization and validation in `scripts/persistence/save_snapshot.gd` against [data-model.md](data-model.md) fields `Save Snapshot.format_version`, `Save Snapshot.generation`, `Save Snapshot.board`, `Save Snapshot.progress`, and `Save Snapshot.Integrity metadata`, plus `Board.width`, `Board.height`, `Board.cells`, `Progress.milestone_completion`, and `Progress.badge_awarded`.
- [X] T019 [US2] Implement the validated two-slot save and commit protocol, conservative two-candidate detection, explicit error results, exact non-overwriting preservation, and injected I/O boundary in `scripts/persistence/save_store.gd` according to `specs/001-moonflower-merge-board/contracts/slice-contracts.md`; do not assume undocumented atomicity.
- [X] T020 [US2] Coordinate confirmed initial state and immutable action-plus-progress snapshots in a 32-snapshot FIFO including the in-flight write, reserving capacity before mutation, with a single writer in `scripts/game/session.gd` using `scripts/persistence/save_store.gd`; allow actions while capacity remains, retain failed and later snapshots for ordered retry, and distinguish no save from inaccessible or invalid data.
- [X] T021 [US2] Add pending-save and queue-full feedback, a wait-or-quit warning for pending saves, explicit save/load recovery, retry/quit choices, a warning that recent progress may be lost, conservative candidate selection without unsupported age or confirmation claims even after an apparently normal save, and confirmed preserved fresh-start flows in `scripts/ui/recovery_dialogs.gd` and `scenes/main.tscn`.
- [X] T022 [US2] Integrate the existing board controls with the persistent session in `scripts/ui/board_view.gd` and run the isolated save/recovery suites from `tests/run_tests.gd`; retain failure evidence and report any unproven preservation guarantee.

**Checkpoint**: US2 can be verified with constructed board and progress fixtures and the US1 board; failure never silently resets or overwrites saved data.

---

## Phase 5: User Story 3 — Meaningful Goals (P2)

**Goal**: Present three ordered milestones and one persistent completion badge with celebratory feedback.

**Independent Test**: Starting from a fresh isolated session, complete the milestones; repeat actions, wait for save confirmation, reopen, and select that state if prompted to confirm one badge and no duplicate completion.

### Tests for User Story 3

- [X] T023 [P] [US3] Add milestone ordering, once-only completion, badge persistence after discard, and malformed-progress tests in `tests/test_progression.gd`.

### Implementation for User Story 3

- [X] T024 [US3] Implement action-triggered milestone transitions and the final badge in `scripts/game/progression.gd` using [data-model.md](data-model.md) fields `Progress.milestone_completion` and `Progress.badge_awarded`.
- [X] T025 [P] [US3] Implement current-goal, completed-badge, and celebration presentation in `scripts/ui/milestones.gd`, with visible placeholder-only feedback.
- [X] T026 [US3] Integrate milestone transitions with each matching action and its single save snapshot in `scripts/game/session.gd` and `scripts/ui/board_view.gd`.
- [X] T027 [US3] Connect the milestone presentation to `scenes/main.tscn` and verify the once-only progression tests through `tests/run_tests.gd`.

**Checkpoint**: US3 can be exercised using the shared session and constructed actions; its completion state survives the US2 persistence path.

---

## Phase 6: User Story 4 — Portrait Mobile Usability (P2)

**Goal**: Make the complete slice readable and operable in the reference portrait display, with equivalent Windows mouse and Android touch rules.

**Independent Test**: At a measured 360-by-640 logical-pixel portrait reference, inspect the complete board and essential controls, target sizes, text height and contrast; complete the milestone loop by mouse and verify touch-equivalent action behavior.

### Tests for User Story 4

- [X] T028 [P] [US4] Add reference-viewport layout and essential-control bounds checks for every supported board size in `tests/test_portrait_layout.gd`, including the minimum, default, and maximum dimensions.
- [X] T029 [P] [US4] Add normalized mouse/touch and duplicate-emulation event tests in `tests/test_input_parity.gd`.

### Implementation for User Story 4

- [X] T030 [US4] Implement responsive portrait sizing and essential-control layout in `scripts/ui/board_layout.gd` and `scenes/main.tscn`, preserving the 360-by-640 reference requirements in `specs/001-moonflower-merge-board/contracts/slice-contracts.md`.
- [X] T031 [US4] Apply verified touch/mouse parity, target sizing, and cancellation behavior in `scripts/ui/board_input.gd` and `scripts/ui/board_view.gd` without changing board rules.
- [ ] T032 [US4] Measure and document reference-size hit targets for every supported board size, actual text height, contrast, full visibility, scaling, Windows mouse results, and 20 accepted attempts per action for SC-009 using actual storage and available queue capacity in `docs/PRODUCTION_STATUS.md`, using `specs/001-moonflower-merge-board/quickstart.md`. **Partial:** bounds and response tests, 360 × 640 mouse spot checks, and typography fixes are recorded; actual post-change text-height and complete-state measurements remain.

**Checkpoint**: US4's layout and input can be assessed with a populated fixture; the complete slice's usability loop depends on US1–US3.

---

## Phase 7: Polish and Cross-Cutting Validation

**Purpose**: Establish truthful evidence for the complete slice and retain unmet gates.

- [X] T033 Run the Godot editor import and all suites in `tests/run_tests.gd`; record actual commands, test counts, results, and any failures in `docs/PRODUCTION_STATUS.md`.
- [ ] T034 Perform the ten-trial merge, invalid-action, save/reopen, and audible/visible feedback checks in `specs/001-moonflower-merge-board/quickstart.md`; record measured outcomes and unresolved defects in `docs/PRODUCTION_STATUS.md`. **Partial:** all 10 isolated trials passed state, visible-label, and audio-player-start checks; actual audibility remains unverified.
- [ ] T035 Conduct and record the five uncoached first-session playtests, individual completion times, and the 4-of-5 threshold in `docs/PRODUCTION_STATUS.md`; leave the criterion unmet if participants or results are unavailable. **Unmet:** no uncoached participants or completion-time results are available.
- [ ] T036 Validate Android export and offline device/emulator operation, touch, readability, SC-009 response times, and interruption recovery using `specs/001-moonflower-merge-board/quickstart.md`; document tool/device details and mark the gate blocked in `docs/PRODUCTION_STATUS.md` if prerequisites are unavailable. **Blocked:** SDK, Java, and an API 37 AVD are installed, but Godot export templates and a project Android preset are absent; no Android run has been performed.
- [X] T037 Update `specs/001-moonflower-merge-board/quickstart.md` and `docs/PRODUCTION_STATUS.md` with actual run instructions, limitations, and evidence; inspect `art/pending-approval/.gdignore` and production references to ensure unapproved art remains excluded.

---

## Dependencies and Execution Order

### Phase and Story Dependencies

```text
Phase 1 setup → Phase 2 foundation → US1 board → US2 persistence → US3 progression → US4 end-to-end usability → Phase 7 validation
```

- US1 can be exercised as a temporary in-memory prototype after the foundation. It is not a finished or release-ready slice without US2–US4.
- US2 builds on US1 board actions but can independently validate save and failure behavior with constructed state fixtures; it must not depend on completed US3 presentation.
- US3 uses the US2 session for persistent milestone transitions; its rule tests can use constructed action events.
- US4 layout/input components can be developed with fixtures after US1, but its complete player-loop acceptance depends on US1–US3. Integrate changes to shared scene or UI files serially.
- Phase 7 follows the desired stories; Android, playtester availability, save-interruption guarantees, and reviewer-owned checklist status remain explicit completion gates, not assumed successes.

### Parallel Opportunities

- After T001/T002, T003 and T004 are independent; T005 follows the definitions.
- After foundation, T008 and T009 are independent; after their test contracts are written, T010 and T011 touch distinct files and can proceed together.
- After US1, T015, T016, and T017 are independent test files. Snapshot and storage implementation then follow T018 → T019 → T020.
- After T024, T025 can proceed independently of T026 because it owns a separate presentation file; T027 integrates the result.
- After the prerequisites and fixture interfaces exist, T028 and T029 are independent; T030 and T031 must coordinate shared scene/input changes.

### Parallel Examples by Story

- **US1**: Draft `tests/test_board_rules.gd` and `tests/test_board_interaction.gd` concurrently; implement rules and feedback separately after their prerequisites.
- **US2**: Draft `tests/test_save_snapshot.gd`, `tests/test_save_recovery.gd`, and `tests/test_session_recovery.gd` concurrently; serialize persistence integration afterward.
- **US3**: Once progression state interfaces exist, prepare `scripts/ui/milestones.gd` alongside session integration; connect the scene only after both are ready.
- **US4**: Draft `tests/test_portrait_layout.gd` and `tests/test_input_parity.gd` concurrently; coordinate modifications to shared UI files.

## Implementation Strategy

1. Complete setup, foundation, and US1, then validate the temporary merge loop as the smallest demonstration.
2. Add US2 before treating any player progress as persistent; resolve or explicitly block on unproven failure semantics.
3. Add US3 and US4, validate the full first-session loop, and record Windows measurements.
4. Run cross-cutting validation and Android/device checks. Do not mark the feature complete if a required gate is blocked or results are unavailable.
5. Keep all new artwork in the pending approval workflow; this task list does not approve artwork or authorize adding the reference concept to production.

## Notes

- Every checkbox is an implementation task, not a reviewer checklist approval.
- Do not commit changes or publish a release unless separately requested and authorized.
- Preserve existing user changes; keep task and test evidence accurate rather than marking blocked work complete.
