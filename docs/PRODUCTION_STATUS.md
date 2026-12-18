# Whimsywild Production Status

**As of:** 2026-12-14

**Overall:** The core Moonflower loop (in-board generator, merging, a data-driven request, a soft-currency reward, and save/restore of all of it) is implemented and verified on Windows. Android, human playtesting, and audible-output validation remain unfinished.

## Completed

- Read and checked the project constitution (`v1.0.0`) against permanent Copilot instructions and specialist roles; no material conflict found.
- Confirmed four `.github/agents/` definitions: Studio Director, Asset Producer, Game Engineer, and QA Engineer.
- Confirmed Spec Kit CLI `1.5.0`, the Copilot integration, bundled workflow, PowerShell scripts/templates, and all nine Spec Kit skills are present.
- Drafted a proposed art bible, an initial asset production plan, and a licensing register.
- Created the pending-approval batch structure and generated an original moonflower-chain concept sheet. It has not been integrated into the game.
- Confirmed available tools: web research (`web_search`/`web_fetch`), asset downloads (`curl.exe`/PowerShell web requests), original PNG generation, and basic local image cropping with Windows `System.Drawing`.
- Creative director approved the broad art direction as a working basis, the three chain themes for planning, the character role slots as placeholders, and the estate concept for further design. The sample is retained as a visual reference only.
- Installed official Godot 4.8 stable (standard GDScript build) through WinGet; installer hash verified by WinGet and executable Authenticode signature validated.
- Installed official Godot Tools VS Code extension 2.7.1 and configured its per-user Godot executable path.
- Passed a temporary headless Godot editor startup/quit smoke test; the temporary test project was removed. Setup/research details are in `docs/GODOT_VSCODE_SETUP.md`.
- Built and configured the Godot MCP bridge from reviewed, pinned GitHub source in workspace-root `.mcp.json`. Dependencies were updated to patched versions; the build passed and `npm audit` reported zero vulnerabilities. The config omits the 3D-only tool and sets no auto-approvals.
- Verified MCP stdio handshake, Godot version reporting, and rejection of an unsafe raw GDScript class path without touching the workspace.
- Initialized a native Godot 4.8 2D project with a 720×1280 portrait canvas, compatibility renderer, blank `Node2D` entry scene, generated-file ignores, VS Code tasks, and a debugger launch profile. The director approved portrait defaults on 2026-12-11.
- Marked `art/pending-approval/` as ignored by Godot's resource scanner so unapproved concept art is not imported as game content.
- Validated Godot project import and launched the blank main scene headlessly; both exited successfully.
- Opened the project in the Godot editor after the VS Code reload. The editor window reported `main.tscn - Whimsywild - Godot Engine`, the process was responsive, and Godot's language-server and debugger ports were listening locally on 6005 and 6006.
- Consulted the Asset Producer and documented free 2D production-tool recommendations and three individually licensed asset candidates in `docs/ASSET_RESEARCH.md`. No external assets were downloaded, approved, or integrated.
- Drafted the first Spec Kit feature specification and art brief for the Moonflower merge board in `specs/001-moonflower-merge-board/`. The director reviewed the recommended gameplay defaults on 2026-12-11; gameplay implementation has not started.
- Completed clarification and drafted the implementation plan, research, data model, interface contracts, and validation guide for the Moonflower slice. Save interruption behavior and Android execution remain unverified implementation gates.
- Generated the Moonflower implementation task list and a reviewer-owned gameplay/recovery requirements checklist. The checklist has not yet been reviewed or approved.
- Recorded director decisions on uncertain save recovery, supported board sizes, response-time targets, and grouped milestone state in the feature documents.
- Recorded the director's choice to keep play responsive with ordered pending saves; recovery after ambiguous commit errors remains a verification gate, not a demonstrated guarantee.
- Recorded the director's conservative recovery choice: preserve candidates and offer selection when active slots contain distinct valid states, even after an apparently normal save. This may prompt on normal restarts; platform durability remains unverified.
- Implemented the temporary in-memory board, generator, merging, discard confirmation, placeholder feedback, and normalized pointer input. The director reported that the game rendered and looked good; this is not a full playtest.
- Ran the Godot editor import and the headless test runner: 50 tests passed. The dummy audio driver intermittently reports leaked audio-stream objects at shutdown; actual audible output has not been verified.
- Implemented an isolated persistence foundation with validated snapshots, conservative recovery choices, and an ordered save queue; subsequently connected it to the prototype board.
- Added a regression test and corrected the storage protocol so an interrupted write following selection of an older committed candidate preserves that candidate and its commit. The headless runner passed 72 tests across 11 suites; this does not establish power-loss durability.
- Connected the board to the ordered save queue and recovery dialogs. Ordinary sequential saves no longer create a permanent backup on every action; recovery choices, retries, and confirmed fresh starts still preserve evidence. Existing backups are not deleted.
- Godot editor import succeeded, and 90 tests across 13 isolated suites passed, including board reopening, candidate selection, initial and subsequent save failures, retry, and pending-quit feedback. These tests do not establish device-level power-loss durability or actual mobile usability.
- Added the three ordered goals and persistent Moonflower badge, with action and progress saved together. The headless runner passed 101 tests across 14 suites, including once-only progression, badge survival after discard and reopen, and placeholder goal/celebration text.
- Added responsive placeholder layout, recovery controls, and mouse/touch event parity tests. Removed clipped cell labels and enlarged recovery choices; production artwork remains excluded.
- Hardened the test runner to fail on GDScript runtime errors; a child-process regression test confirms an otherwise passing suite with a runtime error exits unsuccessfully.
- Implemented the core merge gameplay milestone (`specs/003-core-merge-gameplay/`): the generator is now an in-board item (tap to produce a seed, drag to move, never discardable or mergeable); the item catalog is generic (multiple chains plus a `generator` kind); a data-driven chain of three "Visitor" requests paying bronze, silver and gold marks is fulfilled atomically; and the generator, request state, and mark balances are saved with the board and progress in one ordered snapshot (format 2). Format 1 saves migrate deterministically on load and keep matching their commit records. Placeholder items and the test economy values are recorded in `docs/ASSET_REGISTER.md`.
- Added windowed measurement tools (`tools/measure_response.gd`, `tools/measure_text.gd`) and a cross-process close/reopen check (`tools/cross_process_reopen.gd`).

