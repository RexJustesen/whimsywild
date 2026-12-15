# Feature Specification: Core Merge Gameplay Experience

**Feature Branch**: `Not created; feature directory is 003-core-merge-gameplay`

**Created**: 2026-12-14

**Status**: Implemented and verified on Windows (2026-12-14). Open gates: Android export/device run, an unassisted human playthrough (SC-001), and director approval of placeholder artwork and test economy values. See [quickstart.md](quickstart.md) for the evidence.

**Input**: Build the first substantial, implementation-ready Whimsywild gameplay milestone by extending the existing portrait Godot merge board into a complete Moonflower production, merge, order, reward, progression, save/restore, and Windows/Android-touch gameplay loop.

## Problem Statement

Whimsywild already has a functional portrait merge prototype, a three-tier Moonflower catalog, basic milestones, mouse/touch input, and conservative local save/recovery behavior. It does not yet provide a complete playable purpose loop: the producer is outside the board, rewards and orders are absent, and the save format cannot represent a reusable currency, orders, or future mergeable producers.

This milestone replaces no working architecture. It completes the existing foundation so a player can activate a generator, place and merge items, fulfill one visible order, earn configured currency, understand progression, and close and reopen the game without losing the current recoverable state.

## Player Experience

The player sees a cute fantasy portrait board with clearly identifiable Moonflower items. They generate an item, arrange it, combine matching tiers, obtain a bloom, fulfill a clearly displayed request, receive a visible reward, and continue playing. The experience is short-session friendly, responsive, and free from forced ads, real-money purchases, energy gates, forced advertising, or punitive waiting.

## Existing Repository Architecture and Integration Points

The existing implementation uses Godot 4.8, GDScript, a portrait canvas, a single `BoardView` entry scene, and a modular board/rules/session/persistence structure:

- `project.godot` configures portrait orientation and the compatibility renderer.
- `scenes/main.tscn` loads `scripts/ui/board_view.gd`.
- `scripts/game/board_state.gd` owns board dimensions and occupied cells.
- `scripts/game/board_rules.gd` owns generation, movement, merge, and discard outcomes.
- `scripts/game/item_catalog.gd` validates data-driven Moonflower definitions.
- `scripts/ui/board_input.gd` normalizes mouse and touch input.
- `scripts/ui/board_view.gd` integrates presentation and gameplay actions.
- `scripts/game/progression.gd` and `scripts/game/progress_state.gd` own ordered milestones and the completion badge.
- `scripts/game/session.gd` coordinates gameplay changes with ordered local snapshots.
- `scripts/persistence/save_snapshot.gd` validates exact versioned snapshot fields.
- `scripts/persistence/save_store.gd` implements recovery-candidate preservation and conservative load behavior.
- `data/moonflower_items.json` is the initial item data source.
- `tests/` contains focused suites for board rules, persistence, input, layout, and session recovery.
- `specs/002-gameplay-research-design/` contains bounded reference findings and future MGR requirements.
- `docs/ART_BIBLE.md` establishes only a working, not final, visual identity.

The implementation MUST reuse these modules and add only the smallest appropriate components for orders, currency, versioned progression, and an in-board generator. It MUST NOT rewrite the save architecture, merge catalog, or input system without a demonstrated defect.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Produce and Merge Moonflowers (Priority: P1)

As a player, I activate the Moonflower generator and arrange matching items to advance through the seed, sprout, and bloom tiers.

**Why this priority**: This is the core merge loop and is the prerequisite for all later objectives and rewards.

**Independent Test**: Start a fresh board, activate the generator for seeds, move and merge a valid pair, merge sprouts, and verify one bloom remains while board state, feedback, and saves remain consistent.

**Acceptance Scenarios**:

1. **Given** the in-board generator occupies a board cell and saving is available, **When** I activate it, **Then** it produces exactly one configured seed in an empty valid cell and remains represented on the board.
2. **Given** two identical non-final items, **When** I drag one onto the other, **Then** both inputs are consumed and exactly one next-tier item occupies the target position.
3. **Given** an item and an empty cell, **When** I drag the item to that cell, **Then** its position changes and no item is duplicated or removed.
4. **Given** an invalid target, mismatched tiers, a final-tier pair, or the source cell, **When** I release the item, **Then** board contents do not change and clear rejection or cancelled feedback is shown.
5. **Given** every board cell is occupied, **When** I activate the generator, **Then** no item is produced or consumed and the player receives a board-full result.
6. **Given** a selected item, **When** I confirm discard, **Then** the item is removed; cancelling or a blocked save leaves the board unchanged.

