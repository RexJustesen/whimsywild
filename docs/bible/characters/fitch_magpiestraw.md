# Fitch: Fitch Magpiestraw

**Status: APPROVED canon (director, 2026-12-15); generated from data/ on 2026-12-15.**

Source record for the model sheet, rendered from [`data/characters.json`](../../../data/characters.json) (authoritative). All 22 FR-009 fields. Wording is restated from the data without added lore. Format follows [wick_candlewhisk.md](wick_candlewhisk.md).

| # | Field | Record |
| --- | --- | --- |
| 1 | Full name | Fitch Magpiestraw |
| 2 | Nickname | Fitch |
| 3 | Species | Magpie merchant |
| 4 | Home dimension | `nursery` (the Nursery hub; see [nursery.md](../nursery.md)) |
| 5 | Role | Merchant and comedic foil |
| 6 | Personality | Smooth-talking, shiny-obsessed and secretly generous. |
| 7 | Strengths / weaknesses | Strength: Can sell anything to anyone. Weakness: Cannot resist swapping a good thing for a shinier one. |
| 8 | Motivations | Find the shiniest item in any dimension. |
| 9 | History | Drifts between worlds trading curiosities, and has a standing tab with Wick. |
| 10 | Relationships | [Wickham Candlewhisk](wick_candlewhisk.md) (`wick_candlewhisk`), [Burdock Thistlewhistle](burdock_thistlewhistle.md) (`burdock_thistlewhistle`) |
| 11 | Visual description | A glossy black-and-white magpie in a patched waistcoat with a bag of trinkets. |
| 12 | Clothing and accessories | A checked waistcoat, a feathered cap and a clinking bag. |
| 13 | Silhouette | A sleek diagonal bird with a big bag. |
| 14 | Color palette | Black, white, teal #5D9C98, honey gold. |
| 15 | Distinguishing features | Pocketful of trinkets, a gold tooth-shaped beak ring, a swagger. |
| 16 | Facial expressions | neutral, delighted, worried, proud |
| 17 | Animation requirements | `idle_strut`, `bag_rattle`, `wink` |
| 18 | Voice and dialogue | Salesman patter with rhymes and a lot of 'friend'. |
| 19 | Character development | From pesky pedlar to trusted supplier. |
| 20 | Introduction scene | `nursery_fitch_arrives` ([script](../scenes-opening.md#nursery_fitch_arrives)) |
| 21 | Example dialogue | "Friend! Fitch Magpiestraw, purveyor of the shiny and the singular." (`nursery_fitch_arrives`, expression `delighted`). Example scenes: `nursery_fitch_arrives`. |
| 22 | Quests and orders | Quests: none in the data. Orders: none in the data. |

## Production notes (2D)

- Proportions: a roughly 2-heads-tall chibi (head about half of total height), matching the approved round-bodied item style. For non-humanoid forms keep the same compact, round body-to-head ratio.
- Rendering: matte gouache with a plum outline (`#493244`), softly shaded, same as the approved generator and plants. Light from the upper left. Strictly 2D.
- Locked features (must not drift between images): Pocketful of trinkets, a gold tooth-shaped beak ring, a swagger. Clothing and accessories: A checked waistcoat, a feathered cap and a clinking bag. Silhouette: A sleek diagonal bird with a big bag.
- Mobile reading: at 96 px the silhouette ("A sleek diagonal bird with a big bag") and the first distinguishing feature must still read. Check in grayscale and on light and dark backgrounds, per [ART_BIBLE.md](../../ART_BIBLE.md).
- Asset status: no portrait or sprite asset is registered for this character in `data/assets.json` yet. Artwork follows the pending-approval gate.
- Expression set to draw: 4 (neutral, delighted, worried, proud). Palette values are working swatches from the data; the exact final palette is not locked (see [future-and-scope.md](../future-and-scope.md)).
