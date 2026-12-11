# Implementation Plan: Moonflower Merge Board

**Branch**: `main` (actual Git branch; Spec Kit resolves the active feature as `001-moonflower-merge-board`) | **Date**: 2026-12-11 | **Spec**: [spec.md](spec.md)

**Input**: Reviewed first playable slice specification and art brief. Planning only: no gameplay implementation or artwork is authorized by this document.

## Summary

Build a local-first, portrait 2D board with data-defined Moonflower tiers, a fixed unlimited generator, deterministic two-item merges, confirmed discard, three milestones, and persistent progress. Separate deterministic game rules from presentation and storage; queue immutable action snapshots for ordered saving while play continues, and pause play on save failure. Use temporary UI shapes and labels, not pending art, and a simple original placeholder sound for merge feedback. The [research](research.md), [data model](data-model.md), and [interface contracts](contracts/slice-contracts.md) specify the decisions and failure behavior.

## Technical Context

**Language/Version**: GDScript on the installed Godot 4.8 stable standard build.

**Primary Dependencies**: Godot built-ins and the existing Godot Tools VS Code extension; no new runtime packages, paid tools, backend, or external test framework.

**Storage**: Versioned, validated local saves under `user://`; confirm an initial baseline before board actions and preserve recoverable data on failure. An in-memory FIFO of 32 snapshots including the in-flight write feeds one writer; show pending status, apply explicit backpressure when full, and retain failed and later snapshots for retry. On reopening, conservatively offer a choice whenever active slots contain distinct valid states, including after an apparently normal save; preserve originals before an overwrite. Design and verify the two-slot protocol as specified in the contracts. No claim of power-loss durability or automatic last-confirmed-state recovery in ambiguous cases.

**Testing**: Planned dependency-free, headless GDScript test runner with failure exit codes and isolated test storage; Windows UI and accessibility checks, plus Android export/device checks when tooling is available. See [quickstart.md](quickstart.md).

**Target Platform**: Windows for the first playable development build; Android-first architecture with portrait touch input. Android SDK, export templates, export, and physical-device behavior are not yet verified.

**Project Type**: Single Godot 2D mobile game with Windows development support; no service.

**Performance Goals**: On each identified test device, generation, movement, and merging each show a first visible response within 100 ms in at least 19 of 20 accepted attempts under the SC-009 test conditions; saving may finish later without a false success claim. Test queue saturation separately. Every successful merge gives visible and audible feedback, and the specified 4-of-5 first-time users complete the loop within five minutes. No unverified frame-rate guarantee.

**Constraints**: Offline play, no production artwork without approval, no network/account, one item per cell, configurable dimensions, 48-by-48 logical-pixel targets and actual 14-logical-pixel text height at 360-by-640, 4.5:1 normal-text contrast, and reliable versioned local saves.

**Scale/Scope**: One player, default 5-by-6 board, configurable 3–6 columns by 3–7 rows, three item tiers, one generator, three milestones, one badge. No estate, additional chains, characters, live events, economy, advertising, or multiplayer.

## Constitution Check

| Gate | Before research | After design |
| --- | --- | --- |
| Strictly 2D, Godot 4, GDScript; Android-first and Windows development | Pass | Pass; Android execution remains a separate validation gate. |
| Satisfying, clear gameplay with visual and audio merge feedback; no punitive waiting or monetization | Pass | Pass; generated placeholder audio and distinct visual responses are planned. |
| Local-first, modular, data-driven, versioned saves; automated tests | Pass | Pass in design; verified storage reliability and automated tests remain implementation gates. |
| Consistent mobile-readable art, provenance, explicit production approval | Pass | Pass; primitive placeholders only, separate art brief and approval gate. |
| Preserve player data and validate on intended target | Pass in plan | Conditional on interruption/failure tests and actual Android validation; not yet demonstrated. |
| Director controls major gameplay and creative decisions | Pass | Pass; reviewed rules retained and no production artwork approved. |

No constitutional exception is requested. The conditional checks are release/feature-completion gates, not evidence that implementation has already passed.

## Project Structure

### Documentation (this feature)

```text
specs/001-moonflower-merge-board/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   └── slice-contracts.md
├── moonflower-art-brief.md
└── checklists/requirements.md
```

`tasks.md` is produced later by `/speckit-tasks`, not by this planning phase.

### Source Code (planned, repository root)

```text
project.godot                    # existing 720×1280 portrait project
scenes/main.tscn                # existing blank entry scene; evolve for the slice
scripts/game/                   # board rules, definitions, and milestones
scripts/persistence/            # validated save and recovery operations
scripts/ui/                     # input, presentation, feedback, and recovery dialogs
data/                           # editable item definitions with stable IDs
tests/                          # headless runner and focused rules/persistence tests
```

**Structure Decision**: Keep one Godot project and a small separation between pure game state, persistence, and UI. Names are proposed for implementation and must follow existing conventions where they emerge. The pending-art tree remains outside production resources and stays Godot-ignored.

## Implementation Sequence

1. Define and validate the item catalog and board state; implement deterministic, independently testable generation, movement, merging, discard, and milestones.
2. Implement a bounded ordered snapshot queue, versioned saves, and explicit failure/recovery states, including overlapping actions and injected interruption/I/O tests before connecting UI. An action and its milestone changes are one snapshot; show prompt pending feedback without presenting the snapshot as saved before confirmation.
3. Evolve the blank scene into a portrait board with shared mouse/touch interaction, clear feedback, recovery dialogs, temporary primitive placeholders, and a simple local placeholder merge sound.
4. Run automated rule and storage tests, project import, Windows end-to-end trials, and measured reference-size readability checks. Validate Android only when its required tooling and a target are available; report any missing gate.
5. Keep art production separate: follow the [art brief](moonflower-art-brief.md), record provenance and rights, stage assets for review, and do not integrate them before explicit approval.

## Complexity Tracking

No constitution violations or exceptions. Two-slot storage and a small injected I/O boundary are justified by the explicit save-recovery requirements, not by a general-purpose framework.
