# Feature Specification: First Playable Slice — Moonflower Merge Board

**Feature Branch**: Not created; feature directory is `001-moonflower-merge-board`  
**Created**: 2026-12-11  
**Status**: Draft — gameplay defaults proposed for creative-director review  
**Input**: First playable portrait 2D Moonflower merge experience with local persistence and a separate art approval pipeline.

## User Scenarios & Testing *(mandatory)*

### User Story 1 — Grow a Moonflower (Priority: P1)

As a player, I generate seeds, move them around a portrait board, and combine matching items into a fully grown Moonflower.

**Why this priority**: This proves the central merge interaction before the game expands.

**Independent Test**: From a new game, generate four seeds and merge them into two sprouts, then merge those sprouts into one bloom. Verify the cell contents and visible feedback at each step.

**Acceptance Scenarios**:

1. **Given** a free board cell, **When** I tap the generator, **Then** one seed appears in the first empty cell in row-major order.
2. **Given** a movable item and an empty cell, **When** I drag the item onto that cell, **Then** it moves there and its original cell becomes empty.
3. **Given** two separate matching non-final-tier items, **When** I drag one onto the other, **Then** both inputs are replaced by one next-tier item in the destination cell, the source becomes empty, and a visible success response plays.
4. **Given** items of different tiers, two final-tier blooms, or a destination outside the board, **When** I attempt to combine or drop an item there, **Then** the item returns to its original cell, neither item changes, and I receive visible rejection feedback.
5. **Given** a full board, **When** I tap the generator, **Then** no item is generated or lost, and I receive a clear board-full message.
6. **Given** a selected item, **When** I choose discard and confirm, **Then** that item is removed and its cell becomes empty. Cancelling leaves the board unchanged.

### User Story 2 — Resume my progress (Priority: P1)

As a player, I can close and reopen the game and continue with the same board and milestones without an internet connection.

**Why this priority**: Reliable, local-first progress is essential for the short mobile sessions required by the constitution.

**Independent Test**: Generate, move, merge, discard, and complete a milestone; after each successful action, close and reopen the game and compare the board and milestone state with the state immediately before closing.

**Acceptance Scenarios**:

1. **Given** an existing valid save, **When** I reopen the game, **Then** every item remains in its saved cell and completed milestones remain completed.
2. **Given** there is no save on first launch, **When** the game starts, **Then** the board and milestones start in their initial state.
3. **Given** a save that is corrupt, incompatible, or cannot be read, **When** I open the game, **Then** I am told that progress could not be loaded and the existing save is not silently overwritten.
4. **Given** an action cannot be saved, **When** the failure occurs, **Then** I am notified that progress is at risk rather than shown a false success.

### User Story 3 — See a small, meaningful goal (Priority: P2)

As a player, I can see what to do next, receive recognition as I progress, and understand when the first slice is complete.

**Why this priority**: A short, clear objective loop makes the core mechanic understandable without quests, currency, or dialogue.

**Independent Test**: Start a new game, follow the three visible milestones to obtain a bloom, and verify that each completion is recorded once and the final reward remains visible after reopening.

**Acceptance Scenarios**:

1. **Given** a new game, **When** I view the board, **Then** I see the next goal: generate a seed.
2. **Given** I generate a seed, **When** the action completes, **Then** the first milestone is marked complete and the next goal is to merge two seeds.
3. **Given** I merge two seeds, **When** the action completes, **Then** the second milestone is marked complete and the next goal is to merge two sprouts.
4. **Given** I merge two sprouts into a bloom, **When** the action completes, **Then** the final milestone awards a permanent-in-this-slice Moonflower completion badge; no board cell is required for the badge.
5. **Given** a milestone is complete, **When** I repeat its action or reopen the game, **Then** it remains complete and its reward is not duplicated.

### User Story 4 — Read and operate the board on a phone (Priority: P2)

As a player, I can understand and interact with the board in portrait orientation on a mobile-sized display, and evaluate the prototype on Windows.

**Why this priority**: The first slice must be practical to test without compromising its Android-first destination.

**Independent Test**: Run the Windows prototype in a portrait window representing a 360 × 640 logical-pixel phone display; confirm the whole board, generator, milestone, and discard controls are visible, readable, and operable without horizontal scrolling.

**Acceptance Scenarios**:

1. **Given** the game starts, **When** it is displayed, **Then** the play area is portrait and contains the full board and essential controls.
2. **Given** the reference 360 × 640 logical-pixel portrait display, **When** I interact using touch-equivalent input, **Then** interactive targets are at least 48 × 48 logical pixels and no essential action requires horizontal scrolling.
3. **Given** a Windows test session, **When** I use a mouse to generate and drag items, **Then** it follows the same rules as touch input.

### Edge Cases

