# Existing Project Gap Analysis

**Date**: 2026-12-13  
**Status**: Source-inspected baseline versus unapproved original proposals.  
**Sources**: [Vision](original-game-vision.md), [economy](economy-and-balance-specification.md), [production status](../../docs/PRODUCTION_STATUS.md).

## Baseline evidence index

Paths/lines identify inspected source or recorded test evidence, not newly executed tests.

| ID | Evidence | Established scope |
| --- | --- | --- |
| B001 | `project.godot:9`, `project.godot:18`; `scenes/main.tscn:3` | Godot 4.8, portrait 720x1280, compatibility renderer; main scene uses BoardView. |
| B002 | `scripts/game/board_state.gd:4`; `scripts/game/board_rules.gd:17`; `tests/test_board_rules.gd:44` | Default 5x6; supported widths 3-6/heights 3-7; free row-major generation; full-board rejection. |
| B003 | `scripts/game/board_rules.gd:34`; `scripts/game/item_catalog.gd:5`; `data/moonflower_items.json:1`; `tests/test_board_rules.gd:91` | Exactly three validated Moonflower tiers; matching pairs advance at target; mismatch/terminal rejection; movement and discard. |
| B004 | `scripts/game/progression.gd:5`; `scripts/ui/milestones.gd:2`; `tests/test_persistent_board.gd:129` | Ordered seed/sprout/bloom milestones and persistent badge; not an estate/order progression system. |
| B005 | `scripts/persistence/save_snapshot.gd:4`; `scripts/persistence/save_store.gd:28`; `tests/test_save_recovery.gd:399` | Version-1 exact-field snapshots with SHA-256 integrity; conservative candidate recovery and preservation. |
| B006 | `scripts/game/session.gd:17`, `scripts/game/session.gd:179`; `tests/test_session_recovery.gd:68`, `tests/test_session_recovery.gd:134` | Ordered save queue, capacity including pending work, explicit save failures, integrated board/progression snapshots. |
| B007 | `scripts/ui/board_input.gd:99`; `scripts/ui/board_view.gd:46`; `tests/test_board_interaction.gd:154`; `tests/test_input_parity.gd:1` | Mouse/touch normalization, focus cancellation, UI integration and discard confirmation. |
| B008 | `docs/PRODUCTION_STATUS.md:54`, `docs/PRODUCTION_STATUS.md:74`, `docs/PRODUCTION_STATUS.md:76`; `tests/run_tests.gd:34` | Prior report: 178 passed/17 suites. Rendered text, audibility, first-time playtests and Godot Android execution remain unfinished; runner fails on script errors. |
| B009 | `docs/ART_BIBLE.md:3`; `docs/ASSET_REGISTER.md:1`; `art/pending-approval/.gdignore:1` | Working direction only; sample not production-cleared; asset provenance and explicit batch approval remain gates. |
| B010 | `scripts/ui/board_view.gd:324`; `scripts/game/board_rules.gd:17`; `scripts/game/item_catalog.gd:5` | Current production is an external GENERATE SEED button with fixed row-major placement; catalog is limited to three Moonflower IDs. No mergeable/tappable in-board producer definition. |

## Capabilities and gaps

| Capability | Status | Evidence | Gap / dependency / risk | Related requirement |
| --- | --- | --- | --- | --- |
| Responsive board, generation, pair merge, movement, discard | implemented | B002-B003, B007 | Preserve behavior; do not infer Android performance from Windows results. | MGR001, MGR011 |
| Data-driven Moonflower definitions | implemented | B003 | Catalog deliberately accepts exactly three IDs/tiers; other chains need an approved schema/validation extension, not an unchecked file swap. | MGR002 |
| Mergeable, reusable in-board producers | missing | B010; requested D011/E035; reference E033/E036/E038 | Core requested gap: component/producer chains, activation/output definitions, input distinction and saved producer state need a separate feature. Preserve current free generation and migrate existing saves; exact identity/tuning still require approval. | MGR016, MGR012, MGR015 |
| Three milestones and badge | implemented | B004 | No character-order, estate-project or chapter model represented in inspected game modules. | MGR003, MGR005 |
| Versioned save integrity/recovery and ordered writes | implemented | B005-B006 | Future orders, receipts, balances, projects and event state require atomic snapshots and migration. Backups can consume storage; no power-loss guarantee. | MGR012 |
| Mouse/touch input and placeholder feedback | implemented | B007 | Full target-device and rendered-state validation remains separate; existing audio-start tests do not prove audibility. | MGR011, MGR014 |
| Android export and on-device Whimsywild validation | unverified | B008 | No configured export preset/templates in recorded baseline. The reference APK running on an AVD is not evidence that this Godot project runs on Android. | MGR011 |
| Complete readability, audible feedback and first-time usability evidence | partial | B008 | Post-change 14-pixel text measurement, human audibility and five uncoached playtests remain open. | MGR010, MGR011, MGR014 |
| Mandatory energy model | missing | B002-B003 and inspected game-module inventory | Existing generation is free. Absence is intentional for the proposed ordinary loop; do not add a meter simply to imitate an unobserved reference system. | MGR006 |
| Currency balances, rewards and project spending | missing | B003-B006; current snapshot fields | D003 approval and transaction design needed; no current economy implementation is claimed. | MGR004, MGR005, MGR012 |
| Character requests and fulfillment | missing | B003-B006 and inspected game-module inventory | D004; stable IDs, reachable requirements and explicit item-selection semantics. | MGR003 |
| Estate restoration and chapter unlocks | missing | B004; current main scene | D005 plus separate environment approvals; avoid requesting content before producers unlock. | MGR005 |
| Seasonal realms, event objectives and event expiry | missing | B004-B006 and inspected game-module inventory | D006; isolate optional event progress and protect permanent saves/rewards on expiry. | MGR008, MGR009 |
| Separate storage inventory | missing | B002-B003, B007 | D009 undecided; test whether confirmed discard and placement suffice before adding capacity. | MGR007 |
| Production-approved art and character/estate designs | partial | B009 | Working identity is not batch clearance; final designs and rights require approval. | MGR015 |
| Broader onboarding/narrative/return loop | missing | B004, B007 | Existing milestone labels are not a complete uncoached first-session or narrative system. Exact content original and unapproved. | MGR010, MGR009 |

Missing means not represented in the inspected current game modules/data/scene, not a claim about all possible future or external code. No unrelated existing issues were changed.

## Minimal extension path

1. Finish first-slice release-quality validation before layering new systems onto uncertain platform behavior.
2. Specify the requested D011/MGR016 producer loop with original component/output
   definitions and save migration; approve exact content/economics. Separately
   approve D002-D005/D010 for the request/reward/estate transaction.
3. Extend snapshot format and catalog validators through explicit migration/tests; retain the existing save queue and recovery protocol.
4. Add one approved event slice after the permanent loop can save/recover correctly. Expand chains/storage only when justified.
5. Keep placeholder visuals until rights and batch approval pass. No pending asset enters scenes as part of this feature.

This analysis inspected source/tests/status; it did not rerun Godot tests, export Android builds, measure rendering or certify saves. [Master requirements](master-gameplay-requirements.md) describe the remaining acceptance work.
