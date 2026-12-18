# Quickstart: Validating Living Nurseries

Run from the repository root. `$Godot` is `$env:LOCALAPPDATA\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.8-stable_win64_console.exe`. Run only one Godot process at a time. After adding a `class_name` script, run `& $Godot --headless --editor --path . --quit` first.

## Automated

```powershell
& $Godot --headless --path . --script res://tests/run_tests.gd
& $Godot --headless --path . --script res://tools/validate_content.gd
```

Expected: `0 failed` for every suite; `CONTENT OK` including hubs, goals and introductions; reachability `NOTE:` lines list only known later-dimension content.

### Required new suites (see data-model.md section 4 and contracts/)

| Suite | Proves |
|---|---|
| `test_hub_catalog` | hub, area, resident, goal and introduction validation, including each rejection case |
| `test_upgrade_features` | feature levels chain; effects validate; legacy upgrades still load |
| `test_hub_effects` | each of the three effects applies only while installed and disappears from a state without the upgrade (SC-007) |
| `test_hub_goals` | current-goal derivation, reveal order, `completed_order` prerequisite |
| `test_save_format_4` | exact keys, 3→4 and 2→4 and 1→4 migration, digest kept, existing progress untouched (SC-006) |
| `test_hub_session` | the session contract guarantees 1-5 |
| `test_hub_view` | areas, placeholders for unapproved art, board icon geometry, one-tap round trip (SC-004) |
| `test_introductions` | each introduction plays once, appears in Tips |
| `test_opening_flow` | new game shows exactly two scenes before the hub is interactive (SC-003) |
| `test_hub_layout_360x640` | every area, goals view, board icon, resident tap and confirmation sheet stays reachable at 360 x 640 (SC-010) |
| `test_every_upgrade_visual_state` | every authored upgrade has a before/after capture and changes only its assigned area (SC-001) |

## Reopen tool

```powershell
$dir = Join-Path $env:TEMP "ww_reopen"; New-Item -ItemType Directory -Path $dir | Out-Null
& $Godot --headless --path . --script res://tools/cross_process_reopen.gd -- play $dir
& $Godot --headless --path . --script res://tools/cross_process_reopen.gd -- verify $dir
Remove-Item -Recurse -Force $dir
```

The updated tool passed 10 of 10 isolated headless trials through the current opening, first order, area-sheet installation, board play and reopening. It emits button signals rather than real pointer events, and every reopen required choosing the newest recovery candidate. Most play processes reported an exit-time audio-object leak warning. The planned two-scene opening and real-input validation remain open.

## Manual first-time check (director)

1. Clear the profile save (see `docs/PRODUCTION_CHANGELOG.md` for the backup location).
2. Launch. Expect: two short scenes, then the Nursery hub with the first area glowing and the goals book showing the first goal.
3. Tap the board icon (bottom-right), complete the first order, return in one tap.
4. Tap the glowing area, read the cost, install, and see that area change.
5. Close and reopen: the hub shows the same restored areas.
6. Record: time to understand the goal (aim under 10 minutes), anything confusing.
7. Repeat the no-instruction check with 10 representative first-time testers. Mark SC-002 passing only when at least 8 of 10 state the goal, explain Marks and explain the bottom-right board icon within 10 minutes.

## Art checks (per batch)

Every hub piece: file exists, PNG, alpha present with transparent border, dimension within the piece budget, registered in `data/assets.json`, previewed in the batch contact sheet and in a composed screenshot; the director approves each gate before integration.

## Android

Not claimed. Open gate until a device or emulator run records memory and frame time for a hub with all pieces loaded (budget in research.md R12).

## Measured

- G1 screenshots: staged hub captures were generated successfully at 360 x 640 and 720 x 1280 in the temporary folder `$env:TEMP/ww_hub_captures`; no pending art was integrated.
- Cross-process reopen: 10/10 final trials passed after the Living Nurseries implementation.
- Real-window response: generate, move, merge, and reject all passed 20/20 within 100 ms in the 360 x 640 compatibility-window run.
- Text measurement: `tools/measure_text.gd` exited successfully in the real 360 x 640 window; results are written to temporary `ww_shot_*` PNG files.
- Session contract tests cover install atomicity, hub-view persistence, gated orders, tray capacity, hub isolation and ordered introduction triggers. `data/introductions.json` currently has no entries; introduction cards and authored text remain later work.
- Introduction save tests cover the combined 64-ID limit, known and pending IDs after reopening, explicit rejection and preservation of unknown IDs, and recovery candidates that differ only in introduction history. Format 5 persists pending triggers; Format 4 migration cannot reconstruct historical interactions that were never recorded.
- Format 5 verification: 58 suites / 1025 tests passed, content validation passed with existing reachability notes, and three isolated headless close/reopen trials passed. Each trial used signal-driven input and required recovery selection; each play process reported an exit-time ObjectDB warning.
- Real rendered hub screenshots are in `art/pending-approval/018-nursery-hub-style/actual-captures/`. They use staged test state and show before/after pairs for the five currently authored Nursery upgrades; they are not a complete playthrough or a complete first-release upgrade set.
- An earlier real-window timing run reported 80/80 samples under 100 ms, but it has not been verified that all measured actions succeeded on a board opened from the hub. T042 remains open.
- Real-window text measurement is open: the shell-owned BoardView coordinate path needs correction because ink-height sampling currently reports out-of-bounds coordinates and failed samples.
