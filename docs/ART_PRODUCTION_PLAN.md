# Initial Art Production Plan

**Status: Direction approved for planning; no production art approved**  
**Date:** 2026-12-11

The creative director approved the broad visual direction, first three chain themes, character role slots, and estate concept for further design on 2026-12-11. The sequence below is a planning basis, not a locked content roadmap. No production scenes or artwork are approved. The generated sheet is retained as a visual reference only.

## Proposed merge chains

| Order | Working theme | Illustrative progression | Why start here | Approval state |
| --- | --- | --- | --- | --- |
| 1 | Enchanted moonflower | Magical seed → potted sprout → flowering plant | Tests the proposed palette, silhouette, and item readability in a compact botanical chain. The three-stage sheet is only a visual reference. | Theme approved for planning; exact tiers need design |
| 2 | Estate pantry | Gathered berries → prepared preserve → finished berry tart | Adds warm food materials and a different shape/material vocabulary from plants. Exact item stages remain flexible. | Theme approved for planning; exact tiers need design |
| 3 | Garden restoration | Weathered stone → shaped stonework → restored fountain feature | Connects merge rewards to visible, permanent estate improvement. Keep the final placement/reward loop for a gameplay spec. | Theme approved for planning; exact tiers need design |

The exact number of tiers, item names, generators, recipes, and rewards are not decided here. Those are gameplay/product decisions to specify before implementation.

## Approved character role placeholders

These role slots were approved as placeholders for further planning. Identities, names, and appearances remain undecided:

1. **Estate guide/caretaker** — introduces the inherited grounds and helps explain early goals.
2. **Garden neighbor or forager** — provides a natural first connection to plant and pantry requests.
3. **Realm visitor** — establishes a story bridge to later limited-time worlds without making missed events necessary for permanent progress.

Names, personalities, visual designs, story arcs, and whether the player avatar is shown require creative-director approval.

## Proposed permanent estate environment

The creative director approved further design of a persistent, welcoming hub centered on an old manor facade and an overgrown garden courtyard, with a visibly repairable greenhouse or garden structure as an early focal landmark. Use clear, modular restoration areas and consistent gentle three-quarter / top-down scene perspective; keep event-world dressing distinct while preserving the permanent estate's visual identity.

The specific camera, layout, architecture, landmarks, and restoration order remain undecided. No scene or environment art is included in this setup.

## Production sequence after approval

1. Refine the approved working art direction and palette in `docs/ART_BIBLE.md`.
2. Detail exact chain tiers, character identities/designs, and estate layout for creative review.
3. Keep the exploratory moonflower batch at `art/pending-approval/001-moonflower-concept/` as a direction reference only; rights remain unverified.
4. After exact chain details are approved, prepare cohesive item tiers, individual transparent production files, mobile-scale previews, and a complete manifest/license review in a new pending batch.
5. Submit that batch for explicit approval. Only then may approved files move to production asset folders.
6. Specify the first gameplay feature with Spec Kit before implementing merge systems or scene integration.

## Known production constraints

- Godot 4.8 and the official VS Code Godot Tools extension are installed; the project and its blank main scene open in the Godot editor. There is not yet an in-game art scene to visually validate.
- Original artwork generation is available; local image cropping/resizing is available through Windows .NET `System.Drawing`. Python image libraries and a dedicated image editor/CLI were not found.
- Web research and direct downloads are available, but no external asset has been selected or accepted; each license will need individual verification.
- The repository is on `main` but has no commits yet; current files are untracked.