### User Story 2 - Fulfill an Order and Earn Progress (Priority: P1)

As a player, I see a visible Moonflower request, provide the required item, receive a configured reward, and understand my next goal.

**Why this priority**: The order gives the merge loop purpose and establishes the reward and progression foundation.

**Independent Test**: Produce and merge a bloom, verify the visible order and reward, fulfill it once, verify exact board removal and balance/reward changes, then reopen and confirm the reward is not duplicated.

**Acceptance Scenarios**:

1. **Given** the game is ready, **When** I view the order panel, **Then** I see the requester, required item identifiers, required quantity, available reward, and a fulfillment control.
2. **Given** the board has the exact required item quantity, **When** I fulfill the order, **Then** only the required items are removed and the configured reward is granted once.
3. **Given** required items are missing or a save is blocked, **When** I attempt fulfillment, **Then** no items or currency change and the player receives truthful feedback.
4. **Given** an order is fulfilled, **When** I reopen the game or repeat the fulfillment action, **Then** its reward and completion state are restored or rejected as already complete, with no duplicate grant.
5. **Given** the first order is complete, **When** a configured replacement order is available, **Then** the next order and reward appear; the shipped chain is three "Visitor" requests paying bronze, silver and gold marks. This milestone does not require story or character systems beyond the functional order workflow.

### User Story 3 - Operate an Interactive Generator (Priority: P1)

As a player, I interact with a persistent generator on the portrait board and receive clear, affordable production feedback.

**Why this priority**: Generator activation is the primary source of chain items and must remain satisfying rather than waiting-based.

**Independent Test**: Activate a configured generator at an available position, verify exact item creation and saved generator state, then test full-board and repeated-activation behavior.

**Acceptance Scenarios**:

1. **Given** there is a valid empty board cell and saving is available, **When** I activate the in-board generator, **Then** it produces the configured item in that cell and remains represented as an occupied board item.
2. **Given** production rules specify a cost or cooldown, **When** activation is allowed, **Then** the cost and timing are configured rather than hardcoded and are applied exactly once.
3. **Given** no valid board position exists or the configured save state prevents changes, **When** I activate the generator, **Then** no item or generator state changes and clear board-full or save-state feedback appears.
4. **Given** I close and reopen the game, **When** valid producer state is restored, **Then** producer identity, level, output rules, and remaining state survive without duplicate or missing items.

### User Story 4 - Resume the Complete Gameplay State (Priority: P1)

As a player, I close and reopen Whimsywild and recover the board, generator, order, currency, badge, and progression state.

**Why this priority**: Local persistence is necessary for real mobile play and for truthful reward transactions.

**Independent Test**: Exercise generation, movement, merging, order fulfillment, reward receipt, and save recovery across process restarts; compare every player-facing state and verify exact candidate restoration.

**Acceptance Scenarios**:

1. **Given** no valid save exists, **When** the game starts, **Then** the initial board, default generator, initial order, currency, progression, and save-format version are initialized and saved before normal board changes are enabled.
2. **Given** a single valid committed state exists, **When** I reopen the game, **Then** all board items and positions, generator state, order state, currency, and progression restore exactly.
3. **Given** a snapshot is corrupt, has an unknown version or item, or has invalid coordinates, **When** I reopen or save, **Then** the game reports the problem and does not silently reset or overwrite known state.
4. **Given** a write fails or becomes uncertain, **When** saving completes or fails, **Then** the player receives truthful pending/failed feedback and board changes are paused as required until retry or explicit recovery succeeds.
5. **Given** two distinct valid candidate states exist, **When** I reopen the game, **Then** I can choose between them, relevant originals are preserved, and the chosen state is restored without false claims of confirmation or age.

### User Story 5 - Read and Operate the Game on Mobile and Windows (Priority: P2)

As a player, I can use touch on a portrait phone or mouse on Windows and understand movement, merge, order, and save feedback.

**Why this priority**: The target is Android, and Windows must remain a usable development and testing environment.

