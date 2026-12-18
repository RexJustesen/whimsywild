# Living Nurseries Release Validation Packet

**Status:** Prepared 2026-12-17; implementation complete, external release gates remain open.

## Automated Evidence

- Full headless suite: 62 suites, 1040 passed, 0 failed.
- Content validation: `CONTENT OK`; 76 assets registered.
- Cross-process reopen: 10/10 final trials passed.
- G1-G4 hub art: approved and integrated as generated prototype art.
- Resident art: Hortense and Burdock approved and integrated as generated prototype art.
- Real-window response: 20/20 for generate, move, merge and reject within 100 ms.
- Reopening, save queue, introduction, hub, effect and layout suites pass.

## T075 Migration Backup Gate

The dated backup at `%APPDATA%\Godot\app_userdata\Whimsywild\_backup_save_2026-12-15` exists.
It was copied to a temporary folder and the source/copy SHA-256 hashes matched for every file.
The original backup and live profile were not modified.

Remaining:

- Load the copied save through Save Format 4/5 in an isolated profile.
- Confirm every Verdant board, Marks balance, story, upgrade and tray value survives.
- Confirm exactly the Nursery slice and hub introduction state are added.
- Record the exact result in `docs/PRODUCTION_CHANGELOG.md`.

Do not run this task against the live profile.

## T078 Onboarding Playtest Gate

Recruit 10 representative first-time testers. Use an isolated or fresh profile for each tester.
Give no instruction beyond the opening and gameplay UI.

Record for each tester:

- Time to first goal understanding.
- Whether the tester states the first goal.
- Whether the tester explains that Marks are earned and used for upgrades.
- Whether the tester explains that the bottom-right board icon opens the merge board.
- Confusions, missed controls and dead ends.

Pass condition: at least 8 of 10 meet all three understanding checks within 10 minutes.

## T080 Rights Gate

Generated hub and resident art remains `license_status: unreviewed`.

Remaining:

- Independently review the applicable generated-output terms.
- Record commercial-use, redistribution and modification permission.
- Document creator/tool provenance and any attribution requirements.
- Obtain final director rights sign-off.

No release claim is permitted until this gate is complete.
