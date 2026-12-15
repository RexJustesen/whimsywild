# Feature Specification: Complete Worldbuilding Bible

**Feature Branch**: `Not created; feature directory is 004-worldbuilding-bible`

**Created**: 2026-12-15

**Status**: Draft

**Input**: Create a complete, cohesive, production-ready creative bible for Whimsywild that expands the existing core merge game into an original interdimensional botanical nursery universe. Deliver worldbuilding, an overarching narrative, characters, storyboarded dialogue, a botanical encyclopedia, seed and merge chains, nursery and dimension design, reusable production guidance, and asset requirements without changing the established core architecture or bypassing artwork approval.

## Problem Statement

Whimsywild has a functioning core merge loop and a working broad art direction, but the wider universe is not yet documented comprehensively enough for writers, designers, artists, or developers to produce connected content. The existing Moonflower slice, portrait board, data-driven item catalog, and approved working estate direction must be preserved while the creative universe grows around them.

The result must be a canonical, implementation-oriented creative bible. It must be specific enough that another contributor can add dimensions, characters, plants, quests, dialogue, and artwork without inventing conflicting lore or needing to infer undefined visual rules.

## Existing Constraints

- Whimsywild is a strictly 2D, cute, storybook-fantasy Godot merge game on a portrait-first mobile experience.
- The approved art direction is warm, hand-painted, softly shaded, and readable at mobile scale.
- Names, character designs, final palettes, major environment designs, and production asset batches require creative-director approval.
- Pending artwork belongs outside production content in `art/pending-approval/` until explicitly approved.
- The existing Moonflower chain and core gameplay systems are reference implementation context, not replacement targets.
- All plants native to a dimension must originate in that dimension.
- Dimensions must not be interchangeable recolors of the same environment.
- No pay-to-win, forced advertising, punitive waiting, or substantial new dark/melodramatic tone may be introduced.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Reuse a Canonical World Bible (Priority: P1)

As a developer or artist, I can open one canonical set of documents and identify the lore, visual rules, names, relationships, and data needed to implement a character, dimension, plant, scene, or item chain.

**Why this priority**: Production cannot proceed coherently when world information is scattered or contradictory.

**Independent Test**: Select any documented character, plant, or dimension and trace it through its lore, visual guidance, gameplay role, and production requirements without finding unresolved identity conflicts.

**Acceptance Scenarios**:

1. **Given** a content producer selects a documented dimension, **When** they review the bible, **Then** they can find its history, setting, palette, inhabitants, plants, generator concepts, merge chains, mechanics, quests, collectibles, unlock path, and artwork requirements.
2. **Given** a content producer selects a documented plant, **When** they review it, **Then** they can find its identity, native dimension, rarity, stages, silhouette, colors, generator, merge chain, character relationships, and collection text.
3. **Given** a content producer searches for an approved name or visual decision, **When** it appears in multiple documents, **Then** every reference uses the same canonical spelling and meaning.

### User Story 2 - Experience a Complete Nursery Progression (Priority: P1)

As a player, I can understand the nursery's abandoned state, rebuild it through meaningful upgrades, access new dimensions, and recognize the resulting narrative and visual changes.

**Why this priority**: The nursery is the player's home base and must communicate progress, purpose, and discovery.

**Independent Test**: Follow the documented nursery progression from arrival through several upgrades and one dimension unlock; verify each stage has a narrative reason and visible output.

**Acceptance Scenarios**:

1. **Given** the player first inherits the nursery, **When** they see the opening state, **Then** they can identify the greenhouse, gateway room, seed storage, research, reception, display areas, and neglected conditions.
2. **Given** the player completes a defined upgrade milestone, **When** the nursery changes, **Then** the visual transformation and narrative purpose are explicitly documented.
3. **Given** a dimension unlock is earned, **When** it becomes available, **Then** the gateway state, reputation requirement, player-facing explanation, and following story beat are documented.

### User Story 3 - Follow a Whimsical but Meaningful Story (Priority: P1)

As a player, I can follow a complete beginning, middle, long-term mystery, character arcs, and dimension-specific stories while remaining in a broad-audience-friendly tone.

