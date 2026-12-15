# The Nursery: Bramblecote Hall and Grounds

**Status: APPROVED canon (director, 2026-12-15).** Builds on the approved estate concept: an old manor facade, an overgrown garden courtyard, and a visibly repairable greenhouse as the early focal landmark.

## Architecture

**Style:** a tall, crooked, honey-stone manor with a slate roof, round attic window, and a crescent-shaped weathervane (the moon motif ties to the Wayroot and the moonflower). Terracotta pots, climbing roses, and lanterns on iron hooks. Everything is a little crooked, as if the house had grown instead of been built.

**View for scenes:** gentle three-quarter, matching the approved merge-object camera. Portrait framing (about 9:16).

## The rooms

| Room (location ID) | What it is | Neglected state | Restored state | Used for |
| --- | --- | --- | --- | --- |
| Courtyard (`nursery_courtyard`) | The front garden and gate | Brambles, a toppled fountain, a stuck gate | Swept stone, lantern posts, a clear path | Arrival and visitors |
| Reception (`nursery_reception`) | Visitor desk by the front door | Dust sheets, a dead lamp | Wick's ledger desk, a bell, a tea tray | Orders, the order tray |
| Greenhouse (`nursery_greenhouse`) | The central glasshouse, the early focal landmark | Cracked, ivy-choked panes | Gleaming glass, growing beds | Restoration progress, display of grown plants |
| Gateway Room (`nursery_gateway_room`) | A round room around the Wayroot Heart | Dark, roots across the floor | A glowing trunk with six Waygate knots | Dimension selection |
| Seed Storage (`nursery_seed_storage`) | Cellar of drawers and jars | Rusted shelves, one lonely jar | Labeled drawers, jars glowing softly | Burdock's domain, collection |
| Research Loft (`nursery_research_loft`) | Attic study | Boxes, a sleeping owl-shaped lamp | Charts, specimen drawers | Dr. Ione's work, the encyclopedia |
| Display Conservatory (`nursery_conservatory`) | A wing for showing rare plants | Boarded | Domes, plinths, a living gallery | Rare variants, collectibles |

Interiors are not separate scenes in the first slice. They are zones the player taps from the Nursery view and that visibly change as upgrades install.

## Decorative elements

Lantern posts, a repaired fountain with a moon-shaped basin, hanging pots, brass signs, Wick's ledger desk, a tea cart, a weathervane, and moonflowers that bloom along the path as Marks are earned. Decor slots are saved in `NurseryState.decor_slot_states`.

## Upgradeable facilities

| Upgrade ID | Name | Facility | Effect |
| --- | --- | --- | --- |
| `clear_the_courtyard` | Clear the Courtyard | Courtyard | Reception opens to visitors (its desk is already dusty and usable); Burdock appears |
| `mend_the_greenhouse` | Mend the Greenhouse | Greenhouse | Greenhouse restored; Verdant board gets its decorated frame |
| `wake_the_wayroot_heart` | Wake the Wayroot Heart | Gateway Room | First gateway; opens Cloudmere Isles |
| `open_the_research_loft` | Open the Research Loft | Research Loft | Dr. Ione arrives; plant encyclopedia opens |
| `grow_the_second_gate` | Grow the Second Gate | Gateway Room | Opens Luminara Deep and Emberwild |
| `raise_the_conservatory` | Raise the Conservatory | Conservatory | Rare variants displayed; opens Shimmering Expanse |
| `bloom_the_wayroot` | Bloom the Wayroot | Gateway Room | Opens Starfall Gardens |

All costs are placeholders; see `nursery-progression.md`.

## Production notes (2D)

- Master view: portrait, about 1080 by 1920 maximum.
- Each restoration stage is a separate layered image set so upgrades swap one room's art, not the whole screen.
- Silhouette: the crooked roofline and the crescent weathervane must read at thumbnail size.
- Do not load the Gateway Room's six dimension thumbnails until the gateway screen is open.
