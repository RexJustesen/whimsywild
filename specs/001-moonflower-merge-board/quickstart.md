# Moonflower Slice Validation Guide

**Status:** The playable placeholder board, local saves, and test runner are implemented. The slice is not complete: human, audio, reference-size readability, and Android validation remain open. See [production status](../../docs/PRODUCTION_STATUS.md) for measured results and limitations.

## Prerequisites

- Windows, the repository open in VS Code, and the installed Godot 4.8 standard build. The current machine's console executable is shown below; adjust it if installed elsewhere.
- Android SDK platforms/build tools, `adb`, Java, and a `Medium_Phone` API 37 AVD are present. Godot export templates and a project Android export preset are missing; no Android run has been verified.
- Run from the repository root in PowerShell. Tests must use an isolated test directory, not overwrite the player's actual `user://` saves.

```powershell
$Godot = "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.8-stable_win64_console.exe"
Test-Path -LiteralPath $Godot
& $Godot --headless --editor --path (Get-Location).Path --quit
```

The final command validates import/editor startup only. It is not a gameplay test. The existing VS Code task **Godot: Validate Project** is an alternative.

## Automated Tests

Run the isolated tests after importing the project:

```powershell
& $Godot --headless --path (Get-Location).Path --script res://tests/run_tests.gd
if ($LASTEXITCODE -ne 0) { throw "Moonflower tests failed: $LASTEXITCODE" }
```

The runner discovers `tests/test_*.gd`, reports suite counts, and exits nonzero for failed assertions or captured GDScript runtime errors. Its own regression test checks runtime-error detection in a child Godot process. Check the console output as well: startup or parsing failures before the runner initializes cannot be caught by its logger.

The suites cover generation, moves, merges, occupancy, discard, milestones, save/load, ordered writes, saturation, injected failures, candidate preservation, input parity, and layout bounds. These automated checks do not replace the human, rendered-pixel, actual-audio, or Android checks below.

## Windows Playthrough

Use **Godot: Run Project** in VS Code or run `& $Godot --path (Get-Location).Path`. Resize or configure a 360 × 640 logical-pixel portrait reference window and record its actual logical/rendered dimensions and any scaling.

1. Start a new game, generate four seeds, merge two pairs into sprouts, then merge the sprouts into a bloom. Verify target/source cells, three milestones, badge, and both visual and audible success feedback.
2. Move an item to an empty cell. Try mismatched, final-tier, outside-board, and same-cell drops; verify unchanged state and required feedback. Fill the board, confirm generation is blocked, cancel then confirm discard, and verify recovery.
3. Use a disposable test profile, not an existing player save. After generation, movement, merging, discarding, and milestone completion, wait for save confirmation, then close and reopen across ten trials. If prompted, select the candidate matching the confirmed test state. Compare every saved item, coordinate, milestone, and badge; separately select an older candidate and check that originals remain recoverable. Request to quit while a save is pending and verify the wait-or-quit warning. Distinct states can prompt for a choice even after a normal save. Recovery, retry, and confirmed fresh-start operations preserve backups indefinitely; do not delete existing player backups as part of testing.
4. Using an isolated test profile, exercise initial-save failure, injected save failure, retry failure and success, the possible-loss warning, conservative recovery choice after apparently normal and ambiguous saves, corrupt/unsupported saves, confirmed fresh start, and failed preservation. Confirm no original data is overwritten without a verified copy; record platform limitations.
5. At each of the 20 supported board configurations, measure essential hit targets and verify board/control visibility at the reference display. Measure actual rendered text height and normal-text contrast against the specification. Record results and screenshots as test evidence, not production art.
6. Run ten successful merges with sound enabled; record that all have visible and audible feedback. Conduct five uncoached first-time playtests and record each completion time and success; at least four must finish within five minutes for the criterion to pass.
7. On the identified Windows test device using actual game storage, measure 20 accepted attempts each for generation, movement, and merging from generator activation or completed item release to the first visible response. Ensure valid action preconditions, available queue capacity, and no active save error; do not exclude slow accepted attempts. At least 19 attempts per action must respond within 100 ms. Test queue-full feedback separately. Record individual measurements, device and method; pending feedback must not claim a save succeeded.

### Recorded Windows results — 2026-12-13

- The isolated Godot 4.8 Windows window was 360 × 640. Real mouse spot checks generated a seed, rejected a mismatched drop without changing cells, and merged matching seeds with visible merge feedback.
- Ten isolated, cross-process trials each exercised invalid merge rejection, valid merge feedback, save confirmation, close/reopen, recovery selection when offered, and exact board/progression restoration. All ten passed.
- All ten headless trials confirmed `AudioStreamPlayer.playing`; this does not prove that a person heard the sound. T034 stays open until audible feedback is confirmed.
- Cell and primary-button fonts were increased to meet the intended reference threshold. The updated automated suite passes, but pixel-height measurements must be repeated after the font change before T032 can pass.
- The response-time samples and limitations are recorded in [production status](../../docs/PRODUCTION_STATUS.md). The scripted trials are not human playtests; no completion-time result is claimed.

## Android Verification — Separate Gate

Android SDK platforms/build tools, `adb`, Java, and a configured `Medium_Phone` API 37 AVD are present on this machine. Godot export templates and a project export preset are not present, and no Android export or emulator run has been verified. Once export setup is available, export and install a development build, verify portrait/touch play and offline close/reopen persistence, and repeat the reference-size/readability and 20-attempt-per-action response checks on an identified device. Exercise interruption/recovery within the device's supported test setup. Record device, OS, build, measurements, results, and remaining gaps. Windows success does not imply Android success.
