# Whimsywild Asset Register

**Date opened:** 2026-12-11  
**Policy:** Nothing in a pending-approval directory is approved for production use.

| Asset / batch | Creator or source | License / rights status | Intended use | Approval |
| --- | --- | --- | --- | --- |
| `001-moonflower-concept` (3-tier concept sheet and derived crops) | Original output from the Copilot image-generation tool, generated 2026-12-11; no external source asset intentionally supplied | Commercial-use, redistribution, and modification terms for generated output have not been independently reviewed. Do not treat this entry as legal clearance. | Visual-direction reference only; not a production sprite | Retained as a visual reference; rights review pending |
| `002-generator-and-marks-concepts` (generator and bronze/silver/gold marks, 3 rounds, crops and cutouts) | Original output from the Copilot image-generation tool, generated 2026-12-11 and 2026-12-14; no external source asset intentionally supplied | Commercial-use, redistribution, and modification terms for generated output have not been independently reviewed. Do not treat this entry as legal clearance. | In-board generator (G2-A teal crescent dispenser) and marks (direction A, round 3) | **Approved 2026-12-14** as prototype sprites; integrated via `assets/sprites/` |
| `003-moonflower-plants-concept` (seed, sprout, bloom, plus revision 2) | Original output from the Copilot image-generation tool, generated 2026-12-14; references were earlier generated batches only | Same as above: generated-output terms not independently reviewed. | Seed, sprout and bloom sprites matching the generator and marks | **Approved 2026-12-14** after revision 2 (larger seed, stronger bloom outline, shadows removed); integrated via `assets/sprites/` |
| **Production prototype sprites** `assets/sprites/items/moonflower_{generator,seed,sprout,bloom}.png` (192x192) and `assets/sprites/marks/{bronze,silver,gold}_marks_{icon,large}.png` (96x96 and 128x128) | Derived programmatically from the batch 002 and 003 cutouts (background removal, shadow removal, bloom outline, premultiplied-alpha resize); originals preserved in the batches | Inherits the batches' unreviewed generated-output rights; **not cleared for release** | Board cells, marks bar, and order-panel reward icon, loaded by `scripts/ui/item_art.gd`; text fallback if a file is missing | Approved as prototype sprites 2026-12-14 |
| Temporary text-and-color cell labels (`Seed`, `Sprout`, `Bloom`, `Gen`) in `scripts/ui/board_view.gd` | Original, programmatic; no image files | No third-party rights involved | Now only a fallback when a sprite file is missing, plus accessibility tooltips | Superseded by the sprites above |

## Temporary gameplay values (not approved economy)

These ship as editable data so the loop can be tested. They are test hypotheses, not approved tuning; any change to final values is a director decision.

| Value | Where | Current setting |
| --- | --- | --- |
| Currency "marks" with three tiers: `bronze_marks`, `silver_marks`, `gold_marks` (working design) | `scripts/game/economy_state.gd` | Gameplay-earned only; no purchase or advertisement source; bronze pays generator cost |
| Visitor requests: `moonflower_first_request` Bloom ×1 → 4 bronze; `moonflower_second_request` Sprout ×2 + Bloom ×1 → 3 silver; `moonflower_third_request` Bloom ×3 → 1 gold (role `Visitor` is a placeholder, no character design) | `data/orders.json` | Chain of three; no replacement after the gold request |
| Generator `moonflower_generator` | `data/generators.json` | Level 1, free (`activation_cost` 0), no cooldown, outputs `moonflower_seed` |

## Registering future assets

For every external asset, record the exact creator, source URL, individual license, attribution text, commercial-use permission, redistribution and modification permissions, access date, and restrictions. Reject unclear or incompatible terms. For original/generated artwork, record the prompt/brief, tool or author, creation date, source files, any supplied reference inputs, and a rights review status.

Update this register when a batch is approved, rejected, revised, or moved into production. Preserve its provenance and decision history.
