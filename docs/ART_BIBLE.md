# Whimsywild Art Bible

**Status: Working direction approved; exact swatches and production designs remain open**  
**Version:** 0.1  
**Date:** 2026-12-11

This document translates the constitution's cute, illustrated storybook-fantasy direction into practical visual guidance. The creative director approved the broad visual direction as a working basis on 2026-12-11. The exact palette values, rendering details, and character designs are not locked as a final visual identity.

## Approved working direction

Warm, hand-painted storybook illustrations with gouache-like color shapes, softly layered shading, restrained paper texture, and clean, readable silhouettes. Use expressive, rounded forms and small magical details to make ordinary estate objects feel enchanted. Keep surface texture subtle enough that icons remain clear on a phone.

The sample moonflower sheet in `art/pending-approval/001-moonflower-concept/` is retained as a style reference only; it is not production artwork.

## Working palette

These are working swatches, not locked brand colors. Use warm neutrals for the estate and reserve brighter accents for magic, rewards, and seasonal content.

| Role | Proposed color | Hex |
| --- | --- | --- |
| Storybook paper / light background | Warm cream | `#FFF3DD` |
| Main ink / contour | Deep plum | `#493244` |
| Foliage and calm surfaces | Garden sage | `#82956C` |
| Magical cool accent | Lagoon teal | `#5D9C98` |
| Timber, pots, and masonry warmth | Soft terracotta | `#C97858` |
| Reward and magic highlight | Honey gold | `#E9BA5C` |
| Flower and event accent | Berry rose | `#B85F78` |

Color must not carry meaning alone; item state, rarity, and interaction affordances should also use shape, iconography, or motion. Check foreground/background contrast at intended mobile sizes before approving final UI or asset colors.

## Illustration standards

- All game artwork is strictly 2D.
- Keep light direction, contour treatment, shading softness, and material rendering consistent within a batch.
- Favor compact, distinctive silhouettes with one clear focal feature; remove detail that disappears at phone scale.
- Use a consistent near-front / gentle three-quarter view for merge objects unless the scene establishes a different approved camera.
- Use restrained texture on large forms; keep small icons clean and avoid noisy outlines or tiny highlights.
- Production sprites should use transparent PNG where appropriate, preserve editable source files, and be checked against both light and dark backgrounds.
- Preview assets at intended in-game size and in grayscale to test silhouette and value separation.
- Do not imitate recognizable commercial game art or use unverified third-party references as source artwork.

## Character design principles

Character appearances and names require approval before production. As a proposal:

- Give each character a readable silhouette and one memorable shape or accessory, not a pile of small details.
- Make expressions warm and legible at mobile scale; keep proportions stylized and cohesive across the cast.
- Distinguish characters through silhouette, value, and color as well as clothing or props.
- Use a consistent eye, face, contour, lighting, and pose language; support a small set of reusable expressions and poses.
- Keep creatures friendly and fantastical without making them visually interchangeable.
- Treat character roles, identities, names, and final designs as creative-director decisions.

## Approval and production gate

The broad visual direction is approved for further design, not as final brand artwork. Record revisions here and in the asset register. Every production batch still requires explicit approval before integration. Preserve earlier pending concepts.

## Living hub scenes

- Use a 720 x 1280 design stage for hub composition.
- Use one backdrop with open ground and no baked-in upgradable area.
- Generate each area state as a separate transparent PNG vignette (`neglected`, `restored`, or `upgraded`) and place it by its hub anchor rectangle.
- Keep freestanding pieces below 384 px on the long edge when exported for the board hub, and check alpha, transparent borders, grayscale separation and a 360 x 640 mobile preview.
- Compose a transparent piece over the backdrop for review, but never export the backdrop and piece as one production sprite.
- Missing or unapproved pieces display a marked placeholder. Never load unapproved hub art.
