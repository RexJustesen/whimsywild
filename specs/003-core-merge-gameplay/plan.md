# Implementation Plan: Core Merge Gameplay Experience

**Branch**: `003-core-merge-gameplay` | **Date**: 2026-12-14 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/003-core-merge-gameplay/spec.md`

## Summary

Complete the existing Moonflower board into a purpose-driven gameplay loop by preserving the current board, input, milestone, queue, and recovery modules while adding reusable generator, order, economy, and save-state modules.

The implementation will use an explicit save-format migration to version 2. Format 1 remains readable and migrates once to an initial in-board Moonflower generator, one configured bloom order, and a zero balance. Accepted board, generator, order, currency, and progression changes will remain one staged state transition and one ordered snapshot. No inventory, estate, character-story, event, or premium-currency system is included.

## Technical Context

**Language/Version**: GDScript on Godot 4.8

**Primary Dependencies**: Existing `BoardState`, `BoardRules`, `ItemCatalog`, `BoardInput`, `GameSession`, `SaveSnapshot`, `SaveStore`, `ProgressState`, and `BoardView` modules

**Storage**: Local versioned JSON snapshots and existing conservative recovery artifacts

**Testing**: Godot headless GDScript runner; focused suites for economy, orders, generator state, migrations, and transactions

**Target Platform**: Android-first portrait mobile with Windows mouse development/testing

**Project Type**: Single 2D Godot game project

**Performance Goals**: At least 95% of repeated generation, movement, merge, and rejection attempts show first feedback within 100 ms on each identified test device

**Constraints**: Offline/local-first, no premium purchase/advertising/energy, bounded 32-snapshot queue, 360×640 reference layout, 48×48 controls, no unapproved artwork

**Scale/Scope**: One in-board Moonflower generator, one reusable order workflow, one soft currency, and one save-format migration

## Constitution Check

*GATE: Pass before Phase 0 research. Re-check after Phase 1 design.*

| Constitution principle | Plan compliance |
| --- | --- |
| Cute, strictly 2D product | Reuses the existing 2D portrait board and preserves the approved working identity; no production art is imported |
| Satisfying, respectful play | Keeps free production, explicit feedback, and no mandatory waiting or purchases |
| Modular, data-driven GDScript | Adds reusable generator/order/economy classes and JSON-backed definitions |
| Local-first, versioned saves | Extends format 1 to format 2 with validation and migration; preserves existing recovery protocol |
| Automated critical testing | Adds transaction, migration, generator, order, and save tests to the existing runner |
| Production art approval | Temporary placeholder UI remains; no asset import or approval bypass |
| Major creative/economy decisions | Uses reward tuning only as a test default and identifies final values as approval gates |

## Project Structure

### Documentation (this feature)

```text
specs/003-core-merge-gameplay/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   └── gameplay-contracts.md
└── checklists/
    └── requirements.md
```

### Source Code (repository root)

```text
scripts/
├── game/
│   ├── board_rules.gd
│   ├── board_state.gd
│   ├── economy_state.gd
│   ├── generator_catalog.gd
│   ├── generator_state.gd
│   ├── item_catalog.gd
│   ├── order_catalog.gd
│   ├── order_state.gd
│   ├── progression.gd
│   ├── progress_state.gd
│   └── session.gd
├── persistence/
│   ├── save_snapshot.gd
│   └── save_store.gd
└── ui/
    ├── board_input.gd
    ├── board_view.gd
    └── recovery_dialogs.gd

data/
├── moonflower_items.json
├── generators.json
└── orders.json

tests/
├── test_board_rules.gd
├── test_save_snapshot.gd
├── test_session_recovery.gd
├── test_generator_state.gd
├── test_order_fulfillment.gd
└── test_economy_state.gd
```

**Structure Decision**: Extend the existing Godot project in place. Add small state/catalog modules beside existing gameplay and persistence modules. Keep the order UI in `BoardView` unless it becomes too large to test independently.

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
| --- | --- | --- |
| None | No constitution gates are violated | Not applicable |
