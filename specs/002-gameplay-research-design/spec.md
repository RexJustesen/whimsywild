# Feature Specification: Gameplay Research and Design Blueprint

**Feature Branch**: `002-gameplay-research-design` (no branch created)

**Created**: 2026-12-13

**Status**: Draft — ready for planning

**Input**: User-requested evidence-based gameplay research and original design blueprint, using the supplied Gossip Harbor APK as a reference for high-level gameplay systems only.

## User Scenarios & Testing *(mandatory)*

### User Story 1 — Understand the reference game's systems (Priority: P1)

As the creative director, I want a systematic, evidence-based account of the reference game's accessible gameplay systems so that design decisions are grounded in observed behavior rather than memory or unsupported assumptions.

**Why this priority**: Verified evidence and candid limitations are the foundation for all subsequent design recommendations.

**Independent Test**: Review the APK investigation report and its evidence index; every requested system is accounted for and each claim can be distinguished as verified, inferred, or unknown.

**Acceptance Scenarios**:

1. **Given** the supplied APK files and the available analysis capabilities, **When** the investigation begins, **Then** the report records the files/build identity, available static and runtime access, investigation coverage, and any access limitations without claiming unperformed analysis.
2. **Given** an investigated gameplay behavior, **When** a reader checks the report, **Then** the claim identifies its evidence source, confidence, and whether it is directly observed, inferred, or unknown.
3. **Given** any requested gameplay area that cannot be observed, **When** the report is reviewed, **Then** it identifies what remains unknown and the evidence or runtime interaction needed to resolve it.

### User Story 2 — Translate research into an original, player-friendly game vision (Priority: P1)

As the creative director, I want each relevant reference-game system assessed against Whimsywild's original identity and player-respect principles so that the game can deliver satisfying play without copying protected expression or relying on monetization pressure.

**Why this priority**: The purpose of studying another game is to guide an original design, not to reproduce its content or mechanics indiscriminately.

**Independent Test**: Review the systems breakdown, original vision, and economy specification; each recommendation is traceable to evidence or explicitly labeled as a new proposal, and the proposed economy has no real-money purchase or paywall dependency.

**Acceptance Scenarios**:

1. **Given** an identified reference system, **When** it is translated into a Whimsywild recommendation, **Then** its purpose, player interaction, relationships, and adopt/modify/simplify/exclude/invent decision are documented without carrying over protected expression.
2. **Given** the proposed economy, **When** a player needs to continue progressing, **Then** the design provides gameplay-earned ways to obtain and spend resources and does not rely on real-money sales, energy paywalls, or deliberate frustration.
3. **Given** an economic value that cannot yet be derived from verified evidence or a documented model, **When** the economy proposal is written, **Then** it is left unresolved or presented as a labeled test assumption rather than asserted as a fact.

### User Story 3 — Know the project gaps and future requirements (Priority: P2)

As the creative director and future implementer, I want the proposed vision compared with the current project and expressed as prioritized, testable gameplay requirements so that future feature work can be planned without disrupting the working foundation.

**Why this priority**: The research must lead to a usable development roadmap while preserving existing behavior during this documentation phase.

**Independent Test**: Review the gap analysis and master requirements; current capabilities are distinguished from gaps, every proposed requirement has acceptance criteria and priority, and no gameplay implementation or asset change was made.

**Acceptance Scenarios**:

1. **Given** the current project source and status documentation, **When** the gap analysis is reviewed, **Then** it accurately distinguishes implemented board, progression, persistence, and UI capabilities from systems not currently represented, including energy, currency, orders, inventory, events, and broader narrative progression.
2. **Given** a proposed gameplay requirement, **When** it is included in the master requirements, **Then** it has a priority, observable acceptance criteria, relevant dependencies, and a trace to the research or an explicitly marked original design decision.
3. **Given** the documentation-only scope, **When** the research package is completed, **Then** gameplay code, existing gameplay behavior, and game assets remain unchanged.

### Edge Cases

