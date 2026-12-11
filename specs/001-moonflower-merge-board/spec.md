# Feature Specification: First Playable Slice — Moonflower Merge Board

**Feature Branch**: Not created; feature directory is `001-moonflower-merge-board`  
**Created**: 2026-12-11  
**Status**: Draft — gameplay defaults reviewed; ready for clarification or planning  
**Input**: First playable portrait 2D Moonflower merge experience with local persistence and a separate art approval pipeline.

## Clarifications

### Session 2026-12-11

- Q: If the game cannot save a player's latest action, how should play continue? → A: Pause board changes; offer retry or quit with a warning that unsaved progress will be lost. The later clarification below changes the warning to “may be lost.”
- Q: If the game cannot load a player's existing save, should it offer a way to start a new game? → A: Offer retry, quit, or a confirmed new game after safely preserving the existing save.
- Q: How should uncertain save recovery work? → A: Preserve both versions and offer a choice when uncertainty is detected; warn that recent progress may be lost.
- Q: What board dimensions should the slice support? → A: Three through six columns and three through seven rows, with five by six as the default.
- Q: What responsiveness target should the slice meet? → A: First visible response within 100 milliseconds for at least 95% of 20 attempts per action on each identified test device.
- Q: How should the three goal states be recorded? → A: Together in one grouped record, with the badge saved separately.
- Q: How should play continue while a save is in progress? → A: Keep playing while saves are processed in order; show pending progress and pause further moves if saving fails.
- Q: What if successful and failed saves cannot be distinguished after reopening? → A: Preserve both candidates and offer a choice even when this may prompt on normal restarts; choosing an older candidate need not restore the last confirmed state.

## User Scenarios & Testing *(mandatory)*

### User Story 1 — Grow a Moonflower (Priority: P1)

As a player, I generate seeds, move them around a portrait board, and combine matching items into a fully grown Moonflower.

**Why this priority**: This proves the central merge interaction before the game expands.

**Independent Test**: From a new game, generate four seeds and merge them into two sprouts, then merge those sprouts into one bloom. Verify the cell contents and visible feedback at each step.

**Acceptance Scenarios**:

1. **Given** a free board cell and board changes are allowed, **When** I tap the generator, **Then** one seed appears in the first empty cell in row-major order.
2. **Given** a movable item and an empty cell, **When** I drag the item onto that cell, **Then** it moves there and its original cell becomes empty.
3. **Given** two separate matching non-final-tier items, **When** I drag one onto the other, **Then** both inputs are replaced by one next-tier item in the destination cell, the source becomes empty, visible success feedback plays, and audible success feedback plays when sound is enabled.
4. **Given** items of different tiers, two final-tier blooms, or a destination outside the board, **When** I attempt to combine or drop an item there, **Then** the item returns to its original cell, neither item changes, and I receive visible rejection feedback.
5. **Given** a full board and board changes are allowed, **When** I tap the generator, **Then** no item is generated or lost, and I receive a clear board-full message.
6. **Given** a selected item, **When** I choose discard and confirm, **Then** that item is removed and its cell becomes empty. Cancelling leaves the board unchanged.

### User Story 2 — Resume my progress (Priority: P1)

As a player, I can close and reopen the game and continue with a recoverable board and milestones without an internet connection.

**Why this priority**: Reliable, local-first progress is essential for the short mobile sessions required by the constitution.

**Independent Test**: Generate, move, merge, discard, and complete a milestone; after each action's save is confirmed, close and reopen the game, select that state if prompted, and compare the board and milestone state with the confirmed state.

**Acceptance Scenarios**:

1. **Given** one distinct valid recoverable player state and no evidence of an invalid or interrupted newer save, **When** I reopen the game, **Then** every item and milestone is restored from that state.
2. **Given** there is no save on first launch, **When** the game starts, **Then** the board and milestones start in their initial state, which must be saved successfully before board changes are enabled.
3. **Given** a save that is corrupt, incompatible, or cannot be read, **When** I open the game, **Then** I am told that progress could not be loaded and can retry, quit, or request a new game. Starting a new game requires confirmation and preservation of the existing save.
4. **Given** an action cannot be saved, **When** the failure occurs, **Then** board changes are paused, the failed and later pending changes remain available for retry while the game stays open, and I am told that recent progress may be lost if I quit.
5. **Given** saving has failed, **When** I retry, **Then** successful retry resumes board play and continues processing any remaining pending changes in order; another failure keeps board changes paused and leaves retry and quit available.
6. **Given** I request a new game after a load failure, **When** the existing save cannot be preserved, **Then** I am told why a new game cannot start, the existing save remains untouched, and I can retry or quit.
7. **Given** two distinct valid recoverable player states exist in the active save slots, **When** I reopen the game, **Then** I can choose either candidate even if no error is visible or a candidate lacks a valid commit record; relevant originals are preserved before play resumes. The game does not claim either candidate was confirmed or label one older without evidence.
8. **Given** a save is pending and capacity remains, **When** I make another valid move, **Then** I receive prompt feedback and both changes are saved in their original order.
9. **Given** the pending-save queue is full, **When** I attempt another board change, **Then** the board remains unchanged and I receive clear saving-in-progress feedback until capacity becomes available.
10. **Given** progress is still pending, **When** I request to quit, **Then** I am warned that recent progress may be lost and can wait for saving or quit anyway.
11. **Given** the initial state cannot be saved, **When** the failure is reported, **Then** board changes remain disabled and I can retry or quit.

### User Story 3 — See a small, meaningful goal (Priority: P2)

As a player, I can see what to do next, receive recognition as I progress, and understand when the first slice is complete.

**Why this priority**: A short, clear objective loop makes the core mechanic understandable without quests, currency, or dialogue.

**Independent Test**: Start a new game, follow the three visible milestones to obtain a bloom, wait for the final save to be confirmed, and select that state if recovery choice is offered; verify each completion is recorded once and the final reward remains visible after reopening.

**Acceptance Scenarios**:

1. **Given** a new game, **When** I view the board, **Then** I see the next goal: generate a seed.
2. **Given** I generate a seed, **When** the action completes, **Then** the first milestone is marked complete and the next goal is to merge two seeds.
3. **Given** I merge two seeds, **When** the action completes, **Then** the second milestone is marked complete and the next goal is to merge two sprouts.
4. **Given** I merge two sprouts into a bloom, **When** the action completes, **Then** the final milestone awards a Moonflower completion badge in the current state and shows celebratory feedback; no board cell is required for the badge.
5. **Given** a milestone is complete, **When** I repeat its action, **Then** it remains complete and its reward is not duplicated. After reopening, the restored state reflects the player's selected candidate, or the sole valid state when no choice is needed.

### User Story 4 — Read and operate the board on a phone (Priority: P2)

As a player, I can understand and interact with the board in portrait orientation on a mobile-sized display, and evaluate the prototype on Windows.

**Why this priority**: The first slice must be practical to test without compromising its Android-first destination.

**Independent Test**: Run the Windows prototype in a portrait window representing a 360 × 640 logical-pixel phone display; confirm the whole board, generator, milestone, and discard controls are visible, readable, and operable without horizontal scrolling.

**Acceptance Scenarios**:

1. **Given** the game starts, **When** it is displayed, **Then** the play area is portrait and contains the full board and essential controls.
2. **Given** the reference 360 × 640 logical-pixel portrait display, **When** I interact using touch-equivalent input, **Then** interactive targets are at least 48 × 48 logical pixels and no essential action requires horizontal scrolling.
3. **Given** a Windows test session, **When** I use a mouse to generate and drag items, **Then** it follows the same rules as touch input.
4. **Given** an identified test device, **When** I generate, move, or merge an item, **Then** the first visible response meets the timing criterion in SC-009 without falsely claiming that an unfinished save succeeded.

### Edge Cases

