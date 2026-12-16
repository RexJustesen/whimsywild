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

Expected: `VERIFY OK` in 10 of 10 trials after the tool is updated for the hub flow (play the opening, install the first upgrade by tapping its area, play the Nursery board, return to the hub, reopen).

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

- Real-window response timing at 360 x 640 (GL compatibility): generate 20/20, move 20/20, merge 20/20, reject 20/20 within 100 ms; worst samples were 16.76 ms generate, 10.75 ms move, 11.62 ms merge, and 10.81 ms reject.
- Real-window text measurement is open: the shell-owned BoardView coordinate path needs correction because ink-height sampling currently reports out-of-bounds coordinates and failed samples.