- The APK directory exists but a file is unreadable, incomplete, incompatible with analysis tools, or lacks runtime access; report the exact limitation and do not infer unobserved behavior.
- Static evidence describes available structures but does not prove a system's live rules, timing, balancing, or player-facing behavior; keep these claims separate.
- A gameplay area is absent from the accessible build, hidden behind progress, event timing, connectivity, or account state; mark it as unobserved and specify an appropriate follow-up.
- Conflicting evidence or behavior that differs by game state must be recorded with the conditions and uncertainty, not flattened into a single universal rule.
- Numerical economy data is unavailable or cannot be measured reliably; do not invent reference values or present speculative Whimsywild values as validated.
- A reference system appears engaging but conflicts with Whimsywild's constitution, original identity, no-microtransaction direction, or player-respect principles; document the conflict and recommend modifying or excluding it.
- A recommendation would require a major economy or gameplay-direction decision; present it as a proposal requiring creative-director approval, not as an approved design.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The research package MUST identify the supplied investigation source as `C:\rea-targets\gossip-harbor\base.apk` and record other relevant supplied package files, including `split_config.arm64_v8a.apk`, when used. It MUST record the analyzed build identity and a reproducible file identifier when available; file presence alone MUST NOT be represented as completed analysis.
- **FR-002**: The investigation MUST record which available analysis capabilities can access the supplied package, which findings can be obtained statically, which require runtime interaction, and which are inaccessible. It MUST record the investigation method and progress so the work can be resumed.
- **FR-003**: The APK investigation report MUST account for all requested areas: merge board and item production; energy; currencies and economy; orders and objectives; progression and unlocks; events and engagement; interface and interaction patterns; and retention systems. Each area MUST be marked investigated, partially investigated, inaccessible, or not present in the accessible evidence, with limitations and follow-up work where needed.
- **FR-004**: Each material finding MUST be labeled as directly verified, inferred, or unknown, and MUST include a source or evidence reference, the conditions under which it was observed, and a confidence assessment. Absence of evidence MUST NOT be stated as evidence that a system does not exist.
- **FR-005**: The report MUST include visual or interaction references when they can be captured and used responsibly; references MUST explain the relevant functional observation and MUST NOT be presented as Whimsywild artwork or production-asset source material.
- **FR-006**: The gameplay systems breakdown MUST describe what each substantiated system does, how a player encounters it, why it may contribute to the experience, its relationship to other systems, and the limits of the evidence. It MUST include a readable system-relationship diagram when relationships can be established.
- **FR-007**: The original game vision MUST define the proposed core and secondary play loops and address merge play, item generation, progression, orders, events, energy, resources, rewards, and session/long-term engagement. For each relevant reference system, it MUST recommend adopt, modify, simplify, exclude, or invent, and explain the player-value rationale.
- **FR-008**: All recommendations MUST preserve Whimsywild's original artwork, characters, story, world, item chains, and personality. The documentation MUST NOT reproduce or propose copying the reference game's artwork, characters, dialogue, storylines, proprietary assets, source code, or distinctive expressive presentation. Reference-game screenshots, if used as evidence, MUST NOT be proposed for integration into the game.
- **FR-009**: The economy and balance specification MUST define proposed resource roles, gameplay sources and sinks, energy rules, conversions, reward cadence, progression relationship, and balancing method. It MUST exclude real-money purchases, paid premium currency, pay-to-win, energy paywalls, and monetization-driven pressure.
- **FR-010**: The economy specification MUST distinguish reference observations, Whimsywild design decisions, and unvalidated modeling assumptions. It MUST NOT invent or claim reference numerical values; proposed numerical targets MUST be traceable to evidence or explicitly labeled as hypotheses for later testing.
- **FR-011**: The existing-project gap analysis MUST inspect and describe the current project as it exists, including its engine/platform direction, board and item model, merge rules, progression, save/load and recovery, UI/input, data-driven content, and art pipeline. It MUST distinguish implemented behavior, partial or unverified behavior, and missing systems, and identify dependencies and architectural risks without prescribing unnecessary rewrites.
- **FR-012**: The master gameplay requirements MUST organize future work into testable functional requirements with observable acceptance criteria, priority, dependencies, and source/design rationale. It MUST distinguish confirmed project principles from proposals that require director approval and provide a basis for later feature-sized Spec Kit work.
- **FR-013**: The package MUST comprise the following documents in the active feature directory: `apk-investigation-report.md`, `gameplay-systems-breakdown.md`, `original-game-vision.md`, `economy-and-balance-specification.md`, `existing-project-gap-analysis.md`, and `master-gameplay-requirements.md`. The investigation report MUST contain a dated progress/evidence index and unresolved research register.
- **FR-014**: This feature MUST remain documentation-only. It MUST NOT add or change gameplay code, game behavior, scenes, production or pending game artwork, or existing player data. Research documents and diagrams are permitted; no gameplay implementation may begin as part of this feature.
- **FR-015**: Major gameplay-direction and economy recommendations MUST be presented for creative-director approval before being treated as approved Whimsywild design.

