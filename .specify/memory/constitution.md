<!--
Sync Impact Report
Version change: (unratified template) → 1.0.0
Modified principles: none (initial adoption; all placeholders replaced)
Added sections: Core Principles I–V (Product Vision, Player Experience, Technical Principles,
  Art Principles, AI Production Principles); Approval Requirements; Quality Standards and
  Development Methodology; Governance
Removed sections: none
Follow-up TODOs: none
-->
# Whimsywild Project Constitution

## Core Principles

### I. Product Vision
Whimsywild MUST be a polished, cute, strictly 2D fantasy merge game.

- The player inherits a magical estate connected to forgotten realms. They restore the estate,
  discover magical creatures, complete merge chains, fulfill character orders, collect rewards,
  and explore seasonal event worlds.
- Events are a primary motivation for playing.
- The experience MUST support both short and long play sessions.

### II. Player Experience
Player respect and satisfying play are non-negotiable.

- Gameplay MUST feel satisfying and responsive.
- Merging MUST have clear visual and audio feedback.
- Progress MUST feel meaningful, and players MUST be able to understand their goals.
- Events MUST feel special and distinct.
- Missing an event MUST NOT punish permanent progression.
- The game MUST NOT include forced advertisements, pay-to-win mechanics, or punitive streak
  systems.
- Artificial waiting MUST NOT be the primary progression mechanic.

### III. Technical Principles
- The game MUST be built with Godot 4 (stable) and GDScript, and MUST be strictly 2D.
- The primary target is an Android-first mobile experience, with Windows development support.
- Systems MUST be modular and reusable, and content MUST be data-driven.
- Gameplay MUST be local-first.
- The save system MUST be reliable and versioned.
- Important gameplay logic MUST be covered by automated tests.
- Downloaded content MUST be validated before use.
- Arbitrary downloaded scripts MUST NEVER be executed.

### IV. Art Principles
- Art MUST follow a cute, illustrated storybook fantasy style with a cohesive visual identity.
- Perspective, lighting, shading, and proportions MUST be consistent.
- Silhouettes MUST be strong and artwork MUST be readable at mobile scale.
- Free, appropriately licensed assets SHOULD be preferred; original artwork MUST be created
  when suitable assets cannot be sourced.
- An asset provenance and licensing record MUST be maintained.
- All production artwork MUST receive user approval before integration.

### V. AI Production Principles
The user is the creative director and product owner. AI agents are responsible for research,
design proposals, implementation, artwork discovery, asset production, testing, and
documentation.

- Agents MUST work proactively and independently within approved project constraints.
- Agents MUST NOT repeatedly ask the user to perform technical work they can perform themselves.
- Decisions requiring creative direction MUST be presented as clear approval requests.
- Agents MUST NOT silently change approved artwork, core gameplay principles, or architecture.

## Approval Requirements

The user MUST approve:

- Major gameplay direction changes.
- New art styles.
- New primary character designs.
- Major environment designs.
- Production asset batches.
- Major economy changes.
- External service subscriptions or paid tools.
- Release-ready builds.

Routine implementation and testing do not require individual approval.

## Quality Standards and Development Methodology

A feature is not complete merely because code exists. A feature is complete only when it:

- Meets its specification.
- Passes relevant automated tests.
- Is manually testable.
- Has no known critical defects.
- Includes updated documentation.
- Preserves existing player data.
- Works on the intended target platform.

Development methodology:

- GitHub Spec Kit MUST be used for specification-driven development.
- Every major feature MUST have a specification, an implementation plan, and an actionable
  task list.
- Analysis and quality checks SHOULD be run before implementation where appropriate.
- Testing MUST NOT be skipped to increase implementation speed.
- The user operates primarily as director, reviewer, and approver.

## Governance

This constitution supersedes other project practices. Amendments MUST be documented, MUST be
approved by the user (product owner), and MUST include a migration plan for affected specs,
plans, and tasks. Constitution versions follow semantic versioning: MAJOR for backward
incompatible principle removals or redefinitions, MINOR for new principles or materially
expanded guidance, PATCH for clarifications and wording fixes. Specifications, plans, task
lists, and reviews MUST verify compliance with this constitution, and any deviation MUST be
explicitly justified and approved by the user.

**Version**: 1.0.0 | **Ratified**: 2026-12-11 | **Last Amended**: 2026-12-11