**Why this priority**: Narrative gives the merge activities identity and provides a reason to return across dimensions and events.

**Independent Test**: Read the opening through a major revelation and a future-dimension hook; verify the scenes have clear objectives, actual dialogue, motivations, and no unresolved contradiction.

**Acceptance Scenarios**:

1. **Given** the player arrives at the nursery, **When** the opening cinematic and first visitor sequence play, **Then** the companion, first journey, first botanical discovery, first order, and first upgrade are defined scene by scene.
2. **Given** a dimension arc is selected, **When** it is read, **Then** it contains setup, conflict, discovery, climax, resolution or intentional unresolved thread, and impact on the overarching mystery.
3. **Given** the story contains humorous dialogue, **When** it is reviewed, **Then** humor comes from character, misunderstanding, botanical behavior, or situation rather than undermining established character voices.

### User Story 4 - Author Distinct Botanical Content (Priority: P1)

As a game designer or data editor, I can create exclusive seed-to-discovery chains for multiple dimensions and understand how to connect them to generators, quests, visitors, and collection entries.

**Why this priority**: Botanical identity and repeatable merge chains are core gameplay content.

**Independent Test**: Trace every family from earliest item through final discovery and confirm it belongs only to the intended native dimension and satisfies the catalog schema.

**Acceptance Scenarios**:

1. **Given** a documented botanical family, **When** it is reviewed, **Then** it has a stable chain, clear stages, visual identity, generator source, related characters, and collection description.
2. **Given** two documented plants share a dimension, **When** they are compared, **Then** they have distinct silhouettes, biological concepts, and gameplay personalities rather than only alternate palettes.
3. **Given** a plant is native to a dimension, **When** alternate sourcing is proposed, **Then** the world bible states the canonical origin and no contradictory global availability.

### User Story 5 - Prepare Original Approved Artwork (Priority: P2)

As an asset producer, I can translate the bible into pending concept batches with previews, dimensions, source/licensing records, and clear in-game usage while keeping unapproved assets outside production.

**Why this priority**: Visual production must be efficient and controlled without mixing concept work into playable scenes.

**Independent Test**: Examine one generated or researched batch record and confirm the asset sheet, individual previews, provenance, format, mobile readability, and proposed usage are all present before approval.

**Acceptance Scenarios**:

1. **Given** a new asset batch is created, **When** it is placed under `art/pending-approval/`, **Then** it includes contact sheets, previews, descriptions, source/license notes, dimensions, formats, usage proposals, and known limitations.
2. **Given** an asset is still pending, **When** gameplay files are inspected, **Then** no production scene references it and no approved art is overwritten.
3. **Given** the director approves a batch, **When** the production copy is registered, **Then** the asset register, approved location, license record, and usage references are updated.

### Edge Cases