### Key Entities

- **Evidence record**: A source/build reference, observed condition, finding, evidence class, confidence, and follow-up needed to audit a gameplay claim.
- **Gameplay system**: A player-facing mechanic or loop, its purpose, interactions, dependencies, and evidence status.
- **Design decision**: A proposed Whimsywild treatment of a reference system, categorized as adopt, modify, simplify, exclude, or invent, with rationale and approval status.
- **Economy resource**: A proposed or observed currency/resource with defined sources, sinks, conversions, and relationship to progression; observed and proposed values remain distinct.
- **Project capability**: An existing, partial, unverified, or missing Whimsywild capability and its relationship to a future requirement.
- **Gameplay requirement**: A prioritized future player-facing behavior with acceptance criteria, dependencies, rationale, and approval status.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The investigation report accounts for all eight requested research areas and records a status, evidence boundary, and follow-up for each.
- **SC-002**: Every material gameplay claim in the report is classified as directly verified, inferred, or unknown and includes a source reference and confidence assessment; no unverified claim is described as observed.
- **SC-003**: The six requested documents are present, internally consistent, and cross-reference relevant evidence, system relationships, original recommendations, project gaps, and future requirements.
- **SC-004**: Every system assessed for the original vision has a documented disposition and rationale; every recommendation is checked against the project constitution and the no-microtransaction constraint.
- **SC-005**: The economy proposal identifies resource sources, sinks, and progression relationships and contains no real-money purchase, paywall, or pay-to-win dependency. Any proposed numerical target is evidence-derived or explicitly labeled as an unvalidated hypothesis.
- **SC-006**: The gap analysis classifies the existing project's relevant capabilities as implemented, partial/unverified, or missing, with no undocumented behavior claimed as implemented.
- **SC-007**: Every master gameplay requirement has a priority, observable acceptance criteria, dependencies where applicable, and a traceable rationale.
- **SC-008**: A review of the feature's changes confirms that only research/design documentation and the active Spec Kit feature pointer/checklist were changed; no gameplay code, game assets, scenes, or player data were modified.

## Assumptions

- The user has supplied `C:\rea-targets\gossip-harbor\base.apk` and `split_config.arm64_v8a.apk`; their presence was confirmed, but their contents, build identity, readability, and analyzability remain to be verified during the research phase.
- The REA MCP server is the intended analysis route, as stated by the user. Actual tool access, APK compatibility, and ability to run or observe the game must be confirmed before relying on them.
- This phase is a private design/research exercise for an original personal game, not a commercial clone. Only high-level functional observations are in scope; protected expression and proprietary implementation are excluded.
- Existing project status is documented in `docs/PRODUCTION_STATUS.md`; source files and the active Moonflower feature define the baseline where status prose and current implementation differ.
- This specification authorizes research and documentation planning only. It does not authorize gameplay implementation, asset production, or director-unapproved changes to major game or economy direction.
- No fixed resource-balance numbers are approved by this specification. Any later numerical proposal requires evidence or explicit modeling assumptions and remains subject to review.
