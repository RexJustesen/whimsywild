# Feature Specification: Living Nurseries

**Feature Branch**: `005-living-nurseries`

**Created**: 2026-12-16

**Status**: Draft

**Input**: User description: "After the first human playthrough, nursery upgrades show no visible change and the story was confusing. The Nursery must become an open-concept, living space where every upgrade is visibly present, where the player can unlock, upgrade and interact with real things that influence the game mechanics and the story, with the merge board reached by an icon in the bottom-right corner (as in Gossip Harbor's hub world, researched in `docs/references/`). Every dimension gets its own open-concept 'nursery' (a hub) with upgradable and restorable components outside the main Nursery. The flow is: travel to a dimension, see its open hub, work through that hub's goals and missions to restore it, and open that dimension's board from a bottom-right icon."

## Overview

Today the Nursery is a menu: a single backdrop, a list of upgrade buttons, a tray, and dialogue overlays. Upgrades change numbers but not what the player sees, and the player is not told clearly what to do next.

This feature turns the Nursery, and a matching hub in every dimension, into **places the player looks at and plays in**. Restoring something makes it appear. Restored things can be tapped, upgraded, and rewarded. They change how the board plays and how the story unfolds. The merge board stays the heart of play, one tap away from any hub.

Gossip Harbor is a *structural* reference only (hub-first screen, board icon at the bottom-right, a goals book that starts the next story step, permanent visible decoration). Whimsywild MUST NOT reuse its artwork, names, characters or text, and its mechanics MUST be adapted to Whimsywild's own world and constitution (no energy timers as the main brake, no forced ads).

## Clarifications

### Session 2026-12-16

- Q: How should the player install an upgrade in a hub? → A: By tapping the neglected area in the scene to see its cost and install it; the goals book points at the next area to tap, and the separate upgrade list is removed.
- Q: How should the hub scene be built from artwork? → A: One neglected backdrop plus a separate transparent piece per area per state (neglected, restored, upgraded), placed at fixed spots in the scene.
- Q: Which gameplay effects should the first release's hub features have? → A: Three: a better generator, a larger nursery tray, and new visitors/orders at the reception desk. Plant collection and research recipes are deferred.
- Q: What should the first launch look like before the player can touch anything? → A: Two short exchanges (Thessaly's letter, then Wick's greeting stating the first goal), then the hub opens with the first area highlighted; everything else is taught in context.
- Q: What happens to the existing Verdant Hollow board, orders and visitors when it becomes its own hub? → A: The Nursery hub gets its own starter board (Moonflower, with the crate and tray); Verdant Hollow becomes a separate hub with its own board, reached through the gateway once the first gateway upgrade opens it.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - See the Nursery come back to life (Priority: P1)

A player opens the game and lands in the open Nursery: a single scene of the courtyard, greenhouse, reception, gateway, research loft and storage, all drawn in one view. Overgrown, broken parts are visibly neglected. When the player installs an upgrade, the matching part of the scene visibly changes (brambles cleared, greenhouse glass mended, the Wayroot Heart glowing), and the player can see at a glance what is restored and what is still waiting.

**Why this priority**: This is the director's core feedback and the direct cause of the "upgrades do nothing" problem. Everything else in this feature builds on a visible, spatial Nursery.

**Independent Test**: Start a new game, earn enough Marks for the first upgrade, install it, and compare screenshots of the Nursery before and after. The restored area is visibly different and no other area changed.

**Acceptance Scenarios**:

1. **Given** a new game, **When** the Nursery is shown, **Then** it appears as one open scene with every upgradeable area visibly in its neglected state and each area identifiable.
2. **Given** an upgrade the player can afford, **When** the player installs it, **Then** the matching area changes to its restored appearance and the player sees a clear confirmation of what changed.
3. **Given** several upgrades installed, **When** the game is closed and reopened, **Then** exactly the same areas appear restored.
4. **Given** an upgrade whose restored artwork is not yet approved, **When** it is installed, **Then** the game still works and shows a clearly marked placeholder for that area instead of failing or showing unapproved art.

---

### User Story 2 - Reach the board from the hub with one tap (Priority: P1)