- The world bible conflicts with an existing approved Moonflower, estate, palette, or gameplay decision; the conflict MUST be called out, not silently resolved.
- An external or researched asset has unclear commercial or redistribution rights; it MUST remain unapproved and cannot enter production.
- A dimension idea duplicates another dimension's environment or mechanics; the duplicate concept MUST be redesigned or explicitly rejected before publication.
- A character's species, name, or visual role changes during expansion; every relationship, dialogue, quest, and asset requirement MUST be updated consistently.
- A long-form narrative reveal would invalidate a previous story beat or younger-audience tone; it MUST be revised so earlier facts remain meaningful and broad-audience appropriate.
- A merge chain references an unavailable item, a missing successor, or a non-exclusive origin; it MUST fail the content review.
- An artwork requirement exceeds the project's 2D-only or mobile-readability constraints; it MUST be replaced with a compatible 2D design.
- The same character or plant is described with multiple canonical spellings or silhouettes; the bible MUST select one canonical value and document aliases separately.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The bible MUST preserve the game's existing core concept of an interdimensional botanical nursery and preserve all already approved mechanics and visual directions.
- **FR-002**: The bible MUST define the original abandoned nursery, its architecture, central greenhouse, dimensional gateway room, seed storage, research facilities, reception, display areas, growing areas, decorative elements, and upgradeable facilities.
- **FR-003**: The nursery MUST include a progression map that covers its visual and narrative evolution from neglected estate to extraordinary interdimensional destination.
- **FR-004**: Every major nursery upgrade MUST state its player-facing purpose, narrative purpose, visual change, unlock effect, and gameplay consequence.
- **FR-005**: The world catalog MUST cover Verdant Hollow, Cloudmere Isles, Luminara Deep, Emberwild, the Shimmering Expanse, and Starfall Gardens or document a clearly justified replacement name and theme for an initial proposed dimension.
- **FR-006**: Every dimension MUST define identity, world history, environment, climate, atmosphere, palette, architecture, inhabitants, important characters, customs and humor, exclusive plants and seeds, resources, generator concepts, merge chains, mechanics, requests, quests, story chapters, collectibles, unlock requirements, progression, and artwork requirements.
- **FR-007**: Every dimension MUST have a visually distinct identity and gameplay personality that cannot be satisfied by recoloring the same forest or by repeating another dimension's mechanics.
- **FR-008**: The first character roster MUST include the original nursery owner, the player's primary companion, nursery staff or assistants, representatives from every initial dimension, recurring visitors, specialists, merchants, comedic characters, mysterious characters, and key mystery characters.
- **FR-009**: Every character MUST include canonical identity, species or type, home dimension, role, personality, strengths and weaknesses, motivations, history, relationships, visual description, clothing and accessories, silhouette, palette, distinguishing features, expressions, animation needs, dialogue voice, development, introduction, example dialogue, and associated quests or orders.
- **FR-010**: The bible MUST include a relationship map showing alliances, rivalries, mentorships, family or found-family ties, visitor relationships, and mystery connections.
- **FR-011**: The overarching narrative MUST cover the original owner, the nursery's fall into disrepair, the player's inheritance, dimensional isolation, the origin of the gateway network, key revelations, a complete beginning and middle, and a long-term unresolved direction.
- **FR-012**: The narrative MUST remain whimsical, funny, charming, adventurous, emotionally engaging, occasionally mysterious, and appropriate for a broad audience.
- **FR-013**: The bible MUST include actual opening, arrival, companion, visitor, journey, discovery, order, upgrade, unlock, milestone, revelation, and future opportunity scenes with concise dialogue.
- **FR-014**: Every important story scene MUST define scene identifier, location, characters, objective, visual composition, expressions, actions, dialogue, player interaction, and transition.
- **FR-015**: The botanical encyclopedia MUST include distinctive original entries for flowers, blooms, seeds, magical plants, mushrooms, vines, trees, shrubs, aquatic plants, crystal-grown plants, floating plants, celestial plants, and hybrids where the dimension supports them.
- **FR-016**: Every plant entry MUST define a unique name, family, native dimension, rarity, description, visual identity, colors, silhouette, seed appearance, growth stages, bloom appearance, special characteristics, environmental requirements, generator, merge chain, relationships, visitor relevance, and collection text.
- **FR-017**: Every important botanical family MUST define a progression from earliest obtainable item through its final discovery, including stable item identifiers and stage labels.
- **FR-018**: The bible MUST document complete merge chains and distinguish them from prose-only story references or collectible-only flora.
- **FR-019**: Each dimension MUST define exclusive seeds and resources that cannot canonically originate in a different initial dimension.
- **FR-020**: The bible MUST define visitors, customer requests, character quests, story chapters, and collectibles for all initial dimensions.
- **FR-021**: The bible MUST define unlock requirements and progression for every dimension without making missed events punitive to permanent player progression.
- **FR-022**: The bible MUST avoid recurring reference-game identities, recognizable copied art, and unlicensed commercial visual styles.
- **FR-023**: Every major content proposal MUST include a 2D production interpretation, intended mobile size or framing, and a silhouette/readability note.
- **FR-024**: The bible MUST maintain a canonical glossary and naming rules for dimensions, species, characters, items, locations, currencies, technologies, and magical terms.
- **FR-025**: The bible MUST maintain cross-references between lore, quests, item chains, characters, and artwork requirements so changed decisions can be traced.
- **FR-026**: New art direction proposals or final character, environment, palette, and batch decisions MUST remain subject to creative-director approval and the pending-approval gate.
- **FR-027**: External assets MUST include verified source, commercial-use and redistribution findings, attribution requirements, and proposed usage before approval is considered.
- **FR-028**: The bible MUST define how approved assets are copied or moved from pending approval into production and recorded in the asset register.
- **FR-029**: The final deliverable MUST identify remaining deliberate mysteries, post-launch story opportunities, seasonal narrative opportunities, and future content boundaries.
- **FR-030**: The bible MUST include assumptions and explicit exclusions for scope areas that are not ready for approval, such as exact final palette values or unverified third-party artwork.