- Dropping an item onto its own cell cancels the drag without triggering a merge or changing state.
- Releasing outside the board, cancelling a drag, or losing focus during a drag restores the item to its original cell.
- A full board never consumes a generation attempt; the player can merge a valid pair or explicitly discard an item to make space. The generator is outside the grid and cannot be discarded.
- Discarding a final-tier bloom is allowed only after confirmation; the completion badge, once earned, remains earned. A player can generate more seeds and rebuild the chain.
- When a requested board configuration is invalid, an existing save has an unsupported version, or a saved item references an unknown ID or invalid cell, report a clear error and preserve existing save data rather than silently resetting or dropping content.
- A failed or interrupted save must not silently replace the last valid save with partial state; if progress cannot be saved, warn the player.
- When display sizes or aspect ratios differ from the reference, keep the full board and essential controls visible; verify the reference readability criteria explicitly rather than assuming all devices are equivalent.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The game MUST launch in portrait, strictly 2D, with the entire playable board and essential controls visible.
- **FR-002**: The default board MUST have five columns and six rows of cells; board dimensions MUST be configurable before a new game. Each cell MUST contain at most one item, and the generator MUST occupy no board cell.
- **FR-003**: The Moonflower chain MUST contain exactly three proposed tiers: `moonflower_seed` (seed), `moonflower_sprout` (potted sprout), and `moonflower_bloom` (flowering plant). The bloom is the final tier.
- **FR-004**: A single persistent generator outside the board MUST create one seed per tap in the first available cell, scanning left to right then top to bottom. Generation MUST have no energy cost, cooldown, timer, or currency in this slice.
- **FR-005**: The player MUST be able to drag an item to an empty cell or onto another item using touch and equivalent mouse input.
- **FR-006**: Dropping an item onto an identical item of a non-final tier MUST consume both inputs and place exactly one item of the next tier in the target cell. The source cell MUST become empty.
- **FR-007**: Drops onto different tiers, final-tier pairs, the source cell, or invalid targets MUST NOT change board contents. Invalid destinations MUST return the item to its source; invalid merge attempts MUST display rejection feedback.
- **FR-008**: Successful merges MUST provide visible feedback distinct from invalid-merge feedback. Feedback MUST NOT depend on color alone.
- **FR-009**: When no empty cell exists, generation MUST be rejected without changing the board and a board-full message MUST be displayed.
- **FR-010**: The player MUST be able to select any board item and discard it only after confirmation; cancelling MUST leave it unchanged. The generator and earned badge MUST NOT be discardable.
- **FR-011**: The game MUST show three ordered milestones: generate a seed, merge two seeds, and merge two sprouts. It MUST mark each complete exactly once; completing the final milestone MUST award one persistent completion badge that consumes no cell.
- **FR-012**: The game MUST save the board dimensions, item IDs and occupied cells, milestone state, badge state, and save-format version locally after every successful generation, move, merge, discard, or milestone change. Reloading MUST restore the last successfully saved state without requiring an account or network.
- **FR-013**: Save and load failures MUST be communicated to the player. A failed write, corrupt or incompatible save, unknown item ID, or invalid saved board state MUST NOT silently overwrite the last valid save or silently reset progress.
- **FR-014**: Item tiers and merge relationships MUST be data-driven using stable IDs; board rules, progression, persistence, and presentation MUST be modular and independently testable.
- **FR-015**: The prototype MUST run on Windows with mouse input and be designed for Android touch and offline operation. Android device/export verification is a separate acceptance activity and MUST NOT be claimed until performed.
- **FR-016**: Prototype visuals MUST use temporary, clearly identifiable placeholders and MUST NOT integrate unapproved production artwork, including the existing reference-only Moonflower concept.
- **FR-017**: The separate [Moonflower art brief and asset-production plan](moonflower-art-brief.md) MUST cover the generator and all three proposed tiers. New artwork MUST initially be staged under `art/pending-approval/<batch-id>/` with individual previews, a contact sheet, manifest, and source/license information; production integration requires explicit director approval.
- **FR-018**: At a 360 × 640 logical-pixel portrait reference display, essential controls MUST have at least 48 × 48 logical-pixel hit targets, ordinary text MUST render at least 14 logical pixels high, and normal text MUST achieve at least 4.5:1 contrast against its immediate background. The board and essential controls MUST be visible without horizontal scrolling.
- **FR-019**: Important gameplay and save rules MUST have automated tests covering generation, movement, valid and invalid merges, cell exclusivity, full-board handling, discard confirmation, milestone uniqueness, and save/load failures.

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
- **SC-003**: In 10 close-and-reopen trials covering generation, movement, merging, discarding, and milestone completion, all successfully saved board cells and milestone/badge states match their pre-close values.
- **SC-004**: At the 360 × 640 logical-pixel reference display, every essential control meets the 48 × 48 minimum hit target, ordinary text meets the 14-pixel minimum, text contrast meets 4.5:1, and all essential controls are visible without horizontal scrolling.
- **SC-005**: In a Windows desktop test, the game opens in portrait and a tester can complete the three milestones using only a mouse. The same rules support touch input; Android execution remains unverified until separately tested.
- **SC-006**: At least 4 of 5 first-time playtesters, without coaching, can identify the next goal and complete the seed-to-bloom loop within five minutes. Record the sample size and results rather than claiming success before testing.
- **SC-007**: Every proposed production-art batch has an individual preview for each asset, a contact sheet, provenance and rights information, and an explicit recorded director decision before production integration.

## Assumptions

- **Director review required**: The five-by-six board, three tiers, unlimited seed generation, discard recovery, ordered milestones, and badge reward are recommendations—not previously approved game-design decisions.
- The project currently has a blank Godot 4.8 2D scene and a 720 × 1280 portrait viewport; it has no merge gameplay, save system, or existing player save to migrate.
- Godot 4 and GDScript are project constraints; the slice remains local-first and must not execute arbitrary downloaded scripts.
- Generator placement is fixed outside the board. The starting board is empty, the first milestone is active, and no completion badge is awarded initially.
- Completing a milestone and its triggering action are treated as one logical save state; if saving fails, the player is notified and the prior valid save remains recoverable.
- Placeholder visuals are temporary and do not imply approval of the visual style or any new artwork. The existing pending Moonflower concept is a visual reference only and has unverified usage rights.
- Image generation has previously produced actual concept files in `art/pending-approval/001-moonflower-concept/`; .NET image cropping is available. Krita, Inkscape, and ImageMagick were not detected, and no external art editor is required merely to create a new concept, although production-quality cleanup/export and rights review remain unresolved.
- The permanent estate, additional chains, characters/dialogue, live events, accounts, multiplayer, advertisements, monetization, and complex quests are out of scope.
- This specification and the art brief/plan do not themselves create artwork or authorize implementation.
