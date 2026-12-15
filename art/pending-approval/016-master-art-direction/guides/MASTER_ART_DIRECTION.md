# Whimsywild Master Art Direction Guide

**Status: PROPOSED, awaiting director approval (checkpoint 1).** This extends `docs/ART_BIBLE.md`; it does not replace it. The approved prototype sprites (batches 002 and 003) remain the style anchor and are not changed.

## 1. Master style reference

Warm, hand-painted storybook gouache. Matte color shapes, softly layered shading, restrained paper texture, a clean deep-plum outline (`#493244`) on key shapes, and light from the upper left. Round, friendly forms with one memorable feature each. The anchors are `assets/sprites/items/moonflower_generator.png`, `moonflower_sprout.png`, and `moonflower_bloom.png`; every new image is generated with those as reference inputs.

## 2. Color palette guide

| Role | Hex | Use |
| --- | --- | --- |
| Storybook cream | `#FFF3DD` | Paper, petals, highlights |
| Deep plum | `#493244` | Outlines, ink, deep shadow |
| Garden sage | `#82956C` | Foliage, calm surfaces |
| Lagoon teal | `#5D9C98` | Magic accents (generators) |
| Soft terracotta | `#C97858` | Pots, timber, masonry |
| Honey gold | `#E9BA5C` | Reward and magic glow |
| Berry rose | `#B85F78` | Flower and event accent |

Each dimension adds its own range (see `docs/bible/differentiation.md`) but keeps the plum outline, so every world still reads as the same game. Color never carries meaning alone; use shape and icon as well.

## 3. Character proportion guide

- Companion and visitors are about **2 heads tall** (head roughly half of total height), round bodies, small limbs.
- One memorable shape and one accessory per character; no pile of small details.
- Silhouette must be unique and readable at 96 px; test every character in solid black.
- Expression set (7): neutral, delighted, flustered, distracted, worried, proud, sheepish. Eyes, brows, and mouth shapes are reused across the cast so only the character's own features vary.
- Locked per character: clothing, accessory, markings, palette. These never change between images.

## 4. Plant illustration guide

- Near-front, gentle three-quarter camera. Light from the upper left. Matte gouache, plum outline.
- One recognizable idea and one silhouette per family (trumpet, dome, spiral, fan, cup, round tree, rosette, linked star chart).
- Plants sit upright and fill 80 to 96 percent of the cell; no ground shadow (a shadow made the outline trace a dark ring in batch 003).

## 5. Seed illustration guide

Tier 1 is always the thing a generator hands out. It must be larger than a pinprick, with a body that fills about 80 percent of its cell, a glow shape (not faint rays), and a different silhouette from the sprout. The approved moonflower seed (honey-gold with a crescent) is the model.

## 6. Bloom (mature) illustration guide

The top tier is the richest and most colorful item of the family: strongest outline, one berry-rose or honey-gold accent, and a silhouette clearly bigger than the tier below. Cream petals need the plum band so they separate from the cream cell.

## 7. Item silhouette guide

A chain reads as growth when each tier **keeps the previous tier's shape idea and adds one feature**: pinhead cap becomes button, button becomes dome, dome gains gills and glow. Always check in grayscale and at 48 px.

## 8. Environment illustration guide

- Portrait, at most 1080 x 1920; three-quarter view matching merge objects.
- **Board-safe center:** the lower two-thirds are calm and low-contrast so the grid reads; busy detail lives in the top third and along the side edges.
- A distinct silhouette landmark, a distinct palette range, and no generic fantasy filler.
- Backgrounds are opaque; props, portals, and decor are separate transparent sprites.

## 9. UI visual reference guide

Panels use cream paper with a plum outline and a soft inner shadow; buttons are rounded terracotta or teal with a plum outline; Marks use the approved bronze, silver, and gold icons. Minimum text height 14 px at 360 x 640; targets at least 48 x 48 reference pixels; contrast at least 4.5 to 1.

## 10. Asset export standards

| Class | Format | Size | Background | Notes |
| --- | --- | --- | --- | --- |
| Board item | PNG | 192 x 192 | Transparent | Subject 80 to 96 percent of canvas |
| Marks icon / large | PNG | 96 / 128 | Transparent | |
| Portrait | PNG | at most 512 x 512 | Transparent | One file per expression |
| Full-body character | PNG | at most 768 x 1024 | Transparent | |
| Environment | PNG | at most 1080 x 1920 | Opaque | |
| Story illustration | PNG | at most 1080 x 1920 | Opaque | |

Rules: one subject per file; no composite sheets in production; names from stable IDs (`lanternshroom_cap.png`); keep the editable source and the generated original in the batch; never overwrite an approved file; a new revision gets a new revision number and `supersedes`. Decoded texture budget is at most 64 MB for the active scene (RGBA8 is 4 bytes per pixel).

## 11. Staged generation workflow (this is how identity is preserved)

1. **Style anchor:** approved batches 002 and 003.
2. **Model sheet** (front, three-quarter, back) for each character or plant family. The director approves it.
3. **Expression sheet** generated using the approved model sheet as the input reference.
4. **Poses and sprites** generated using the approved sheets as references.
5. **Cutout and export** by tool, not by hand (`tools/export_sprite.gd`, T129).
6. **Validation** by tool (`tools/validate_assets.gd`, T128): size, alpha, border, grayscale value, memory budget.
7. **Director approval** and promotion (`tools/promote_asset.gd`, T130). Rejected revisions are kept and linked.

## 12. Known drift risks

Generated images drift in outline weight, head-to-body ratio, accessory placement, and fill percentage. Mitigations: always pass approved references, generate one subject per call when exact identity matters, check the locked-features list per character, and reject and regenerate rather than hand-patch.