### Key Entities

- **Nursery**: The player's evolving interdimensional home base and central hub.
- **Dimension**: A persistent, distinct world with exclusive flora, inhabitants, mechanics, art, and narrative.
- **Gateway**: The magical system linking the nursery to dimensions and controlling earned access.
- **Original Owner**: The missing or absent botanist whose network, records, discoveries, and mystery shape the narrative.
- **Companion**: The recurring guide who helps the player understand the nursery and worlds.
- **Character**: A resident, visitor, specialist, merchant, or mystery figure with a canonical identity and voice.
- **Botanical Family**: A plant lineage that has a shared growth concept and potentially a merge chain.
- **Botanical Species**: A unique plant with one canonical origin, stages, appearance, lore, and gameplay use.
- **Merge Chain**: Ordered item stages from seed or resource through discovery or bloom.
- **Generator**: A dimension-specific or botanical source for creating chain items.
- **Visitor Request**: A requirement or order that links flora, characters, rewards, and narrative.
- **Story Chapter**: A bounded narrative arc tied to nursery or dimension progression.
- **Discovery**: A lore, botanical, collectible, or mystery outcome unlocked by play.
- **Asset Batch**: A pending or approved 2D artwork package with provenance and usage records.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A reviewer can locate and verify every required lore, gameplay, character, plant, and art section for all six initial dimensions without using an external source.
- **SC-002**: Every dimension contains at least one complete dimension-specific botany catalog, one complete merge lineage, one generator concept, one visitor request set, one character quest arc, and one world collectible set.
- **SC-003**: Every documented plant and character has all fields required by the relevant bible templates, and no required field is represented only by a placeholder that lacks an approved default or explicitly documented decision.
- **SC-004**: The nursery, dimensions, characters, plants, and story contain no unresolved canonical name, origin, relationship, or visual identity conflict.
- **SC-005**: The opening-to-first-unlock narrative forms a complete, readable beginning with actual dialogue and has a clear transition to both a recurring character arc and the larger mystery.
- **SC-006**: A production artist can create a mobile-size concept preview for any documented character or plant using the bible without needing to infer a silhouette, palette, pose, or distinguishing feature.
- **SC-007**: A new dimension proposal is rejected or revised if it duplicates another dimension's central environment, inhabitant concept, botanical family, or gameplay mechanic.
- **SC-008**: Every external asset proposal has a source, license decision, attribution expectation, and approval state; no pending or unverified artwork is referenced by production scenes.
- **SC-009**: A second contributor can produce a continuity review and complete it without contradictory lore or missing cross-references across the bible.
- **SC-010**: All deliberate mysteries and future opportunities are documented as extensions, so no active plot thread is falsely presented as fully resolved.

## Assumptions

- The initial world catalog uses the six proposed dimensions unless the creative process identifies a stronger name or concept that preserves the complete scope.
- The first implementation remains the existing base game; the bible defines later content but does not require rewriting the core architecture.
- Final numerical economy values, exact unlock thresholds, and exact final milestone counts may remain outside the bible until separately approved gameplay balancing is available.
- The broad art direction already in `docs/ART_BIBLE.md` is the starting style basis, not a final brand lock.
- Character names and designs are creative proposals until the user approves them.
- Seasonal content is planned as a continuation of canonical lore and must not punish missed participation in permanent progression.
- This feature creates specification and documentation work first; actual production asset integration requires later explicit approval.