**Independent Test**: Run the game at the 360 × 640 logical-pixel reference size and operate all essential controls using touch-equivalent and mouse input; verify all essential content and feedback remain visible.

**Acceptance Scenarios**:

1. **Given** a portrait phone-sized display, **When** the game opens, **Then** the board, generator, order, reward, progress, and essential controls are visible without horizontal scrolling.
2. **Given** a touch or mouse press begins on an occupied cell, **When** the user drags it to a valid or invalid target, **Then** the same rule result and feedback occur for either input class.
3. **Given** a merge is successful or rejected, **When** the result is displayed, **Then** it uses text or shape as well as visual motion and audio hooks are used consistently with the existing feedback system.
4. **Given** save work is pending or failed, **When** an action completes locally, **Then** the interface distinguishes pending, confirmed, and failed progress rather than presenting pending work as saved.

## Gameplay Rules

### Merge Board

- The board MUST be strictly portrait-oriented and may remain configurable from three through six columns and three through seven rows, with five columns and six rows as the default.
- Every cell MUST contain at most one item.
- Items MUST have stable identifiers and position-independent state.
- Empty cells MUST accept movement or compatible merge outcomes.
- Occupied mismatched cells MUST reject merges.
- A merge of two identical non-final-tier items MUST consume both source items and create exactly one next-tier item in the target cell.
- Moving to an empty cell MUST remove the source item only after the destination is validated.
- A source released onto itself MUST cancel without mutating state.
- A full board MUST reject generation and order item placement without mutation.

### Merge Items and Chains

- `moonflower_seed` is the tier-1 Moonflower item.
- `moonflower_sprout` is tier 2 and derives from two seeds.
- `moonflower_bloom` is tier 3 and derives from two sprouts.
- The bloom MUST be terminal and cannot merge into another item.
- Definitions MUST be data-driven and reusable across item chains.
- Unsupported item IDs, duplicate IDs, cycles, missing successors, and invalid tiers MUST fail validation explicitly.
- Production placeholder representations may be used until production artwork is approved.

### Generators

- A generator MUST occupy a persistent interactive board cell and remain movable like an eligible board item.
- Matching generator components or levels MUST follow configurable merge rules and remain original to Whimsywild; no reference-game artwork or identities may be used.
- It MUST produce a configurable item according to validated data.
- It MUST support configured level, output, activation cost, cooldown, and available-space rules where those values are present.
- The initial implementation MUST have no real-money purchase, mandatory advertisement, energy meter, or required real-time waiting.
- Activation MUST preserve the generator and consume only explicitly configured activation cost.
- If activation is blocked or save state is unavailable, no output or cost may change.
- Generator state MUST be included in saved gameplay state.

For the first implementation, the Moonflower generator is an in-board `moonflower_generator` item that produces seeds and remains on the board after activation. It is not a separate control outside the grid. Generator component merging, upgrades, and output variety are data-defined; the initial implementation uses one original level and seed output.

### Orders and Fulfillment

- The active order MUST display the requesting name or role, required item IDs and quantities, and the reward.
- Fulfillment MUST validate exact available quantities and the active order state before mutation.
- Fulfillment MUST atomically remove only the required items, complete the order, and apply the reward.
- Repeated or interrupted fulfillment MUST not grant a duplicate reward.
- Missing items, blocked saves, unknown IDs, invalid quantities, or an already completed order MUST leave board and economy state unchanged.
- The first milestone MUST use one data-defined order. The order's requesting character is a placeholder role until a character design is approved.
- Multiple characters and extensive narrative systems are explicitly excluded.

### Rewards and Player Progress

- The game MUST support a configurable integer soft currency with a known stable key and nonnegative balance.
- Only gameplay-earned rewards MUST change the balance in this milestone.
- Item progression, generated items, milestone state, badge state, order state, and currency balance MUST be separate durable fields with validated relationships.
- Completing the Moonflower bloom milestone MUST award the existing completion badge once.
- A reward or project purchase MUST not be added unless it can be committed atomically with the resulting gameplay state.
- No premium currency, in-app purchase, advertisement, paid refill, or microtransaction system is in scope.

### Saving and Restoring

