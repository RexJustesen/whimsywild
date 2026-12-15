# Asset Review: 003-moonflower-plants-concept

**Status: APPROVED by the director on 2026-12-14 for use as prototype sprites, with the revisions below. Integrated into the game from `assets/sprites/`. Rights review still open.**  
**Batch type:** One generated plant set, plus transparent cutouts of the plants and of the approved-direction generator and marks (from batch 002).  
**Proposed use:** Replace the text-and-colour placeholders for Seed, Sprout and Bloom so they match the approved generator and marks.

## Director decision (2026-12-14)

The director asked for a **larger seed** and **stronger bloom outlines**, and then for all ten cutouts to be used as prototype sprites. Both changes were made (`revision-2/`), the director's request counts as approval of the revised set, and the sprites were integrated. The pending-approval originals are preserved unchanged.

### Revision 2 (`revision-2/`, `before-after.png`)

| Change | Detail |
|---|---|
| Larger seed | The faint glow rays were removed so the seed body fills the cell (about 80% of the sprite canvas instead of about 55%). |
| Stronger bloom outline | A plum band was blended into the existing rim and a plum outer contour about 6 px wide (at the 475 px source size) was added. Cream petals now separate from the cream cell. |
| Ground shadows removed | Applied to seed, sprout and bloom. The outline otherwise traced the shadow and left a dark ring under the pot. |

### Production sprites

Premultiplied-alpha Lanczos resize onto transparent square canvases, in `assets/sprites/`:

| Group | Files | Size (px) | Subject fill |
|---|---|---|---|
| Items | `items/moonflower_generator.png`, `_seed`, `_sprout`, `_bloom` | 192x192 | generator 96%, seed 80%, sprout 90%, bloom 96% |
| Marks icons | `marks/{bronze,silver,gold}_marks_icon.png` | 96x96 | 94% |
| Marks large | `marks/{bronze,silver,gold}_marks_large.png` | 128x128 | 94% (order-panel reward icon) |

Start with `contact-sheet.png`; `cell-scale-check.png` shows all ten sprites at the real cell size (96 px, and 48 px on a 360x640 phone) on light and dark cells, in colour and grayscale.

## What is here

| Sprite | File | Dimensions (px) | Notes |
|---|---|---|---|
| Seed (tier 1) | `cutouts/p1-seed.png` | 271x286 | Glowing honey-gold seed with a crescent; matches the seed the generator drops. |
| Sprout (tier 2) | `cutouts/p1-sprout.png` | 356x536 | Terracotta pot, two leaves, curled gold shoot. |
| Bloom (tier 3) | `cutouts/p1-bloom.png` | 475x678 | Cream-and-gold moonflower with berry-rose accents. |
| Generator, marks | `previews/` | various | Copies of the approved-direction G2-A cutout and round-3 marks, for the combined view. |

Sources are untouched in `round-1/plants-set.png` (1536x1024). Generator and marks sources are in batch 002.

## Review notes

- The three tiers progress clearly in size and richness and use the palette: terracotta pot, sage leaves, honey gold, berry rose.
- The terracotta pot is shared by sprout and bloom, and the seed is a different shape and colour, so the tiers read apart at 48 px.
- **Seed scale (resolved in revision 2):** the seed was much smaller than the pots; it is now enlarged.
- **Seed rays and bloom petals (resolved in revision 2):** the rays were removed and the bloom has a stronger outline.
- Generator, plants and marks share the matte gouache, plum-outline style. The generator's teal and gold sits apart from the plant greens and terracotta.
- Cutouts were made programmatically (background removed, edge feathered about 1 px). They are not hand-cleaned, and a faint soft shadow remains.
- No in-engine, Android or touch check. Generated-output rights are not independently reviewed (see `licenses.json`).

## Decisions for the director

None open for this batch. Remaining art work is hand-finishing and a rights review before any release.

## Files

- `contact-sheet.png`, `cell-scale-check.png`
- `round-1/plants-set.png` — untouched generated source
- `cutouts/` — transparent plant PNGs
- `previews/` — ten individual sprites (original, pre-revision)
- `revision-2/` — `p2-seed-larger.png`, `p2-bloom-stronger-outline.png`, `p2-sprout-no-shadow.png`, `before-after.png`
- `asset-manifest.json`, `licenses.json`