## Core gameplay validation evidence (2026-12-14)

Windows only; details and commands are in `specs/003-core-merge-gameplay/quickstart.md`. This is development evidence, not release or Android certification.

- **Automated:** the headless runner exits 0 with **240 passed, 0 failed across 21 suites**, with no runtime errors (re-run after the sprite integration). The previous baseline was 178 tests in 17 suites. Changing the first request's reward during a mutation check made 14 assertions fail, then it was reverted.
- **Cross-process close/reopen:** 10 of 10 scripted two-process trials restored the exact board, generator, request, balances, and progress (re-run after the marks-tier change). Each showed the existing conservative recovery prompt. Scripted sessions only; no power-loss durability is claimed.
- **Response time:** real 360×640 window, `gl_compatibility`, Radeon RX 9060 XT; generate, move, merge, and reject were each **20/20 within 100 ms** (worst 10.16 ms, re-measured after the sprite integration). Synthetic samples that exclude operating-system input latency.
- **Rendered text:** ink height per line measured from captured 360×640 frames was 14–20 px for the mark counts, status, goal, request text (icon excluded), buttons, and feedback (minimum required 14 px). Item cells now show sprites instead of text, so there is no cell text to measure.
- **Sprite integration (2026-12-14):** the director approved all ten cutouts as prototype sprites after a larger seed and stronger bloom outline. The board cells, marks bar (icon plus count per tier) and the order-panel reward icon now use `assets/sprites/` through `scripts/ui/item_art.gd`, with a text fallback if a file is missing. Frames captured at 360×640 show the generator, seeds, sprouts, blooms and all marks icons clearly with no overlap.
- **Visual inspection:** the full board and controls are visible without scrolling at 360×640.

Known defects not caused by this milestone: the badge feedback reads `earned!.`. The earlier clipped cell labels (`Spro`, `Bloo`) no longer appear because cells show sprites.

## Moonflower validation evidence

The following is development evidence, not release or Android certification. The machine is Windows with an AMD Ryzen 9 9900X and Radeon RX 9060 XT; Godot is 4.8 stable. Automated storage tests use isolated fixtures, not the player's saves.

**Editor import and automated tests:** From the repository root in PowerShell, both commands completed successfully:

```powershell
$Godot = "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.8-stable_win64_console.exe"
& $Godot --headless --editor --path (Get-Location).Path --quit
& $Godot --headless --path (Get-Location).Path --script res://tests/run_tests.gd
```

The runner reported **178 passed, 0 failed across 17 suites**, with no unexpected script errors in the output. The tests include injected save faults and interruptions, FIFO and queue saturation, selected-candidate preservation, progression, input parity, and layout bounds. They do not prove filesystem power-loss durability.

**Windows isolated close/reopen:** Ten headless trials each used a separate temporary application-data profile and two separate Godot processes. Each waited for confirmation, closed, reopened, selected the matching candidate if offered, and compared the full board and milestone/badge state. All 10 restored the expected state. Two trials each covered generation, movement, merging, confirmed discard, and the complete three-merge badge loop. These used scripted session actions, not a physical mouse or a human playthrough. Automated fault tests separately exercise older-candidate preservation and recovery failure.

**Reference layout and visibility:** Automated design-coordinate checks covered all 20 board dimensions and verified the grid plus generator/discard targets were at least 48 by 48 reference pixels and within bounds; they are not a complete rendered-state or recovery-dialog audit. The 360 by 640 Windows view, full board, and recovery choices were visually inspected; a physical mouse spot check is recorded below. Initial pixel sampling found some text below the 14-pixel threshold, prompting the typography adjustment described below. The entire post-change text/state matrix, other aspect ratios, and scaling beyond the reference window remain unverified.

**Contrast:** Calculated foreground/background color ratios were 10.07:1 for main text, 7.47:1 status text, 9.07:1 generator text, 11.44:1 normal feedback, 11.89:1 merge feedback, 9.32:1 rejection feedback, and 5.78:1 disabled text. These are color calculations, not a complete rendered-state contrast audit.

**Windows response, 360 by 640:** With real Godot local storage in an isolated profile, available queue capacity, synthetic generator activation and mouse events, time was measured from activation/release to `RenderingServer.frame_post_draw`. All 20 accepted attempts per action were within 100 ms. Samples in milliseconds:

- Generate: 9.232, 3.178, 3.468, 7.1, 6.812, 7.047, 6.899, 6.855, 6.878, 7.031, 6.832, 6.885, 6.975, 6.944, 6.863, 6.904, 6.912, 6.923, 6.927, 6.935.
- Move: 5.748, 5.827, 5.786, 5.906, 5.715, 5.854, 5.78, 5.776, 5.36, 5.833, 5.732, 5.814, 5.762, 5.678, 5.821, 5.738, 5.617, 5.69, 5.839, 5.668.
- Merge: 5.624, 4.117, 5.308, 5.349, 5.357, 5.237, 5.379, 5.477, 5.575, 5.544, 5.467, 5.272, 5.242, 5.444, 5.491, 4.912, 5.461, 5.285, 5.446, 5.438.

These are synthetic Windows measurements, not physical-input latency or Android results. Queue saturation is covered separately by automated tests.

**Windows mouse and end-to-end trials (2026-12-13):** In the isolated 360 × 640 Windows game window, a real mouse click generated a seed and displayed the result; a mismatched drop left the board unchanged and showed “NOT MERGED”; a valid seed merge showed the sprout and “MERGE!” feedback. The board and primary controls were visible at this reference size. These were spot checks, not a complete uncoached playthrough or a recheck of all 20 dimensions.

Ten separate, isolated cross-process trials each tested an invalid seed-on-sprout merge (unchanged board and rejection label), a valid seed merge (merge label and `AudioStreamPlayer.playing`), save confirmation, process close/reopen, recovery selection when offered, and exact board/progression restoration. All 10 trials passed. These were headless checks: the audio stream was started, but audible output was not established.

**Text-height follow-up:** Pixel sampling of retained 360 × 640 screenshots found some item labels with 12 strongly matching text rows and the generator/discard labels with 13, with an additional antialiased edge in some samples. The recovery “Quit” choice also measured below 14 strongly matching rows. To address these borderline labels, cell, generator, and discard font sizes were raised to 42 design pixels; recovery choices now use 42 for multiline candidates and 48 for single-line actions, with taller candidate buttons. The updated project import and all 178 tests pass, including text-fit and target-bound checks. Actual rendered pixel heights have **not yet been remeasured after this change**, so the 14-pixel requirement is not claimed as passed. Contrast values below are calculated colors, not a complete rendered-state audit.

