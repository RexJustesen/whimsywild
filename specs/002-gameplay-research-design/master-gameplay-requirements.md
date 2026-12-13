# Master Gameplay Requirements

**Date**: 2026-12-13  
**Status**: Future roadmap, not implementation authorization.  
**Sources**: [Vision/decisions](original-game-vision.md), [economy](economy-and-balance-specification.md), [gap/evidence index](existing-project-gap-analysis.md), [constitution](../../.specify/memory/constitution.md).

Priorities: **P1** foundation/primary player value; **P2** subsequent expansion; **P3** optional complexity only after evidence of need. Dependencies are requirement IDs, not implied by table order. Approval of a constitutional principle does not approve a particular economy, event rule or visual design.

## Requirement register

| ID | Player need | Priority / rationale | Acceptance criteria | Dependencies | Rationale / source | Approval status |
| --- | --- | --- | --- | --- | --- | --- |
| MGR001 | Keep the working merge slice reliable and satisfying. | P1: preserve foundation | Given the current catalog and supported board sizes, generate/move/merge/discard behave as before. Matching nonterminal pairs produce one next-tier item at target; invalid drops/full generation do not change state; discard requires confirmation; milestones/badge survive reopening. | none | D001; B002-B004/B007 | approved existing slice; preserve behavior |
| MGR002 | Recognize and use additional original chains without invalid content. | P2: controlled variety | Given approved definitions, every chain has unique stable IDs, a reachable producer and a valid terminal tier. Cycles/unknown successors reject explicitly. Existing Moonflower saves migrate without losing items/progress. No unapproved sprite appears. | MGR001, MGR012, MGR015 | D010; B003/B009 | needs director decision on chain/content scope |
| MGR003 | Fulfill understandable character requests using deliberately selected items. | P1: gives merges purpose | A request shows its required items and exact reward before confirmation. Valid fulfillment consumes only selected required items and completes once; missing/locked items or repeated confirmation do not consume/grant anything. Every offered mandatory request has an unlocked reachable producer. | MGR001, MGR004, MGR012, MGR016 | D004; economy transaction rules; B004 gap; requested producer core | needs director decision |
| MGR004 | Earn/spend gameplay resources without duplicate or partial transactions. | P1: economy correctness | An approved reward changes the balance once with its fulfillment. Duplicate claim, insufficient balance, interruption and failed save leave a consistent recoverable snapshot and truthful UI status. All amounts/IDs validate; no real-money source, paid premium resource or paid skip exists. | MGR012 | D003; ER002; B005-B006 | approved no-microtransaction constraint; economy details need approval |
| MGR005 | Turn earned progress into visible estate restoration and reachable new goals. | P1: long-term purpose | A project displays its approved cost/prerequisites before spending. Successful purchase commits balance, completion and unlocks together; invalid/repeated purchase leaves state unchanged. A new request cannot demand a still-locked producer. | MGR003, MGR004, MGR012, MGR015 | D005; R006-R007; ER002 | needs director decision on costs/gates/design |
| MGR006 | Continue ordinary play without buying energy or waiting for a mandatory meter. | P1: player respect | With no boost/event participation and no purchase, every mandatory goal remains reachable through ordinary gameplay. Free Moonflower generation stays available whenever board/save state permits; rejected generation spends nothing. No compulsory ad or paid recharge is offered. | none | Constitution; D002; ER001/ER004 | approved constraints; exact energy design needs director decision |
| MGR007 | Manage board pressure without accidental loss or paid capacity. | P3: add only if needed | Before implementing storage, demonstrate a player need in board-pressure tests. If approved, move-to-storage/return validates exact items and capacity, saves atomically, rejects without loss, and cannot be purchased. Confirmed discard remains available and never auto-deletes an item. | MGR001, MGR012 | D009; B002/B007 | needs director decision; storage deferred |
| MGR008 | Explore a distinctive original seasonal realm. | P1: events are a product pillar | An approved first event clearly states its objective, entry/expiry rules and optional rewards. One distinct rule is taught through playable guidance. Event objectives use reachable content and stable reward IDs; leaving/reopening restores the appropriate event state without damaging the estate. | MGR001, MGR004, MGR012, MGR013, MGR015 | Constitution; D006; ER003 | approved event direction; specific rules need director decision |
| MGR009 | Return after an absence without punishment. | P1: respectful engagement | Missing/ending an event cannot remove completed permanent projects/rewards or block permanent progression. A clock change or ambiguous expiry does not silently erase state. Return UI shows an available permanent goal; no compulsory streak or notification subscription is required. | MGR008, MGR012 | Constitution; D008; U003 reference rules unknown | approved constraints; expiry/return treatment proposed |
| MGR010 | Learn the actual play loop and understand the next goal. | P1: first-session clarity | Original guidance teaches generation, movement, valid merge, invalid action, fulfillment and truthful save state in playable steps. Narrative is skippable without breaking tutorials. Five uncoached first-time playtests complete the approved slice loop with recorded assistance/outcomes; do not count coached engine actions. | MGR001, MGR003 | D007; B008; first-slice validation gap | proposed expanded onboarding; existing playtest gate retained |
| MGR011 | Play a readable, responsive Android-first interface. | P1: target-platform gate | Configure/export the actual Godot project and execute it offline on an isolated Android target. Validate supported boards/critical dialogs, primary targets at least 48x48 reference pixels, text at least 14 rendered pixels at the reference phone view, and accepted action-to-visible-feedback within the approved 100 ms target. Record actual device/view/input/save conditions and failures; Windows/headless checks do not substitute. | MGR001 | First-slice approved targets; B001/B007-B008 | existing targets; expanded state matrix proposed |
| MGR012 | Keep progress through upgrades, save failures and recovery. | P1: shared prerequisite | A versioned migration preserves current board/milestones/badge and adds only approved new state. New consumption/reward/spend/unlock state commits together. Fault-injected writes, retries, queue saturation and recovery choices preserve valid candidates and prevent partial transactions. Unknown versions do not silently reset data. | none | Constitution; D010; B005-B006 | approved preservation principles; schema extension needs feature approval |
| MGR013 | Use the permanent loop offline with validated content. | P1: local-first architecture | With networking unavailable, installed validated content supports the permanent loop/save/reopen. Missing/invalid content is reported explicitly, never converted to false success or a new save. Any downloaded content validates before use; arbitrary downloaded scripts never execute. | MGR012 | Constitution; B001/B005 | approved constraints; content delivery details deferred |
| MGR014 | Understand success/failure without relying on color or inaudible feedback. | P1: accessible satisfaction | Merge/rejection/goal/save states have distinguishable text/shape feedback and tested contrast. Confirm merge audio is audible in an actual run, not merely an audio-player flag. Verify the updated rendered-text/state matrix and recovery controls; record limitations rather than claiming a complete audit from color calculations. | MGR001 | Constitution; B007-B008; production validation gaps | approved principles; expanded UI details proposed |
| MGR015 | See cohesive original artwork with cleared provenance. | P1: production gate | Every production asset has source/license/rights and approval recorded. Pending artwork is excluded from game imports/scenes. Exact character/estate/chain designs are separately approved. Reference APK art, dialogue, source and screenshots never become Whimsywild content. | none | Constitution; B009; D001/D005-D007 | approved gates; individual designs unapproved |
| MGR016 | Merge into a reusable in-board producer, then tap it to create useful chain inputs in empty tiles. | P1: explicit director-requested core loop | Given approved original component/producer definitions, eligible matching merges create the specified producer tier at the target and clear the source. A deliberate activation leaves the producer intact and adds one defined output to an empty tile, with clear feedback. Output items follow their approved merge chains. Full board, invalid producer or blocked save rejects explicitly without overwriting items, losing the producer or spending a charge. Reopening preserves producer/output state; interrupted/repeated delivery cannot partially spend or double-grant. Preserve the current Moonflower slice through explicit migration. No copied reference assets, paid recharge or mandatory waiting dependency. | MGR001, MGR006, MGR012, MGR015 | Director E035; D011; ER005; B010; bounded reference E033/E036-E038 | approved functional direction; exact original chains, output/placement rules, limits and economics need approval in a new feature |