From any hub, the player taps a board icon in the bottom-right corner to play that place's merge board, and returns to the hub from the board in one tap. The hub is the main screen of the game; the board is a destination, not the home screen.

**Why this priority**: It defines the new flow and is the smallest change that makes the hub the center of the game.

**Independent Test**: From a fresh game, reach the board from the hub in one tap, play one merge, return to the hub in one tap; board state is unchanged by the trip.

**Acceptance Scenarios**:

1. **Given** the player is in a hub, **When** they tap the board icon, **Then** that hub's own board opens with its saved state.
2. **Given** the player is on a board, **When** they tap the return control, **Then** the same hub appears exactly as they left it.
3. **Given** the board has an order the player can complete, **When** the player is in the hub, **Then** the board icon shows that something is ready.

---

### User Story 3 - Interact with restored features that matter (Priority: P2)

Restored areas are not scenery. The player can tap them to use, collect from, or upgrade them. Each interactive feature has a clear purpose and visibly affects play: in the first release a restored greenhouse or workshop improves a generator, a restored storage area enlarges the nursery tray, and a restored reception desk brings new visitors and orders; a restored gateway opens travel. Collections and research recipes follow later. Upgrading a feature again can change its look and its effect.

**Why this priority**: The director wants things the player can "unlock, upgrade and interact with" that "influence the game mechanics and story". This is what makes the hub more than a picture, but it needs the visible hub (US1) first.

**Independent Test**: Install one feature upgrade, interact with it, and observe one specific, explained change in play (for example, an extra generator output or a new visitor appearing). Revert the save to before the upgrade and confirm the change is gone.

**Acceptance Scenarios**:

1. **Given** a restored feature, **When** the player taps it, **Then** it explains what it does and offers its action or upgrade.
2. **Given** a feature with a gameplay effect, **When** it is restored, **Then** the effect applies to the board or economy and the player is told what changed.
3. **Given** a feature with several levels, **When** the player upgrades it, **Then** its appearance and effect both change and the previous level is preserved in the save history of what was installed.
4. **Given** a feature effect, **When** the effect is applied, **Then** it never removes progress the player already earned and never makes an already-completed order uncompletable.

---

### User Story 4 - Always know the next goal (Priority: P2)

A goals book (or equivalent) in each hub always shows the current goal in plain language, what it requires, and what it rewards or unlocks. Completing goals and missions is how a hub is restored and how the story advances. The player never needs to guess what to do next, and Marks, orders and the outbound crate are explained where they are first used.

**Why this priority**: The first playthrough found the goal, Marks, orders and the crate confusing. A visible goal system is the durable fix, beyond rewriting dialogue.

**Independent Test**: Give a new player no instructions; within 10 minutes they can say in their own words what the current goal is, what Marks are for, and what the next restoration will be.

**Acceptance Scenarios**:

1. **Given** any hub, **When** the player opens the goals book, **Then** the current goal, its requirements with progress, and its reward are shown.
2. **Given** a goal is completed, **When** the player returns to the hub, **Then** the next goal is shown, and any story scene it triggers is offered once.
3. **Given** the player has never used the crate or earned Marks, **When** they first encounter either, **Then** a short in-context explanation is shown once and can be reviewed later.

---

### User Story 5 - Every dimension has its own hub (Priority: P2)

Travelling to a dimension opens that dimension's own open-concept hub, a restorable place native to that world, separate from the main Nursery. Each hub has its own areas to restore, its own goals and missions, its own residents, and its own board behind the bottom-right icon. Restoring a dimension's hub is how the player progresses in that dimension. Dimensions look and feel different from one another.

**Why this priority**: It generalizes the Nursery design across the whole universe and gives each world a purpose. It depends on the hub design proven by US1 to US4 in the first two places.

**Independent Test**: Unlock a second dimension, travel to it, see its hub in its neglected state, complete its first goal, and see one of its areas restored. Return to the Nursery and see that nothing there changed.

**Acceptance Scenarios**:

1. **Given** an unlocked dimension, **When** the player travels there, **Then** that dimension's hub opens in its own state, not the Nursery's.
2. **Given** progress in one hub, **When** the player visits another hub, **Then** the other hub's restoration is unaffected.
3. **Given** a dimension with native plants, **When** its board is opened from its hub, **Then** only that dimension's native items appear (existing dimension exclusivity still holds).
4. **Given** a locked dimension, **When** the player tries to travel there, **Then** they see what is required and how close they are.

---

### User Story 6 - The story happens in the hubs (Priority: P3)

Story moments occur in the hub scene: residents and visitors appear in the places they belong, speak from where they stand, and react to what has been restored. Restoring an area can bring a character, change what characters say, or open a chapter. Dialogue is short, anchored to a visible place, and never blocks the player for long before they can play.

**Why this priority**: It ties the director's vision for story to the hub, but story can ship in a first form without it.

**Independent Test**: Restore the area tied to a chapter and observe the chapter's character arriving in the hub and speaking a short, skippable scene; the player can reach the board within two taps afterwards.

**Acceptance Scenarios**:

1. **Given** a restored area linked to a character, **When** the player next enters the hub, **Then** that character is visible in the area and tapping them starts their scene.
2. **Given** a story scene, **When** it plays, **Then** the player can skip or finish it and is returned to the hub, with the next goal visible.
3. **Given** the first launch, **When** the opening plays, **Then** no more than two short dialogue exchanges occur before the player can touch the hub or the board.

---

### Edge Cases

- A restored area has no approved artwork yet: show the placeholder and keep the area functional.
- The player has every Marks currency they need but the upgrade's prerequisite scene or mission is not complete: show exactly the missing prerequisite.
- The player installs upgrades in an unexpected order: the scene composes correctly for any legal combination.
- An existing save from the current release is opened: the player's installed upgrades, Marks, boards, orders and story all survive; a saved Verdant Hollow board stays in Verdant Hollow, the Nursery gets its own fresh starter board, and the hub shows the matching restored areas.
- A hub feature's effect would conflict with another feature's effect: the rules for combining are defined and the player is shown the combined result.
- The board icon is pressed while a save is in flight, or while a story scene is open: the action is queued or declined with a clear message, never lost or duplicated.
- A small phone screen: every restorable area, the goals book, and the board icon remain reachable without scrolling the board or covering essential scene detail.
- A dimension with no authored hub content yet: the dimension remains accessible with a clearly marked placeholder hub, never a crash.

## Requirements *(mandatory)*

### Functional Requirements

**Hub scene and visible restoration**

- **FR-001**: The main Nursery MUST be presented as one open scene in which each upgradeable area is visible in place, in either its neglected or restored state.
- **FR-002**: Upgrades MUST be installed by tapping the neglected or upgradeable area in the scene, which shows its cost, requirements and effect before the player confirms; there MUST NOT be a separate upgrade list. Installing an upgrade MUST change the visible appearance of exactly the area it restores and MUST NOT change unrelated areas.
- **FR-003**: Each hub scene MUST be composed of one base backdrop plus separate transparent pieces, one per area per visual state (for example neglected, restored, upgraded), placed at fixed positions, so an area can change state independently of every other area and each piece can be approved and replaced on its own.
- **FR-004**: Visual restoration state MUST be saved and restored exactly, and MUST be derived from the player's installed upgrades so it can never disagree with them.
- **FR-005**: A missing or unapproved piece of artwork MUST fall back to a marked placeholder; unapproved artwork MUST NOT be shown to players.
- **FR-006**: The first time an upgrade is installed the player MUST see a short celebration or highlight of the changed area.

**Navigation and the board icon**

- **FR-007**: Every hub MUST show a board icon in the bottom-right corner that opens that hub's own board in one tap.
- **FR-008**: The player MUST be able to return from a board to its hub in one tap, with the board and hub state unchanged by the trip.
- **FR-009**: The board icon MUST indicate when something is ready (for example a completable order).
- **FR-010**: The hub MUST be the screen the game opens to after the first opening sequence and after every reopening.
- **FR-011**: Board play, merging, generators, orders, the outbound crate and the nursery tray MUST continue to work exactly as they do today.