- A meaningful gameplay change MUST queue a separate versioned snapshot.
- The snapshot MUST contain board dimensions and occupied cells, item IDs, generator state, active orders and completion state, soft-currency balance, player/milestone progression, format version, generation, and integrity metadata.
- Existing format version 1 data MUST be migrated or rejected without silent loss.
- Save work MUST remain in order and have bounded capacity.
- Save failures MUST pause board mutations and preserve pending snapshots for retry while the game remains open.
- Quit while save work is pending MUST warn that progress may be lost.
- A corrupt or inaccessible save MUST be preserved and reported, not silently reset.
- Load recovery MUST support existing conservative candidate and preservation behavior.
- An interrupted or failed write MUST not be treated as confirmed progress.
- No save may partially consume items, complete an order, or grant a reward.

## Edge Cases

- Source and target outside the board, canceled drags, focus loss, and touch cancellation MUST restore the source without mutation.
- Dragging from an occupied cell to the same cell MUST cancel.
- A full board MUST not consume a production attempt or cost.
- Discarding a terminal bloom MUST require confirmation and preserve previously earned milestone/badge state.
- Selecting an older recovery candidate may predate later actions and is not proof of the latest confirmed state.
- Unknown, duplicate, cyclic, or unsupported item definitions MUST block catalog loading and save validation.
- Missing or inaccessible save storage MUST not be mistaken for a first launch.
- A preservation failure before a fresh start MUST leave originals untouched and block replacement.
- A valid snapshot with missing commit metadata, or two distinct valid candidates, MUST use the existing conservative recovery-choice behavior.
- Save queue saturation MUST prevent mutation and show saving-in-progress feedback.
- The initial save failure MUST disable normal board changes and offer retry or quit.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The game MUST launch the existing portrait scene and present one responsive, strictly 2D merge board.
- **FR-002**: The board MUST support default 5×6 dimensions and configurable 3–6 columns and 3–7 rows.
- **FR-003**: The merge catalog MUST validate stable item IDs, display names, positive tiers, successor relationships, and terminal items.
- **FR-004**: The Moonflower chain MUST contain exactly `moonflower_seed`, `moonflower_sprout`, and `moonflower_bloom` in the initial implementation.
- **FR-005**: The player MUST be able to move one item to an empty cell using touch or mouse input.
- **FR-006**: The player MUST be able to merge two identical non-terminal items by dragging one onto the other.
- **FR-007**: Invalid destinations and mismatched or terminal items MUST leave board state unchanged and produce rejection feedback.
- **FR-008**: The game MUST provide distinct success, rejection, board-full, move, and cancelled-drag feedback using text or shape and existing visual/audio hooks.
- **FR-009**: The first generator MUST remain an interactive, configurable, persistent board item and produce a valid item in an empty cell.
- **FR-010**: Generator activation MUST not consume energy, require payment or advertisements, or force a real-time cooldown.
- **FR-011**: Generator, item, cost, level, and output definitions MUST be loaded from validated data rather than hardcoded item-chain behavior.
- **FR-012**: The game MUST expose one visible order requiring one or more board items and displaying its configured reward.
- **FR-013**: Fulfillment MUST validate the order and available items before atomically consuming items and granting the reward.
- **FR-014**: Repeated, interrupted, or rejected fulfillment MUST not duplicate reward or remove items.
- **FR-015**: The game MUST store a nonnegative configurable soft-currency balance and display it truthfully as pending or confirmed.
- **FR-016**: Order and reward completion MUST update milestone or progression state in the same versioned snapshot.
- **FR-017**: The snapshot format MUST be versioned and migrated or rejected explicitly; format version 1 data MUST remain recoverable.
- **FR-018**: Every meaningful board, generator, order, currency, or progression change MUST be queued as an ordered snapshot.
- **FR-019**: Save queue capacity, save failures, pending writes, and recovery choices MUST be surfaced in the UI and must prevent invalid mutations.
- **FR-020**: The game MUST preserve existing candidate preservation and recovery behavior for corrupt, incompatible, or ambiguous states.
- **FR-021**: The system MUST support mouse input on Windows and touch input on Android through normalized pointer handling.
- **FR-022**: The implementation MUST remain offline/local-first and MUST require no account or network service.
- **FR-023**: Production artwork MUST not be integrated before explicit approval; approved existing or temporary placeholder representations are the only permitted visual content.
- **FR-024**: Automated tests MUST cover movement, valid and invalid merges, full generation, generator state, order fulfillment, currency rewards, duplicate claims, save migration, save failure, and recovery.
- **FR-025**: The implementation MUST separate gameplay rules, presentation, persistence, data validation, and input handling.
- **FR-026**: The implementation MUST avoid unnecessary rewrites and add reusable modules for future chains, generators, orders, and economy entries.
- **FR-027**: The gameplay loop MUST remain testable on Windows and exportable for later Android-device validation.