- Dropping an item onto its own cell cancels the drag without triggering a merge or changing state.
- Releasing outside the board, cancelling a drag, or losing focus during a drag restores the item to its original cell.
- A full board never consumes a generation attempt; the player can merge a valid pair or explicitly discard an item to make space. The generator is outside the grid and cannot be discarded.
- Discarding a final-tier bloom is allowed only after confirmation; the completion badge remains earned in the current state and subsequent play. A player can generate more seeds and rebuild the chain; a deliberately selected older recovery candidate may predate the badge.
- When a requested board configuration is invalid, an existing save has an unsupported version, or a saved item references an unknown ID or invalid cell, report a clear error and preserve existing save data rather than silently resetting or dropping content.
- A failed or interrupted save must not silently replace the last valid save with partial state; if progress cannot be saved, warn the player.
- After a failed save, quitting may lose recent changes; the previous valid save must remain intact. While saving remains unsuccessful, no further board changes are allowed.
- After a load failure, a new game must not overwrite the existing save unless the player confirms and an exact recoverable copy of the existing save has been preserved. If preservation fails, report the failure and block the new game.
- If an error is reported after a write may have reached storage, a valid newer version is not proof that the save operation was confirmed. Preserve identifiable candidates and offer a recovery choice when uncertainty can be detected; do not claim that every such uncertainty is detectable until verified.
- The approved conservative rule treats two distinct valid player states in the active save slots as potentially ambiguous even after an apparently normal save or when a valid snapshot lacks a valid commit record. Offer the choice on reopening without asserting which was last confirmed; this may occur on normal restarts.
- Pending changes may be lost if the game closes before they are saved; clearly distinguish pending from confirmed progress. Warn on a quit request while saving is pending; an operating-system interruption may not allow a warning. If a save fails, retain its snapshot and later pending snapshots in memory for ordered retry while the game remains open.
- When display sizes or aspect ratios differ from the reference, keep the full board and essential controls visible; verify the reference readability criteria explicitly rather than assuming all devices are equivalent.

## Requirements *(mandatory)*

### Functional Requirements

Normal board-action outcomes apply only while board changes are allowed. An active save failure or a full save queue takes precedence over normal action feedback and prevents mutation.