## Delivery order

1. **Preserve and validate**: MGR001, MGR006, MGR011-MGR015. Do not claim existing Android, audible-output, post-change readability or first-time tests passed.
2. **Specify the requested producer core**: D011/MGR016, original content and
   economic decisions, then migration/activation tests. This is not a gameplay
   change authorized by the research feature.
3. **Approve/specify the goal loop**: D003-D005/D010, then MGR004, MGR003 and
   MGR005. Implement migration/transactions before consumption or spending.
4. **Prototype the first seasonal realm**: approve D006, then MGR008-MGR009.
   Missing an event must not block the permanent loop.
5. **Expand only where justified**: MGR002; MGR007 only after capacity evidence
   and director approval.

MGR010's expanded end-to-end onboarding follows the order system; first-slice uncoached playtests can proceed earlier independently.

## Before implementation

The [online evidence ledger](apk-investigation-report.md), E042-E060, adds
research rationale without approving new scope or changing dependencies:
producer/product-chain clarity for MGR016 (E047-E048), goal-directed merging
for MGR003 (E044), short/long-session work and no paid relief for MGR006
(E053-E054), skippable original narrative for MGR010 (E055), and transparent,
nonpunitive events for MGR008-MGR009 (E051/E057). Test these hypotheses rather
than treating reviews or fan tables as runtime facts.

Saved-source E061-E075 adds reported energy and event detail, without changing
requirement dependencies or approvals. Use E069-E073 to evaluate an original
MGR008 event's interaction/resource flow and explicitly specified rollover/
expiry behavior. E067's paid-refill model is not adopted; E074's utility items
are not requirements. Full producer/board/order subarticles remain missing.

Use feature-sized Spec Kit specifications/plans/tasks for approved work. Decide exact economics, order selection/cancellation, estate gates and event rules with the director. Reuse existing modules and validators; avoid an unnecessary framework or save rewrite.

Reference-specific research still has U001-U006 open. MGR016 captures explicit
director direction and bounded producer observations, not recovered exact tuning.
No requirement in this file was implemented or platform-certified here.
