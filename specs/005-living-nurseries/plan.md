# Implementation Plan: Living Nurseries

**Branch**: `005-living-nurseries` | **Date**: 2026-12-16 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/005-living-nurseries/spec.md` (five clarifications recorded 2026-12-16)

## Summary

Turn the Nursery, and later every dimension, into an open-concept **hub**: one scene where each restored area is visibly present, tappable, and sometimes changes how the game plays; the merge board is reached by a bottom-right icon. Technical approach (details in [research.md](research.md)):

- A hub is **data** (`hubs.json`, `goals.json`, `introductions.json`, extended `nursery_upgrades.json`/`orders.json`), keyed by hub id (`nursery` or a dimension id). The existing per-dimension saved slices become per-hub slices, so the Nursery gets its own board without new storage concepts.
- Visuals, feature levels, effects and goal completion are all **derived** from state that already persists. Save Format 4 added the Nursery slice and seen introductions; the director approved **Save Format 5** to additionally persist fired-but-unseen introductions, with a deterministic 4→5 migration.
- Three first-release effects (generator extra output, tray capacity, order gating by upgrade) are derived, deterministic and tested to disappear when not installed.
- A generic `HubView` replaces `NurseryView`; `BoardView`, `DialogueView`, feedback and input code are reused. Hub art is a backdrop plus freestanding transparent **piece vignettes** placed by data anchors; unapproved pieces render labelled placeholders, so the whole feature is built and tested before any art is approved.
- Art is produced one piece per request through the existing approval gates; nothing integrates unapproved.

## Technical Context

**Language/Version**: GDScript, Godot 4.8 stable (strictly 2D)

**Primary Dependencies**: none new; existing `ContentRegistry`, `WorldState`, `GameSession`, `SaveSnapshot`/`SaveStore`, `AssetManifest`, `ItemArt`, `BoardView`, `DialogueView`

**Storage**: local JSON save, versioned and exact-field (Formats 1–4 → **5**); content in `data/*.json` validated at load

**Testing**: headless suite `Godot --headless --path . --script res://tests/run_tests.gd` (baseline 44 suites, 962 passed); `tools/validate_content.gd`; `tools/cross_process_reopen.gd`; screenshots for director review

**Target Platform**: Android-first mobile (portrait), Windows for development

**Project Type**: mobile game (single Godot project)

**Performance Goals**: hub entry under 1 s on the development PC; hub to board and back in at most two taps each way and under 5 s (SC-004); touch response unchanged from the approved board (under 100 ms)

**Constraints**: hub textures about 16 MB decoded per hub (backdrop 720×1280 plus at most 12 pieces of at most 384 px), loaded on entry and released on exit; no `project.godot` import changes in this feature; touch targets at least 96 px on the 720×1280 design stage; no timers, ads or purchases

**Scale/Scope**: first release = Nursery hub (6 areas) and Verdant Hollow hub (4 areas); four other dimensions use marked placeholder hubs that retain travel and board controls with no authored areas or goals; about 27 art pieces; about 12 goals; 7 introductions; 3 effect types

## Constitution Check

*GATE: pass before research; re-checked after design (below).*

| Principle | Status | Evidence |
|---|---|---|
| I Product Vision (polished, cute, strictly 2D; restore the estate; short and long sessions) | Pass | The feature is the estate-restoration loop made visible; hub is 2D layered sprites |
| II Player Experience (clear goals; no forced ads, pay-to-win, punitive streaks; waiting is not the main brake) | Pass | Goals view (FR-017); no timers, ads or purchases (FR-033); order gating is by a player-chosen upgrade, not time |
| III Technical (Godot 4/GDScript; modular, data-driven; local-first; reliable versioned saves; tested; no downloaded scripts) | Pass | JSON-defined hubs; Format 5 with migration and tests; no downloaded content |
| IV Art (storybook style; consistent; approved by user; provenance recorded) | Pass with gate | Approval gates G1-G4 below; placeholders stand in until approved; all assets registered with provenance |
| V AI Production (director approves creative direction; no silent changes) | Pass | Approval gates; existing approved art, characters and Marks semantics preserved |
| Approval Requirements (gameplay direction, environments, asset batches, economy) | Pass | Direction approved in Clarifications; environments and batches gated; Marks amounts unchanged (placeholder) |

**Post-design re-check**: Pass with the director-approved Format 5 amendment. Both migration steps are covered by tests. The one new gameplay rule family (three effects) is data-defined and derived.

## Project Structure

### Documentation (this feature)

```text
specs/005-living-nurseries/
├── plan.md              # this file
├── research.md          # decisions R1-R14
├── data-model.md        # content, Save Format 5, derived values, validation
├── quickstart.md        # validation guide
├── contracts/
│   ├── hub.schema.json
│   ├── goal.schema.json
│   ├── introduction.schema.json
│   ├── upgrade-hub.schema.json
│   └── hub-session.md
├── checklists/requirements.md
└── tasks.md             # created by /speckit-tasks
```

### Source code (repository root)

```text
data/
├── hubs.json                    # NEW: nursery + verdant_hollow hubs
├── goals.json                   # NEW
├── introductions.json           # NEW
├── nursery_upgrades.json        # EXTENDED (hub/area/feature fields, effects)
├── orders.json                  # EXTENDED (requires_upgrade_id; nursery chain)
├── assets.json                  # EXTENDED (hub_backdrop, hub_piece entries)
└── content_manifest.json        # +hubs, goals, introductions keys

scripts/game/
├── hub_catalog.gd               # NEW: hubs, areas, residents, placeholders
├── goal_catalog.gd              # NEW: goals + current-goal derivation
├── introduction_catalog.gd      # NEW
├── hub_effects.gd               # NEW: derived effects (tray, generator, orders)
├── hub_state.gd                 # NEW: pending and seen introductions
├── world_state.gd, dimension_state.gd, content_registry.gd,
│   nursery_catalog.gd, order_catalog.gd, order_state.gd, nursery_tray_state.gd,
│   generator_state.gd, world_actions.gd, session.gd, prerequisite.gd,
│   world_progress.gd           # CHANGED
scripts/persistence/save_snapshot.gd, save_store.gd   # CHANGED (Format 5)

scripts/ui/
├── hub_view.gd                  # NEW: replaces nursery_view.gd
├── area_sheet.gd                # NEW: cost/effect/confirm sheet
├── goals_book.gd                # NEW: goal, list, tips
├── introduction_card.gd         # NEW
├── game_shell.gd, board_view.gd, dimension_view.gd, item_art.gd,
│   dialogue_view.gd, ui_kit.gd  # CHANGED
assets/sprites/hubs/<hub_id>/    # NEW: approved pieces (individually named)
assets/illustrations/hubs/       # NEW: approved backdrops
art/pending-approval/018+-*/     # NEW batches, each with contact sheet and manifest