- **FR-001**: The game MUST launch in portrait, strictly 2D, with the entire playable board and essential controls visible.
- **FR-002**: The default board MUST have five columns and six rows of cells; board dimensions MUST be configurable before a new game from three through six columns and three through seven rows, inclusive. Each cell MUST contain at most one item, and the generator MUST occupy no board cell. A player-facing size menu is not required.
- **FR-003**: The Moonflower chain MUST contain exactly three tiers: `moonflower_seed` (seed), `moonflower_sprout` (potted sprout), and `moonflower_bloom` (flowering plant). The bloom is the final tier.
- **FR-004**: When board changes are allowed and a cell is free, a single persistent generator outside the board MUST create one seed per tap in the first available cell, scanning left to right then top to bottom. Generation MUST have no energy cost, cooldown, timer, or currency in this slice.
- **FR-005**: The player MUST be able to drag an item to an empty cell or onto another item using touch and equivalent mouse input.
- **FR-006**: Dropping an item onto an identical item of a non-final tier MUST consume both inputs and place exactly one item of the next tier in the target cell. The source cell MUST become empty.
- **FR-007**: Drops onto different tiers, final-tier pairs, the source cell, or invalid targets MUST NOT change board contents. Invalid destinations MUST return the item to its source; invalid merge attempts MUST display rejection feedback.
- **FR-008**: Successful merges MUST provide visible feedback distinct from invalid-merge feedback and audible feedback when sound is enabled, as required by the constitution. Visual feedback MUST NOT depend on color alone.
- **FR-009**: When board changes are allowed but no empty cell exists, generation MUST be rejected without changing the board and a board-full message MUST be displayed. Queue saturation and save failure MUST instead show their respective saving or error feedback.
- **FR-010**: The player MUST be able to select any board item and discard it only after confirmation; cancelling MUST leave it unchanged. The generator and earned badge MUST NOT be discardable.
- **FR-011**: The game MUST show three ordered milestones: generate a seed, merge two seeds, and merge two sprouts. It MUST mark each complete exactly once within the current save history; completing the final milestone MUST award one persistent completion badge that consumes no cell and show celebratory feedback. A deliberately selected older recovery candidate may predate a milestone or badge.
- **FR-012**: Before enabling board changes in a new game, the game MUST save its initial state; failure MUST disable board changes and offer retry or quit. Thereafter, it MUST reserve capacity before an accepted generation, move, merge, discard, or milestone change and queue a separate local snapshot of board dimensions, item IDs and occupied cells, milestone state, badge state, and save-format version. A milestone and the action that triggers it form one snapshot. The queue holds at most 32 pending snapshots total, including the one being written; this is an internal limit, not a player setting. Snapshots MUST be saved in action order, and the interface MUST distinguish pending from confirmed progress. While queue capacity remains, pending saving MUST NOT prevent another valid board action. When capacity is exhausted, additional board changes MUST be refused without mutation and the player MUST receive saving-in-progress feedback until capacity returns. On a quit request while progress is pending, the game MUST warn that recent progress may be lost and offer waiting or quitting anyway; an operating-system interruption may not permit a warning. Reloading MUST restore the sole valid recoverable player state when there is no evidence of an invalid or interrupted newer save; otherwise it MUST follow FR-013's recovery behavior without requiring an account or network.
- **FR-013**: Save and load failures MUST be communicated to the player. A failed write, corrupt or incompatible save, unknown item ID, or invalid saved board state MUST NOT silently overwrite the last valid save or silently reset progress. After a failed save, the game MUST pause board changes, retain the failed and later pending snapshots in memory while the game remains open, offer retry or quit, and warn that quitting may lose recent progress. A successful retry MUST resume board play and continue the remaining snapshots in order; another failure MUST keep board changes paused and leave retry and quit choices available. On reopening, if the active slots contain two distinct valid player states, the game MUST offer the player a choice between candidates even when no error is visible or one valid snapshot lacks a valid commit record; it MUST NOT label either as last confirmed or describe their relative age without evidence. It MUST report damaged or inconsistent metadata and preserve relevant originals before any write that could overwrite them. After a recovery choice, it MUST verify those copies before resuming board changes and restore the chosen candidate. This choice may appear on normal restarts, and the chosen state need not be the last confirmed state. After a load failure, the game MUST offer retry, quit, or a new game; starting a new game MUST require confirmation and an exact recoverable copy of the existing save. If preservation fails, the game MUST explain the failure, leave the originals untouched, and block the operation.
- **FR-014**: Item tiers and merge relationships MUST be data-driven using stable IDs; board rules, progression, persistence, and presentation MUST be modular and independently testable.
- **FR-015**: The prototype MUST run on Windows with mouse input and be designed for Android touch and offline operation. Android device/export verification is a separate acceptance activity and MUST NOT be claimed until performed.
- **FR-016**: Prototype visuals MUST use temporary, clearly identifiable placeholders and MUST NOT integrate unapproved production artwork, including the existing reference-only Moonflower concept.
- **FR-017**: The separate [Moonflower art brief and asset-production plan](moonflower-art-brief.md) MUST cover the generator and all three tiers. New artwork MUST initially be staged under `art/pending-approval/<batch-id>/` with individual previews, a contact sheet, manifest, and source/license information; production integration requires explicit director approval.
- **FR-018**: At a 360 × 640 logical-pixel portrait reference display, for every supported board configuration, essential controls MUST have at least 48 × 48 logical-pixel hit targets, ordinary text MUST render at least 14 logical pixels high, and normal text MUST achieve at least 4.5:1 contrast against its immediate background. The board and essential controls MUST be visible without horizontal scrolling.
- **FR-019**: Important gameplay and save rules MUST have automated tests covering generation, movement, valid and invalid merges, cell exclusivity, full-board handling, discard confirmation, milestone uniqueness, save/load failures, and preservation failure before starting a new game.
- **FR-020**: Generation, movement, and merging MUST meet SC-009's first-visible-response target. A response shown while saving MUST NOT falsely claim that the save has succeeded.

