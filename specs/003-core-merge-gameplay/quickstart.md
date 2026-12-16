# Quickstart: Core Merge Gameplay

How to run, test, and manually exercise the complete Moonflower loop, with the evidence actually gathered so far. Nothing here claims Android or physical-device results.

## Prerequisites

- Repository at `C:\Users\rexju\Documents\whimsywild`
- Godot 4.8 stable. In PowerShell:

```powershell
$Godot = "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.8-stable_win64_console.exe"
```

## Import and automated tests

Run the import first whenever a `class_name` script is added, so Godot registers the global classes:

```powershell
& $Godot --headless --editor --path (Get-Location).Path --quit
& $Godot --headless --path (Get-Location).Path --script res://tests/run_tests.gd
```

The runner exits non-zero on any failure or unexpected GDScript runtime error.

**Result (2026-12-14, Windows, Godot 4.8 stable):** exit code 0 — **21 suites, 240 passed, 0 failed**, no runtime errors (after the sprite integration). The previous baseline was 178 tests in 17 suites. New or extended coverage:

| Area | Suite |
| --- | --- |
| Item catalog (chains, generator kind), generator and order catalogs | `test_catalog`, `test_data_models` |
| 100 valid + 100 invalid merge cases, moves, out-of-board drops, generator move/merge/discard rules | `test_board_rules`, `test_board_state` |
| Generator activation, full board, cost, cooldown, moved generator, placement | `test_generator_state` |
| Order fulfillment, 100 duplicate attempts, atomic session transaction, failed save + retry, queue saturation, reopen | `test_order_fulfillment` |
| Currency grant/spend/validation/overflow | `test_economy_state` |
| Format 2 round trip, format 1 migration, corruption, generator/board consistency | `test_save_snapshot`, `test_save_recovery`, `test_session_recovery` |
| Mouse and touch produce identical outcomes; generator tap; cancellation | `test_input_parity`, `test_board_interaction` |
| Layout at every supported board size, 48×48 targets, overlap, contrast | `test_portrait_layout` |
| Status/feedback wording, order panel, full-loop reopen through the real scene | `test_board_view`, `test_persistent_board` |

**Mutation check:** temporarily changing the first request's reward from 4 to 5 made 14 assertions fail across the three suites I re-ran (`test_data_models`, `test_order_fulfillment`, `test_board_view`), then the change was reverted. This confirms those tests can fail.

## Manual gameplay loop (Windows)

Run the project (`& $Godot --path (Get-Location).Path`) or press F5 in the editor.

1. The board opens with the generator sprite in the top-left cell, a marks bar (a bronze, silver and gold icon, each with a `0` count) and the request panel: `Visitor: Bloom x1`, `Reward 4 Bronze | Marks saved`, with a bronze coin icon.
2. Tap the generator four times; seeds appear in the next empty cells and the generator stays put.
3. Drag a seed onto another seed to make a sprout; do it again, then merge the two sprouts into a bloom (the badge is awarded).
4. Press **FULFILL**: the bloom is removed, the marks bar shows `4` beside the bronze icon (the panel shows `Marks pending` until the save is confirmed, then `Marks saved`), and the next request (`Visitor: Sprout x2, Bloom x1` for 3 Silver, with a silver icon) appears. Completing it, then `Bloom x3` for 1 Gold, ends the chain with `All requests complete`.
5. Close and reopen. The conservative recovery prompt may appear (it is existing, approved behavior); choose a candidate and confirm the board, generator, balance, and request state return.

Real-save warning: playing the game uses the real per-user save location. Use the isolated tools below to avoid touching it.

## Cross-process close/reopen

Plays the whole loop in one process, exits, and verifies the exact state in a second process. Use a new, disposable directory:

```powershell
$dir = Join-Path $env:TEMP "ww_reopen"; New-Item -ItemType Directory -Path $dir | Out-Null
& $Godot --headless --path (Get-Location).Path --script res://tools/cross_process_reopen.gd -- play $dir
& $Godot --headless --path (Get-Location).Path --script res://tools/cross_process_reopen.gd -- verify $dir
Remove-Item -Recurse -Force $dir
```

**Result:** 10 of 10 trials passed (re-run 2026-12-16 against the format 3 game shell, after the tool was ported to drive the shell: it plays the auto-started opening scene, generates, merges, fulfills, plays the first-order scene, then reopens in a new process). Board, generator, order, balance, progress, story, quest, nursery and collection state all restored exactly, and the restored generator still worked. Every trial showed the conservative recovery prompt and selected the newest candidate. The balance after the loop is 8, not 4, because the first-order story scene adds Marks. These are scripted sessions, not a human playthrough, and they do not demonstrate power-loss durability.

## Migration of a real format 1 save

The existing player save from the previous milestone (two slots plus their commit records, format 1) was copied to a temporary folder and loaded through the new code; the original files were hashed before and after and were unchanged. Result: no errors (the commit records still matched the stored digests), two valid candidates (generations 48 and 49) that each gained an in-board generator, the existing conservative recovery prompt, and a ready game after choosing the newest candidate. A format 1 save therefore upgrades on the first load and is rewritten as format 2 by the next save.

## Windows reference-size checks (360 × 640)

Both tools need a real window (omit `--headless`) and write only to an isolated test profile.

```powershell
& $Godot --path (Get-Location).Path --script res://tools/measure_response.gd
& $Godot --path (Get-Location).Path --script res://tools/measure_text.gd
```

**Response time** (activation to the next drawn frame; real 360×640 window, `gl_compatibility`, AMD Radeon RX 9060 XT, 20 attempts each, threshold 100 ms): generate, move, merge, and reject all had **20/20 within 100 ms**; the worst sample was 13.82 ms. These are synthetic samples that invoke the pointer code path directly, so operating-system input latency is not included.

**Rendered text** (ink height per line in the captured 360×640 frame, minimum 14 px): mark count 14, status 16, goal 16, request 15 and 18 (reward icon excluded), FULFILL 16, DISCARD 16, feedback 20 (and 20/15 for two lines). All measured elements passed in the initial, bloom-ready, and fulfilled states. Contrast is also asserted in `test_portrait_layout` from the colors actually used (4.5:1 normal text). Item cells now show sprites, so there is no cell text to measure.

**Visual inspection** of the captured frames showed the full board, request panel, buttons, and feedback visible without scrolling, with the approved sprites in the cells, marks bar and request panel. The earlier clipped cell labels (`Spro`, `Bloo`) came from the existing condensed-font setup; cells now show sprites, so they no longer appear (the text remains only as a fallback).

## Gates that remain open

- **Android:** no export preset or templates exist, and nothing was built or run on an Android emulator or device. Touch behavior is verified only through touch-event parity tests. This is **not** an Android pass.
- **Unassisted first-time play within 10 minutes (SC-001):** requires a human tester and has not been done. The underlying loop is covered by the automated and cross-process checks above. The profile's save was cleared on 2026-12-15 (backup in `%APPDATA%\Godot\app_userdata\Whimsywild\_backup_save_2026-12-15`) so the next launch is a true first run; record the start time, whether each step (generate, merge, fulfill, reward, close, reopen) was completed unaided, and the finish time.
- **Audible feedback:** the generated tone is started, but audible output has not been confirmed by a person. The request-complete cue reuses the same tone.
- **Physical mouse/touch spot check** of this build has not been done.
- **Power-loss and interruption durability** are not established by injected-storage tests.
- The double punctuation in the badge feedback (`earned!.`) predates this feature.