**Android readiness:** Android tooling has since appeared on this machine: Android SDK platforms 36.1 and 37.0, build tools 36.0.0/36.1.0/37.0.0, `adb` 37.0.3, and Android Studio’s bundled OpenJDK 25.0.4.1 are present. A `Medium_Phone` API 37 AVD and system image are configured, but the emulator is not running. Godot 4.8 export templates are absent and this project has no Android export preset. No Android export or offline device/emulator, touch, readability, response, or interruption test has been performed; T036 remains blocked pending export setup and actual execution.

**Artwork:** `art/pending-approval/.gdignore` exists. A search of project configuration, scenes, scripts, and game data found no pending-art references. No new artwork was integrated; licensing and director approval remain separate gates.

## Pending creative approvals

- **G1 Nursery hub style and backdrop:** batch `018-nursery-hub-style` is prepared under pending approval. It contains a backdrop preview, a courtyard-neglected vignette, and a contact sheet. No image is integrated.

0. **Art batches 002 and 003 are approved and integrated as prototype sprites** (2026-12-14). Still open before any release: hand-finishing the cutouts, and a rights review of the generated output.
0. **Core gameplay milestone decisions** (see `specs/003-core-merge-gameplay/`): the marks economy (bronze, silver and gold marks, "Visitor" requests: Bloom → 4 bronze; Sprout×2 + Bloom → 3 silver; Bloom×3 → 1 gold), and whether the loop needs further requests or tier conversion before the next milestone. All values are placeholders, not approved design or economy.
1. **Final visual identity:** exact palette values and production design details remain open; current direction is approved only as a working basis.
2. **Chain details:** Moonflower gameplay tiers have been reviewed for the first slice; production designs remain open. Other approved themes need exact item tiers and gameplay defined before production.
3. **Characters:** role slots are approved as placeholders; names, personalities, and designs remain undecided.
4. **Estate:** concept is approved for further design; layout, landmarks, and final scene perspective remain open.
5. **Sample batch:** retained as a visual reference only. Rights are unverified, and it is not production-ready or cleared for commercial use.

## Blockers and capability limits

- **Recovery backups:** preservation creates non-overwriting directories for recovery, retry, and confirmed fresh-start events. These backups are not automatically deleted, so repeated recovery events can still consume storage.
- **Persistence limitations:** injected storage and scripted reopen tests do not prove power-loss durability, real-device interruption behavior, or Android filesystem behavior. Recovery dialogs and close/reopen behavior still need manual and platform validation.
- **VS Code language/debugger integration not yet confirmed end-to-end:** Godot's editor is open and its LSP/DAP ports are listening, but a VS Code language-server connection or debugger session has not been tested.
- **No dedicated image editor or image CLI found:** basic crops work, but fine retouching, alpha cleanup, sprite-sheet authoring, and production export checks are not yet available as a dedicated workflow. The Asset Producer recommends Krita for painted work, with Inkscape and ImageMagick as optional helpers.
- **Changes awaiting review:** the repository is on `main` and has existing commits; current feature documentation includes uncommitted changes.
- **Generated-art rights not cleared:** the tool's applicable terms have not been independently assessed; do not integrate the sample.
- **First slice incomplete:** the 14-pixel rendered-text requirement now has a measurement for the main HUD text (above) but not for item-cell labels, audible output still needs human confirmation, five uncoached playtests are unavailable, and Android export/device validation has not run.
- **Core gameplay milestone gates still open:** no Android export preset, templates, or device/emulator run; no unassisted human 10-minute playthrough (SC-001); no physical mouse or touch spot check of the new build; the generator and Moonflower items now use the approved prototype sprites (generated art, rights not reviewed, not hand-finished); the request chain ends with the third request until more are authored.

## Next milestones

1. Confirm the Godot Tools LSP/debugger connection from VS Code.
2. Develop exact chain tiers, character concepts, estate layout, and final palette details for creative review.
3. Resolve image-editing and rights-review gaps before production asset work.
4. Prepare the first production-quality asset batch under `art/pending-approval/` and submit it for separate approval.
5. Complete T032’s rendered-text/state matrix, T034’s audible-output check, T035’s five first-time playtests, and T036’s Android export/device run. T032/T034 remain partial; T035 is unmet; T036 is blocked. The gameplay/recovery checklist remains reviewer-owned and unchecked.
