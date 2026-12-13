# Economy and Balance Specification

**Date**: 2026-12-13  
**Status**: Original proposal requiring director approval; illustrative values are not approved balance.  
**Sources**: [Vision](original-game-vision.md), [baseline](existing-project-gap-analysis.md), [evidence boundaries](apk-investigation-report.md).

## Non-negotiable boundaries

No real-money purchases, paid premium currency, paywalls, paid energy, pay-to-win, compulsory advertisements, punitive streaks or mandatory waiting dependency. All progress resources must have gameplay-earned sources. The current free Moonflower generator remains unchanged in this documentation phase.

Reference observations now include displayed balances/request reward (E041) and
a 100-to-99 energy change across one assisted producer activation (E037).
These are not general cost, cap, recovery, grant or progression rules. No
reference numerical tuning is adopted below; E028 still does not decode values.

## Online evidence and balancing implications

Google Play describes energy recovery/bottles/ads/event rewards (E046); the fan
guide reports coins funding chores/story progress (E049-E050). Third-party
item tables publish output/timing/price fields (E047/E052), but those values
are not validated for the local APK or approved for Whimsywild.

Sample reviews disagree on free-play comfort and report energy/high-order
friction (E053-E054). Treat this as a reason to measure work per goal,
blocked-board frequency and meaningful short/long-session progress, not proof
of hidden drop manipulation or a formula for pricing relief. Preserve ordinary
free production and nonpunitive event principles. Numeric conversion examples,
timers, probabilities and self-reported spending are not imported into ER001-ER005
or H001.

The saved guide now gives explicit reported recovery/cap/refill values
(E066-E067). Keep them in the research ledger only: no timer/refill test was
performed and no paid-energy model is adopted. Its coin/chore/XP relationship
(E068) informs possible experiments, not approved restoration costs.
Event rollover differences and prestige resets (E072-E073) highlight accounting
and state-preservation risks; they do not approve automatic loss/reset behavior.
Utility rows (E074) are documentation, not new boost/split/upgrade requirements.

## Resource and flow register

| Resource ID / name | Evidence/design status | Sources / sinks / conversions | Progression relationship | Value and unit | Risk / guardrail |
| --- | --- | --- | --- | --- | --- |
| ER001 / Moonflower items | Whimsywild-proposal | Source: existing free seed generation (B002-B003). Conversion: two matching nonterminal items become one next-tier item. Proposed sink: explicit order fulfillment. Existing sink: confirmed discard. No currency sale. | Supplies authored requests; current three milestones stay intact. | Existing tiers 1-3. One bloom requires four seeds and three merges from an empty board with no losses; derived from current source, not reference data. | Full-board rejection must not consume a resource. Discard requires confirmation; orders must not consume unintended items. |
| ER002 / Restoration marks (working name) | Whimsywild-proposal | Source: once-only completed order rewards. Sink: explicit estate-project purchases. No cash source, exchange shop, automatic sale, refund loop or energy purchase. | Provides visible progress toward estate projects; exact costs undecided. | Integer marks; reward/cost values unapproved. | Duplicate claims and spend/grant partial commits must be impossible within a valid save state. No unreachable mandatory project. |
| ER003 / Event objective progress | Whimsywild-proposal | Source: explicitly completed event objectives. Sink: none as a spendable currency; an objective total tracks optional reward eligibility. No conversion to required estate currency proposed. | Supports seasonal goals without making an event necessary for permanent progression. | Counts of completed objectives; thresholds undecided. | Expiry cannot reverse a permanent grant. Reward claims need stable IDs; calendar changes must not silently delete evidence. |
| ER004 / Optional magic boost | Whimsywild-proposal, deferred | If approved: earned from explicit optional goals; consumed only after choosing an optional enhancement. No automatic ordinary-generation cost, paid source or required regeneration timer. | Supplements, never enables, the ordinary loop. | No cap, charge count, multiplier or timer approved. | Without a boost, every mandatory goal must remain reachable. Omit the system until a distinct benefit is demonstrated. |
| ER005 / Original in-board producer | Whimsywild-proposal; functional loop requested | Source: merge approved original producer-chain components. Conversion: matching eligible producers/components advance according to approved definitions. Deliberate activation creates a defined chain input in an empty tile; producer remains. No sale or paid recharge. | Enables reachable item chains and requests; preserve the existing external seed generator during this research phase. | Exact component/output tables, placement policy, upgrade benefits and any optional charges/timers unapproved. Ordinary free production is proposed, not copied from E037. | Full board, invalid/inactive producer or blocked save rejects explicitly without consuming components/charges or overwriting items. Producer and output commit together; no mandatory waiting or exhausted-only path to required goals. |