**Interactive features and gameplay effect**

- **FR-012**: Each restorable area MAY define one or more interactive features; tapping a restored feature MUST explain its purpose and offer its available actions.
- **FR-013**: A feature MAY define a gameplay effect; every effect MUST be declared in content data, named to the player, and applied only while the feature level is installed. The first release MUST support exactly three effect types: a generator improvement (for example larger output), a larger nursery tray, and new visitors or orders appearing at the reception desk. Plant collections and research recipes are out of scope for the first release.
- **FR-014**: Feature effects MUST be additive-safe: they MUST NOT delete earned items, Marks, orders or progress, and MUST NOT make existing saves invalid.
- **FR-015**: Features MUST support multiple levels, with each level defining its cost, appearance and effect.
- **FR-016**: Marks MUST keep their approved meaning: earned by orders and quests, spent only by upgrades, and read as thresholds by unlocks.

**Goals, missions and onboarding**

- **FR-017**: Every hub MUST provide a goals view that shows the current goal in plain language, live requirements and progress, and the reward or unlock. When the current goal is an upgrade, the view MUST point the player at that area.
- **FR-018**: When an active goal is completed, the goals view MUST present the next goal and offer any linked story scene exactly once. Goal completion is derived from the saved state, not stored as a separate completed-goal record.
- **FR-019**: The first time the player encounters Marks, orders, the generator, the crate or the nursery tray, the game MUST give one short in-context explanation that can be reviewed again from the goals view.
- **FR-019a**: A triggered introduction that has not been acknowledged MUST remain pending across save and reopening; acknowledging it moves it to the reviewable Tips history.
- **FR-020**: The opening sequence MUST be exactly two short exchanges (Thessaly's letter, then Wick's greeting that states the first goal), after which the hub opens with the first restorable area highlighted. It MUST establish who the player is, who Wick is, what is wrong with the Nursery, and what the first goal is; the Wayroot, Marks, orders, the generator and the crate are explained in context by the goals view and one-time introductions (FR-019), not up front.

**Dimension hubs**

- **FR-021**: The main Nursery and each dimension MUST own a hub with its own areas, goals and missions, residents, visual identity and board, separate from every other hub. The Nursery hub's board is the starter Moonflower board (with the outbound crate and nursery tray); Verdant Hollow's hub and board are reached through the gateway once the first gateway upgrade opens it.
- **FR-022**: Travelling to an unlocked dimension MUST open that dimension's hub; travelling to a locked dimension MUST show its requirements and the player's progress toward them.
- **FR-023**: Restoration in one hub MUST NOT change any other hub, and each hub's board, orders, goals and restoration MUST persist independently.
- **FR-024**: A dimension's board MUST continue to offer only that dimension's native items (existing exclusivity rules unchanged).
- **FR-025**: A dimension without authored hub content MUST still be reachable using a marked placeholder hub.

**Story in the hubs**

- **FR-026**: Characters MUST appear at defined places in the hub, conditional on restoration or story state, and tapping a character MUST offer their next available scene.
- **FR-027**: Story scenes MUST be short, skippable once seen, and MUST return the player to the hub with the next goal visible.
- **FR-028**: Story chapters MUST be gated by explicit, visible conditions (restored areas, completed goals), consistent with the unlock rules in the existing progression data.

**Content, persistence and quality**

- **FR-029**: Hub layouts, areas, features, levels, effects, goals and character placements MUST be defined in content data, validated at load, and MUST NOT be hard-coded in gameplay scripts.
- **FR-030**: Saves from before this feature MUST migrate without losing progress, and the new state MUST be covered by automated save and migration tests.
- **FR-031**: Every artwork piece for hub scenes MUST go through the project approval workflow before it appears in the game, and be recorded in the asset register with its provenance.
- **FR-032**: The game MUST remain playable on a phone-sized portrait screen with touch targets at least as large as those already approved for the board.
- **FR-033**: No part of this feature may rely on artificial waiting as the primary progression mechanic, on forced advertisements, or on spending real money.

### Key Entities *(include if feature involves data)*

