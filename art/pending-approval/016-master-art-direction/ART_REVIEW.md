# Asset Review: 016-master-art-direction

**Status: APPROVED as concept direction by the director on 2026-12-15 ("I approve everything else"). Wick round 2 (full body and seven portraits) and the outbound crate were approved later the same day and promoted to `assets/`. Not rights-reviewed. The Lanternshroom sprites are promoted to `assets/sprites/botanicals/lanternshroom/` when the Lanternshroom items go into the game.**  
**Generated:** 2026-12-15 with the Copilot image-generation tool (credits authorized by the director). Style references supplied: the approved batch 002 and 003 sprites.

Start with `contact-sheet.png`.

## Important: what I could and could not check

The generation tool returns files but I could not view their pixels, so **I have not visually judged any of these images.** I verified only file existence, format, dimensions, transparency, and sprite separation by program. Whether Wick matches his written design, whether the lanternshroom tiers read as one family, whether the style matches the approved sprites, and whether the Nursery and Verdant Hollow have a distinct identity are for **your eyes**.

## What is here (checkpoints 1 to 4)

| # | Checkpoint | File | Dimensions | Programmatic checks |
| --- | --- | --- | --- | --- |
| 1 | Master art direction | `guides/MASTER_ART_DIRECTION.md` | n/a | Contains all nine guides and export standards |
| 2 | Primary nursery | `round-1/nursery-neglected.png` | 1024 x 1536 | File and size OK; opaque (concept, not a layered asset) |
| 3 | Primary companion (Wick) | `round-1/wick-model-sheet.png` | 1536 x 1024 | File and size OK; opaque |
| 4 | First botanical family | `round-1/lanternshroom-family-sheet.png`, `cutouts/`, `previews/` | sheet 1536 x 1024; 5 sprites | Transparent background; exactly 5 separate subjects found; each saved as its own PNG and as a 192 x 192 preview |
| 5 | First dimension visual identity | `round-1/verdant-hollow-background.png` | 1024 x 1536 | File and size OK; opaque |

Written source for the design: `docs/bible/characters/wick_candlewhisk.md`, `docs/bible/dimensions/verdant_hollow.md`, `docs/bible/nursery.md`.

## Known limits (honest list)

- Wick: one model sheet only. No separate sprite, portrait, or expression sheet. Those follow your approval (staged workflow).
- Lanternshroom previews are each normalized to a 90 percent fill, so relative size between tiers is not preserved yet.
- The cutouts are programmatic and not hand-finished.
- Backgrounds are single flat images, not layered; the "calm lower two-thirds" requirement for the board is **unchecked**.
- Rights for generated output are unreviewed (T131).
- No in-engine, Android, or touch check.

## Decisions for the director

1. **Master art direction:** approve `guides/MASTER_ART_DIRECTION.md`, or request changes.
2. **Wick's design:** approve the model sheet, or say what to change (silhouette, palette, accessories).
3. **Neglected Nursery:** approve as the stage 0 reference.
4. **Verdant Hollow identity:** approve as the Hollow's reference.
5. **Lanternshroom family:** approve the five-tier chain, or request changes (tier count, silhouette).
6. **Bible canon (T107):** approve the names, story, six dimensions, and nursery plan in `docs/bible/`.

I will not generate character sprites, expressions, or more botanical families until you respond.

## Files

`contact-sheet.png`, `round-1/` (untouched generated sources), `cutouts/`, `previews/`, `guides/`, `asset-manifest.json`, `licenses.json`