tests/                           # new suites listed in quickstart.md; test_nursery_view replaced
tools/validate_content.gd, cross_process_reopen.gd, capture_screens.gd  # UPDATED
docs/                            # ART_BIBLE hub section, ASSET_REGISTER, PRODUCTION_CHANGELOG, bible updates
```

**Structure Decision**: Single Godot project, extending the existing `scripts/game` (rules and state), `scripts/ui` (presentation) and `data/` (content) layers. No new top-level directories except art output folders.

## Phases and Milestones

| Phase | Outcome | Gate |
|---|---|---|
| **P0 Foundations** | Hub, goal and introduction catalogs with validators and schemas; `completed_order` prerequisite; asset categories; content manifest keys | Suite green; `CONTENT OK` |
| **P1 State and effects** | Save Format 5 and migrations; Nursery slice; derived effects; order gating; session read/write contract; reachability extended | Migration and effect tests; reopen tool 10/10 |
| **P2 Hub UI with placeholders** | `HubView`, area sheet, goals book, board icon, introductions, two-scene opening; shell flow | **M1 First playable hub (no art needed)**: new game to first restored area, reviewed by the director |
| **P3 Art, Nursery** | Style gate, backdrop, then pieces in batches | **G1** hub style + Nursery backdrop; **G2** courtyard/restored/upgraded plus greenhouse/restored; **G3** full Nursery set |
| **P4 Verdant Hollow hub** | Verdant hub content, goals, residents, art | **G4** Verdant identity and set; **M2 Two complete hubs** |
| **P5 Story in the hub** | Residents, trimmed scenes, chapter gating | Playthrough record |
| **P6 Quality** | Full suite, migration, screenshots, Android budget check plan, docs | **M3 Release-candidate check**; Android remains an open gate |

P3 art can start as soon as P0 fixes the piece anchors; it runs in parallel with P1-P2.

**Critical path**: P0 → P1 → P2 → M1. **High-risk dependencies**: save migrations (existing saves), derived tray capacity versus the save validator, order-gating transaction, generated-piece consistency across ~27 requests, and the cross-process tool and ~960 tests that assume today's shell.

**Added acceptance gates**: every authored upgrade has a before/after visual test; 360 x 640 geometry checks every hub control; migration testing uses a named fixture set (fresh, mid-play, nearly-full tray, completed Verdant); the 10-player onboarding test passes at 8/10.

## Complexity Tracking

| Item | Why Needed | Simpler Alternative Rejected Because |
|---|---|---|
| Save Formats 4 and 5 | Nursery slice, seen introductions and fired-but-unseen introductions | Reconstructing first interactions after reopening would lose pending introductions |
| Generic `HubView` replacing `NurseryView` | One scene definition drives every hub | Per-hub hand-built screens would not scale to six dimensions and break the data-driven rule |
| `completed_order` prerequisite | Goals cannot otherwise say "complete your first order" | Using scene completion couples goals to dialogue and fails for orders without scenes |
