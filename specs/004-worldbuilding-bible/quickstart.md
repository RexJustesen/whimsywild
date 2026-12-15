# Phase 1 Validation Guide

This guide validates the future implementation. It does not describe or start implementation work.

## Prerequisites

- Godot 4.8 stable installed.
- Repository dependencies restored.
- Existing Windows and headless test commands available.
- The implementation is on a feature branch and no pending-approval assets are referenced as production resources.

## 1. Validate editor registration

After adding any new `class_name` scripts:

```powershell
$Godot = "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.8-stable_win64_console.exe"
& $Godot --headless --editor --path (Get-Location).Path --quit
```

Expected: editor import exits successfully and all new class names are registered.

## 2. Run content validation

```powershell
& $Godot --headless --path (Get-Location).Path --script res://tests/run_tests.gd
```

Expected: content catalogs are loaded, ID uniqueness passes, and no runtime script errors occur.

## 3. Verify one complete dimension slice

1. Start from a fresh format 3 save.
2. Enter Verdant Hollow.
3. Place or activate its dimension-appropriate generator.
4. Generate, merge, and fulfill a valid visitor request.
5. Complete or advance the first narrative scene.
6. Leave Verdant Hollow.
7. Return to the nursery.
8. Return to Verdant Hollow.

Expected:
- The dimension board is exact and persistent.
- No other dimension item is generated unless explicitly allowed.
- The active story scene and quest state survive.
- The save is one atomic snapshot transaction.

## 4. Verify format migration

1. Create an isolated format 2 fixture.
2. Load it into the format 3 snapshot validator.
3. Verify the existing board, generator, order, economy, and progress remain unchanged.
4. Verify format 3 initializes dimension, nursery, narrative, and collectible state.
5. Save and reopen the migrated state.

Expected:
- Format 2 source is preserved.
- Migration does not duplicate rewards or milestones.
- Recovery prompts and integrity behavior remain conservative.

## 5. Verify cross-content references

Run the content registry suite and confirm:
- No duplicate IDs across dimensions, characters, scenes, plants, items, quests, or collectibles.
- Every character belongs to a known dimension or nursery.
- Every plant has a native dimension and merge-chain source.
- Every dimension has a known unlock structure.
- Every story reference points to an existing character and scene.
- Every order and quest references known item IDs.
- Every asset entry uses an approved production path if `integrated` or `validated`.

## 6. Verify missing artwork

Run the asset contract suite with one missing asset fixture.

Expected:
- The missing approved asset is reported explicitly.
- Text or a previously approved placeholder fallback is used.
- Pending, generated, or awaiting-review assets cannot be used as production resources.

## 7. Verify mobile layout

Open at 360x640 reference coordinates and complete one dimension travel, dialogue advance, merge, and order flow.

Expected:
- No horizontal scroll.
- Essential board, HUD, travel, dialogue, and controls remain visible.
- Text remains readable and portrait touch behavior matches mouse behavior.

## 8. Verify save interruption

Use existing injected save fault and cross-process reopen tests, extending them with dimension, quest, narrative, and nursery state.

Expected:
- One snapshot restores the entire state or a valid conservative candidate.
- No partial dimension, quest, reward, or nursery state is committed.
- A failed save pauses mutations and offers retry or truthful quit feedback.