- **Hub**: A visitable scene belonging to the Nursery or to one dimension; has a layout, a set of areas, goals, and a linked board.
- **Area**: A place within a hub (for example courtyard, greenhouse, gateway); has ordered visual states from neglected to fully restored and zero or more features.
- **Feature**: An interactive thing in an area; has levels, each with a cost, a look, and optionally a gameplay effect.
- **Feature Effect**: A named, data-defined change to board, economy, orders, collection, capacity or story that applies while a feature level is installed.
- **Goal / Mission**: A step toward restoring a hub; has requirements with progress, a reward or unlock, an optional linked story scene, and an order within its hub's goal list.
- **Resident / Placement**: A character shown at a place in a hub under conditions of restoration or story progress.
- **Completed Goal**: A goal condition derived from saved state; completed goals are not stored as a separate record.
- **Hub State**: The saved per-hub record of state that is not otherwise derived, currently the seen introductions.
- **Introduction**: A one-time in-context explanation of a mechanic that can be reviewed later.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: For every authored upgrade, a before/after test captures the hub and verifies that only that upgrade's assigned area changes; a reviewer identifies that area in under 5 seconds for 100% of authored upgrades.
- **SC-002**: Ten representative first-time testers receive no instruction beyond the opening and gameplay UI. Within 10 minutes, at least 8 of 10 state the current goal, explain what Marks are for, and explain that the bottom-right board icon opens the merge board.
- **SC-003**: Before the first playable interaction in a new game, the player sees no more than two short dialogue exchanges, and the board or a hub feature is touchable within 90 seconds of launch.
- **SC-004**: A player can go from the hub to playing a merge and back to the hub in under 5 seconds and no more than two taps in each direction.
- **SC-005**: Closing and reopening restores 100% of installed features, completed goals, and per-hub board state exactly, across 10 consecutive trials.
- **SC-006**: A named migration fixture set (fresh, mid-play, nearly full tray, and completed Verdant) opens with all progress intact and with the hub showing the matching restored areas.
- **SC-007**: Each feature with a gameplay effect shows its effect to the player in plain words, and in testing every declared effect produces a measurable change in play that disappears when the feature level is not installed.
- **SC-008**: At least one dimension beyond the Nursery has a complete hub (neglected to restored) with its goals and its board behind the bottom-right icon, and its restoration is independent of the Nursery in 100% of test sequences.
- **SC-009**: All hub artwork shown in the game has a recorded director approval; 0 unapproved assets appear in game builds.
- **SC-010**: On a 360 x 640 portrait test, every area, the goals view, the board icon, resident taps and confirmation sheets are inside the safe stage, do not overlap, and remain reachable without covering essential scene detail.

## Assumptions

- The existing Marks economy, orders, the outbound crate, the nursery tray, dimension exclusivity, format-3 per-dimension saves and the content manifest are reused and extended, not replaced. Today the game starts directly in Verdant Hollow with no Nursery board; giving the Nursery its own starter board is a deliberate change that planning must migrate safely (existing first orders and saves must not be lost).
- The first release of this feature delivers the Nursery hub and Verdant Hollow's hub; the remaining four dimensions follow in later releases and use marked placeholder hubs in the meantime.
- The goals view is the way the player is guided to the next step; it keeps the same Marks costs unless the director changes them; Marks amounts remain placeholders pending economy tuning.
- Wick remains the guide, and the existing characters, canon and approved artwork are preserved; the current opening dialogue is split so that only two exchanges play up front and the rest moves into in-context introductions.
- Hub scenes are strictly 2D, drawn in the approved cute storybook style; each is one base backdrop plus individually replaceable pieces (FR-003).
- Artwork is generated in staged, one-piece-per-request batches with the director's approval at the hub style, the first area set, and each dimension's identity; the director approves each batch before integration.
- Free-to-play monetization, energy timers, and Gem-style premium currency are out of scope; no real-money flow is included.
- Gossip Harbor documentation in `docs/references/` is used only to understand the structure of hub-first play; none of its names, art or text are used.
- Android performance and memory budgets (texture sizes, number of simultaneous hub layers) will be set in planning and verified on a device before release.