### Key Entities

- **Board**: A configured grid of cells, each occupied by one item or empty.
- **Board Item**: A stable item ID and current board position.
- **Item Definition**: Stable ID, display name, tier, and successor ID or terminal status.
- **Generator**: Persistent in-board producer identity, board position, level, output, and optional activation rules.
- **Order**: Stable ID, requester role, required item quantities, and configured reward.
- **Soft Currency**: Stable resource key, integer nonnegative balance, and gameplay-earned sources.
- **Player Progress**: Completed milestones, earned badge, active order, and future unlock foundation.
- **Save Snapshot**: Format version, generation, board, generator, order, currency, progress, and integrity metadata.

## Data Models and Persistence

The implementation MUST define or extend data structures that preserve exact relationships between item definitions, board occupancy, producer state, order state, currency, and player progression.

Existing exact-field save validation MUST be extended by explicit migration rather than silently accepting unknown fields. Existing save candidates and commit records MUST remain recoverable. New balance, order, and producer fields MUST become mandatory only in a new snapshot format or explicitly defaulted in a validated migration.

No item, order, reward, or resource transaction may exist in memory only. Every accepted change MUST enter one versioned snapshot, and failed snapshots MUST remain distinguishable from confirmed snapshots.

## UI/UX Requirements

- Essential actions MUST remain visible in portrait at 360 × 640 logical pixels.
- Board cells and essential controls MUST have at least 48 × 48 logical-pixel hit targets.
- Ordinary text MUST be at least 14 logical pixels high and normal text MUST achieve at least 4.5:1 contrast against its immediate background.
- Merge success, merge rejection, movement, generation, fulfillment, save pending, and save failure MUST have distinct readable feedback.
- Feedback MUST not rely on color alone.
- Drag focus loss or touch cancellation MUST produce no state change.
- Save pending and save failure MUST not be shown as confirmed success.
- Visual motion MUST remain short, smooth, and cancellable for mobile performance.

## Testing Requirements

Automated tests MUST cover:

1. Valid and invalid item merges.
2. Item movement and source/target occupancy.
3. Full-board generation and available-position placement.
4. Generator activation and state preservation.
5. Data-driven item progression and catalog validation.
6. Order validation and exact item removal.
7. Reward grant and duplicate-fulfillment prevention.
8. Currency balance validation and save/reopen accuracy.
9. Pending queue, save failure, retry, and queue saturation.
10. Missing, corrupt, incompatible, and ambiguous save states.
11. Touch/mouse parity and focus-cancel behavior.
12. Portrait layout and essential target bounds.

Tests MUST fail on unexpected GDScript runtime errors.

## Performance Requirements

- On the identified test device, generation, move, merge, and rejection SHOULD produce their first visible feedback within 100 milliseconds for at least 95% of repeated attempts.
- Save confirmation MUST not be falsely inferred from prompt UI feedback.
- Android compatibility-target rendering MUST remain 2D and avoid per-frame allocations or uncapped animations.
- The implementation MUST not depend on network latency or external services.

## Dependencies

- Godot 4.8 stable, GDScript, and the compatibility renderer.
- Existing `BoardState`, `BoardRules`, `ItemCatalog`, `BoardInput`, `GameSession`, `SaveStore`, and `SaveSnapshot` modules.
- Existing Moonflower item data and milestone implementation.
- Existing portrait layout and recovery dialog infrastructure.
- Existing test runner and GDScript test suites.
- Project constitution and approved working art direction.
- `specs/002-gameplay-research-design/` for bounded gameplay reference and future roadmap.
- External asset and character approval remain separate gates.

## Explicit Exclusions

