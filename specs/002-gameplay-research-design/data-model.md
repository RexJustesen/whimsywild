# Research Data Model: Gameplay Research and Design Blueprint

**Date**: 2026-12-13

**Feature**: [spec.md](spec.md)

**Plan**: [plan.md](plan.md)

This model defines the records used across the research documents. It describes documentation content, not game runtime data.

## Evidence Record

Represents one claim and the evidence needed to audit it.

| Field | Required | Rule |
| --- | --- | --- |
| Evidence ID | Yes | Unique within the research package; stable across document references. |
| Claim | Yes | One bounded statement; avoid combining independent observations. |
| Research area | Yes | One or more of the eight areas listed in the specification. |
| Evidence class | Yes | `directly verified`, `inferred`, or `unknown`. |
| Source | Yes | APK file and hash, REA evidence ID/tool, runtime capture/log reference, inspected project file, or other source. |
| Observation conditions | When applicable | Build, device, screen, user state, event/time, and action conditions needed to interpret the evidence. |
| Confidence | Yes | `high`, `medium`, `low`, or `not assessed`, with a short reason. |
| Limitation/follow-up | When applicable | What evidence is missing and what would resolve it. |

**Validation**: A directly verified claim must have an observed source and conditions. An inference must state its reasoning and cannot be described as runtime behavior. Unknown claims must state why they remain unknown. No source means no factual claim.

## Research Area

Tracks coverage for each of the eight categories: merge gameplay; energy; currency/economy; orders/objectives; progression/unlocks; events/engagement; UI/interactions; retention.

| Field | Required | Rule |
| --- | --- | --- |
| Area ID/name | Yes | Stable category name matching the specification. |
| Coverage status | Yes | `not started`, `investigated`, `partially investigated`, `inaccessible`, or `not present in accessible evidence`. |
| Evidence references | Yes | Evidence IDs supporting the status and substantive claims. |
| Limitations | Yes | Explain missing static/runtime/account/progression/time coverage. |
| Follow-up | Yes | Next observation needed, or explain why no practical follow-up is available. |

**State progression**: `not started` → `investigated`, `partially investigated`, `inaccessible`, or `not present in accessible evidence`. The last four states are not interchangeable. Findings may be added over time without erasing earlier limitations.

## System Relationship

Represents a supported dependency or interaction between systems.

| Field | Required | Rule |
| --- | --- | --- |
| Relationship ID | Yes | Unique within the package. |
| From/to systems | Yes | Both endpoints refer to documented systems. |
| Relationship | Yes | Describe the player-facing or resource/progression relationship. |
| Evidence references | Yes | Support the relationship or label it as a Whimsywild proposal. |
| Status | Yes | `observed`, `inferred`, or `proposed`. |

Do not draw an inferred or proposed edge as an observed dependency. Diagrams must use a legend.

## Design Decision

Represents an original Whimsywild treatment of a reference system.

| Field | Required | Rule |
| --- | --- | --- |
| Decision ID | Yes | Unique within the package. |
| Reference system | Yes | Cite evidence IDs or explicitly state that the idea is original. |
| Disposition | Yes | `adopt`, `modify`, `simplify`, `exclude`, or `invent`. |
| Player-value rationale | Yes | State intended player benefit and relevant trade-off. |
| Constitution check | Yes | Confirm consistency or flag a conflict. |
| Approval status | Yes | `proposed`, `approved`, `rejected`, or `needs director decision`; only director input can change approval. |

## Economy Resource and Flow

Represents a currency, energy value, item resource, source, sink, or conversion.

| Field | Required | Rule |
| --- | --- | --- |
| Resource ID/name | Yes | Stable descriptive name; do not imply a currency exists unless evidenced. |
| Evidence/design status | Yes | `reference-observed`, `Whimsywild-proposal`, or `unvalidated-hypothesis`. |
| Sources and sinks | Yes | Separate earning, spending, conversion, and cap/regeneration behavior. |
| Progression relationship | Yes | Explain how the resource affects player goals or session pacing. |
| Value and unit | When numeric | Provide source and method; hypotheses must be labeled and not stated as observed. |
| Risk/guardrail | Yes | Address scarcity, exploits, frustration, or unintended gating without introducing monetization. |

**Validation**: No real-money source, paywall, pay-to-win use, or fabricated reference number is permitted.

## Project Capability and Gap

Represents an existing Whimsywild capability or a missing/partial area.

| Field | Required | Rule |
| --- | --- | --- |
| Capability | Yes | Specific player-facing behavior or supporting system. |
| Status | Yes | `implemented`, `partial`, `unverified`, or `missing`. |
| Evidence | Yes | Source file/line, test, production status note, or runtime observation. |
| Gap/dependency/risk | Yes | Explain what is absent, needed, or potentially affected. |
| Related requirement | When applicable | Link to one or more future master requirements. |

An unverified status must not be upgraded to implemented based on an outdated status note alone.

## Master Gameplay Requirement

Represents a future player-facing behavior, not an implementation task.

| Field | Required | Rule |
| --- | --- | --- |
| Requirement ID | Yes | Unique and stable in the master requirements document. |
| Player need | Yes | State the behavior/outcome and why it matters. |
| Priority | Yes | P1/P2/P3 with a short rationale. |
| Acceptance criteria | Yes | Observable, testable scenarios with clear preconditions and outcomes. |
| Dependencies | Yes | Explicit prerequisites; use none when independent. |
| Rationale/source | Yes | Evidence IDs, project gaps, constitution, or director-reviewed decision. |
| Approval status | Yes | Distinguish approved constraints from proposed major design/economy direction. |

## Evidence Integrity Rules

1. Preserve original evidence IDs and file hashes in every cross-reference.
2. Distinguish static analysis, runtime observation, and project-source evidence.
3. A missing class, string, permission, or screen is not proof that a gameplay system does not exist.
4. Record failed, partial, and inaccessible attempts; do not convert them into a success-shaped empty result.
5. Keep game screenshots or expressive content out of production assets and original-game proposals.