## Producer-loop design boundary

D011 approves the requested high-level interaction, not the reference food
identity or energy economy. Specify original fantasy producers and original
component/output chains in a later feature. Production must preserve the
producer, use only empty cells and make outputs useful in reachable merge goals.
Repeated activations must not double-grant from one accepted action; interrupted
or rejected activations must not partially spend/grant. Persist producer
identity/tier and any approved state through explicit migration.

One observed output does not establish random selection, nearest-cell placement,
depletion or cooldown. If output variety is proposed, validate goal reachability
and a nonpunitive fallback rather than claiming a recovered reference rule.

## Transaction rules

Order completion must validate the active order, exact item selection, prerequisites and reward before changing state. Item consumption, order completion, reward receipt and resource balance enter one versioned snapshot. Repeating a completion for the same stable ID gives no additional reward and does not consume items.

Project purchase similarly commits cost, project completion and unlocks together. Insufficient balance or an unmet prerequisite leaves all state unchanged and gives explicit feedback. Save failure must never be presented as confirmed progress.

Extend the existing snapshot/session protocol with an explicit migration. Do not append new state to format version 1 without version handling: its validator currently requires exact fields. A rollback to an older valid local state can roll back both reward receipts and balances; this is not server-backed anti-cheat, and should not punish a player recovering a save.

## Reward cadence and reachability

Propose a visible reward for each fulfilled request and an understandable next estate goal. Do not award spendable marks for every move/merge: that would enable meaningless action farming and obscure the purpose of orders.

New requests must use unlocked producers and reachable item tiers. A mandatory progression path must not require a seasonal reward, a boost, a purchase or waiting for a timed resource. When there is no active event, the permanent loop remains available.

Exact request count, complexity, reward cadence and project costs require modeling and playtests; do not promise a minutes-per-level pace from unmeasured interaction times.

## Illustrative hypothesis, not approved tuning

**H001**: An illustrative order consumes one Moonflower bloom and awards **4 marks**; an illustrative project costs **12 marks**. These are original unvalidated test assumptions, not reference values or a recommended final economy.

With an initially empty board, no items/marks in stock, no discards, no other rewards and repeatable availability of this example request:

- Three completed orders fund the project: `3 * 4 = 12` marks.
- They require twelve seeds and nine merges: `3 * 4` seeds and `3 * 3` merges.
- Completing the project leaves zero marks and must not replay the three order rewards.

This is a deterministic work-count example, not a session-time estimate. In a full board, generation must reject without spending marks; after a save failure, fulfillment must not duplicate rewards on retry. If H001 creates repetitive busywork in testing, revise the authored goals/costs rather than adding paid skips.

## Balance methodology and exploit checks

1. Build a deterministic model from approved chain definitions, producer outputs, order requirements, rewards and project costs. Validate nonnegative integer amounts, valid item IDs and an acyclic/reachable unlock graph.
2. Calculate generated-item and merge work for every mandatory goal, including prerequisites. Simulate board capacity and item consumption; do not equate raw work counts to playtime.
3. Test duplicate claims, double taps, insufficient funds, interrupted consumption/grant/spend, older-save recovery and missing content. Preserve a consistent state or an explicit recoverable error.
4. Playtest short and long sessions with no event/boost participation. Measure clarity, repetitive work, blocked-board frequency and meaningful choices; collect feedback without accounts or paid analytics.
5. Rebalance only through director-reviewed data changes and rerun reachability/transaction tests. Document each assumption and actual result.

No balance simulation was run for a future implemented economy; the illustrative
arithmetic is checked separately. H001 models the existing external seed source,
not the extra assembly work or outputs of ER005. Recalculate work/capacity after
producer definitions are approved. [Requirements](master-gameplay-requirements.md)
define the future implementation gates.
