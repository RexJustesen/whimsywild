# Moonflower Slice — Art Brief and Production Plan

**Status**: Planning only; chain and gameplay defaults await director review. No artwork is commissioned or approved by this document.

## Creative brief

Create one cohesive, strictly 2D Moonflower chain and its generator, using the [working art direction](../../docs/ART_BIBLE.md): warm, hand-painted storybook shapes, gouache-like color, gentle texture, rounded silhouettes, and a consistent near-front or gentle three-quarter view. The approved direction is a working basis, not approval of any particular design, palette swatch, or production asset.

The proposed chain is **magical seed → potted sprout → flowering plant**. Distinguish each tier by silhouette and value as well as color, with one readable focal feature per item. Preserve a clear progression from small seed to recognizable flowering plant; do not rely on tiny details, color alone, or text labels to differentiate tiers.

| Asset | Proposed visual purpose | Review focus |
| --- | --- | --- |
| Generator | A stationary magical source that produces seeds; exact form is open for director review. | Recognizable as interactive and distinct from movable items. |
| Seed | Small magical seed, tier 1. | Readable seed silhouette without looking like an empty cell. |
| Potted sprout | Young sprout in a pot, tier 2. | Clearly distinct from both seed and bloom at phone size. |
| Flowering plant | Fully grown Moonflower, tier 3. | Recognizable flower silhouette and satisfying final-tier presence. |

These are concepts to develop, not approved designs. Do not copy or trace third-party works or the existing concept sheet; the latter is reference-only and its generated-output rights have not been independently cleared.

## Deliverables and review

- One editable source master and one transparent PNG export per proposed asset, with preserved source files and separate individual previews.
- A contact sheet showing all assets together, each labeled with its intended role and approval status.
- A manifest describing each asset, proposed usage, creator or source, creation method, applicable license or output terms, attribution obligations, file format, pixel dimensions, transparency, and known limitations.
- Previews on light and dark backgrounds, in grayscale, and at the actual target board-cell size once the UI layout is planned. Check silhouette separation, edge quality, transparent margins, and mobile readability.
- Record actual image dimensions; choose master and export resolutions during production planning based on the approved layout rather than treating an arbitrary size as final.
- Place all new source and exported art, previews, contact sheet, and manifest in `art/pending-approval/<batch-id>/`. Retain rejected versions and decisions. No pending image is integrated into the game.
- Obtain explicit creative-director approval of each batch and verify rights before transferring approved files to production and updating the asset register. Approval of this brief or a gameplay specification is not approval of the artwork.

## Production sequence

1. Confirm the chain, generator behavior, board dimensions, and art direction with the director; update this brief if those choices change.
2. Research any candidate reference or reusable asset individually, verifying license, attribution, commercial use, redistribution, and source authority. Prefer original cohesive art over style-mismatched assets.
3. Prepare candidate originals and record creation method and rights. Review generated-output terms before proposing any generated image for production.
4. Export the four assets, individual previews, and contact sheet into a pending batch; inspect transparency, dimensions, phone-scale readability, and visual consistency.
5. Present the batch for an explicit director decision. Record approval or rejection; resolve rights questions before any production integration.

## Tools and limits

The available image-generation tool previously produced files for a reference concept, and Windows .NET image processing was used for basic crops. This brief does not generate any images. Image-generation availability alone does not establish output rights; verify applicable terms before production use. Krita is recommended for painted asset masters, with Inkscape and ImageMagick optional; none was detected during the documented research. A dedicated external editor is not necessary to produce an initial generated concept, but may be needed for practical production-quality editing and export. See [asset research](../../docs/ASSET_RESEARCH.md) for tool and license details.