### Key Entities

- **Board**: Configured dimensions and a set of cells, each either empty or occupied by exactly one item.
- **Moonflower item definition**: Stable ID, display name, tier, and next-tier relationship, or final-tier status.
- **Generator**: A fixed, non-cell-consuming control that produces the first tier.
- **Milestone and badge**: Ordered goal completion states and a single non-cell-consuming completion reward.
- **Save**: Versioned local record of board configuration, item locations and IDs, milestone states, and badge state.
- **Art batch**: Artwork source files, previews, contact sheet, provenance, usage rights, and director approval state.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: In 10 consecutive new-game trials, the player can generate four seeds, perform three valid merges, and obtain exactly one bloom without an overlapping cell.
- **SC-002**: In 100% of tested invalid drops, full-board generation attempts, cancelled discards, and final-tier merge attempts, the original board contents remain unchanged.
- **SC-003**: In 10 close-and-reopen trials covering generation, movement, merging, discarding, and milestone completion, wait for save confirmation before closing and select that state if a recovery choice appears; all restored board cells and milestone/badge states must match the confirmed snapshot. Separately test that choosing an older candidate restores that candidate while preserving the originals.
- **SC-004**: At the 360 × 640 logical-pixel reference display, for all 20 supported board configurations, every essential control meets the 48 × 48 minimum hit target, ordinary text meets the 14-pixel minimum, text contrast meets 4.5:1, and all essential controls are visible without horizontal scrolling.
- **SC-005**: In a Windows desktop test, the game opens in portrait and a tester can complete the three milestones using only a mouse. The same rules support touch input; Android execution remains unverified until separately tested.
- **SC-006**: At least 4 of 5 first-time playtesters, without coaching, can identify the next goal and complete the seed-to-bloom loop within five minutes. Record the sample size and results rather than claiming success before testing.
- **SC-007**: Every proposed production-art batch has an individual preview for each asset, a contact sheet, provenance and rights information, and an explicit recorded director decision before production integration.
- **SC-008**: In 10 successful merge trials with sound enabled, every merge produces both visible and audible feedback.
- **SC-009**: On each identified test device, at least 19 of 20 accepted attempts for each of generation, movement, and merging show a first visible response within 100 milliseconds. Use valid action preconditions with queue capacity available, actual game storage, and no active save error; do not exclude slow accepted attempts. Measure from generator activation or completed item release to the first visible response; save completion may follow. Test queue-full feedback separately; a rejected action cannot count toward this threshold. Report Windows and Android results separately, and do not claim Android results without an actual target.

## Assumptions

- **Director-reviewed gameplay defaults (2026-12-11)**: Five-by-six default board, configurable within three to six columns and three to seven rows; three tiers; free, unlimited seed generation with the generator outside the board; full-board recovery through confirmed discard; and three ordered milestones with a completion badge and celebratory feedback.
- The project currently has a blank Godot 4.8 2D scene and a 720 × 1280 portrait viewport; it has no merge gameplay, save system, or existing player save to migrate.
- Godot 4 and GDScript are project constraints; the slice remains local-first and must not execute arbitrary downloaded scripts.
- Generator placement is fixed outside the board. The starting board is empty, the first milestone is active, and no completion badge is awarded initially.
- Completing a milestone and its triggering action are treated as one logical save state; if saving fails, the player is notified and the prior valid save remains recoverable.
- Placeholder visuals are temporary and do not imply approval of the visual style or any new artwork. The existing pending Moonflower concept is a visual reference only and has unverified usage rights.
- Image generation has previously produced actual concept files in `art/pending-approval/001-moonflower-concept/`; .NET image cropping is available. Krita, Inkscape, and ImageMagick were not detected, and no external art editor is required merely to create a new concept, although production-quality cleanup/export and rights review remain unresolved.
- The permanent estate, additional chains, characters/dialogue, live events, accounts, multiplayer, advertisements, monetization, and complex quests are out of scope.
- This specification and the art brief/plan do not themselves create artwork or authorize implementation.