- Multiple worlds or estates.
- Full estate restoration.
- Extensive character story or dialogue.
- Seasonal events.
- Live operations.
- Social or multiplayer features.
- In-app purchases or premium currency.
- Forced or optional advertisements.
- Energy paywalls or mandatory waiting.
- Separate inventory/storage before it is demonstrated necessary.
- Large-scale item-chain or character production.
- Copying reference artwork, interface, source code, character designs, story, names, or branding.
- Production artwork without explicit director approval.
- Android export/device certification until an export preset and actual execution are completed.

## Risks and Edge Cases

- Existing save format 1 and new order/currency fields require a migration design that prevents silent reset or rollback.
- Reward and item consumption are vulnerable to partial transaction bugs if presentation and persistence are not atomic.
- Extending the catalog may allow save items to reference invalid definitions; strict validation is required.
- Format 1 saves contain the old external seed generator model; migration MUST preserve board items and add the in-board generator without overwriting or discarding progress.
- Placeholder art may be mistaken for final art; labels and review materials MUST identify it as temporary.
- Headless and Windows tests do not establish Android touch, power-loss, or audible-output behavior.
- Conservative recovery may present normal candidate choices; the UI MUST avoid claiming a confirmed latest state without evidence.
- Mobile storage and interruption behavior remain an execution risk until device testing.

## Definition of Done

The milestone is complete when:

1. A player launches and sees the portrait merge board.
2. The generator activates and produces a valid item.
3. The player moves items with touch-equivalent or mouse input.
4. Matching seeds merge into sprouts and matching sprouts merge into a bloom.
5. The bloom fulfills one visible data-driven order.
6. Fulfillment removes the exact required items and grants one configured reward.
7. Currency, milestones, generator state, and board state persist together.
8. Closing and reopening restores the chosen valid state or presents safe candidate recovery.
9. Invalid merge, full board, blocked save, and duplicate fulfillment cases leave state consistent.
10. Automated tests cover all critical gameplay and save rules.
11. Windows mouse execution is verified.
12. Android export remains a documented next validation gate until actual execution confirms it.
13. No production or pending artwork is integrated without approval.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: In a clean first launch, a human player can generate a seed, merge it into a sprout, merge sprouts into a bloom, and view the active order within 10 minutes without assistance; automated smoke testing covers the underlying loop separately.
- **SC-002**: All valid Moonflower merges advance exactly one tier and produce exactly one item; 100 automated valid-merge cases and 100 automated invalid-mismatch cases produce no unintended item or position changes.
- **SC-003**: Order fulfillment consumes the exact configured quantity and grants the configured reward exactly once across 100 automated repeated/duplicate fulfillment attempts.
- **SC-004**: Generate, move, merge, discard, fulfill, save, close, and reopen trials restore identical board, producer, order, currency, and progression states for all valid test candidates.
- **SC-005**: Save-failure, corrupt-save, unknown-item, migration, queue-saturation, and preservation-failure tests block invalid mutation and leave recoverable originals available.
- **SC-006**: At the 360 × 640 reference size, all essential controls meet 48 × 48 logical-pixel targets, ordinary text renders at least 14 pixels high, normal text achieves at least 4.5:1 contrast, and large text achieves at least 3:1 contrast.
- **SC-007**: Across 20 repeated attempts each of generation, movement, merge, and rejection, at least 95% display their first feedback within 100 milliseconds on each identified test device.
- **SC-008**: Mouse and touch-equivalent interaction parity tests cover movement, valid merges, invalid merges, cancellation, discard, and generator activation.
- **SC-009**: The runner reports zero unexpected GDScript runtime errors across all critical gameplay suites.
- **SC-010**: No release-ready claim is made for Android until an export preset, actual build/export, and on-device or emulator run have been completed.

## Assumptions

- The existing five-by-six board, three-to-seven supported dimensions, and ordered-save behavior remain the baseline unless testing proves an existing implementation defect.
- The Moonflower three-tier chain is the approved temporary gameplay chain; production art and exact final identities remain approval gates.
- The one order uses a stable item requirement and positive integer reward from data, without prescribing a final named currency or final reward tune.
- The initial in-board generator replaces the old external seed control through migration and remains an original Whimsywild board item.
- The illustrative economy values in `specs/002-gameplay-research-design/economy-and-balance-specification.md` are hypotheses, not approved production values.
- Windows and isolated headless testing are required but do not substitute for Android execution.
- Existing save-candidate recovery behavior is retained unless a specification or test reveals a defect.
- No external account, network, purchase, advertisement, or event service is required.

