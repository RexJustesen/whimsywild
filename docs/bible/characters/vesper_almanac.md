# Vesper: Vesper Almanac

**Status: APPROVED canon (director, 2026-12-15); generated from data/ on 2026-12-15.**

Source record for the model sheet, rendered from [`data/characters.json`](../../../data/characters.json) (authoritative). All 22 FR-009 fields. Wording is restated from the data without added lore. Format follows [wick_candlewhisk.md](wick_candlewhisk.md).

| # | Field | Record |
| --- | --- | --- |
| 1 | Full name | Vesper Almanac |
| 2 | Nickname | Vesper |
| 3 | Species | Brass owl-orrery |
| 4 | Home dimension | `starfall_gardens` ([Starfall Gardens](../dimensions/starfall_gardens.md)); dimension status `planned` |
| 5 | Role | Keeper of the sky's calendar |
| 6 | Personality | Gentle, riddling and confused about tenses. |
| 7 | Strengths / weaknesses | Strength: Knows when every star will move. Weakness: Mixes up past, present and future. |
| 8 | Motivations | Keep the stars on schedule and the Greenhouse tended. |
| 9 | History | Built to guard the First Greenhouse; has kept the orrery turning for ages. |
| 10 | Relationships | [The Night Visitor](night_visitor.md) (`night_visitor`), [Captain Zephyra Gale-Pettibone](zephyra_gale_pettibone.md) (`zephyra_gale_pettibone`) |
| 11 | Visual description | A small brass owl whose chest is a working orrery with tiny turning planets. |
| 12 | Clothing and accessories | None; a ring of star-charts orbits her. |
| 13 | Silhouette | A round owl with orbiting rings. |
| 14 | Color palette | Brass #C9A24A, indigo, star gold. |
| 15 | Distinguishing features | Orrery chest, ringed planets, glowing eyes. |
| 16 | Facial expressions | neutral, delighted, worried, proud |
| 17 | Animation requirements | `idle_orbit`, `head_swivel`, `chime` |
| 18 | Voice and dialogue | Slow riddles and wrong tenses ('I will have told you yesterday'). |
| 19 | Character development | Learns to say 'now'. |
| 20 | Introduction scene | `starfall_finale` ([script](../scenes-milestones.md#starfall_finale)) |
| 21 | Example dialogue | "I will have told you that yesterday: welcome." (`starfall_finale`, expression `neutral`). Example scenes: `starfall_finale`. |
| 22 | Quests and orders | Quests: none in the data. Orders: none in the data. |

## Production notes (2D)

- Proportions: a roughly 2-heads-tall chibi (head about half of total height), matching the approved round-bodied item style. For non-humanoid forms keep the same compact, round body-to-head ratio.
- Rendering: matte gouache with a plum outline (`#493244`), softly shaded, same as the approved generator and plants. Light from the upper left. Strictly 2D.
- Locked features (must not drift between images): Orrery chest, ringed planets, glowing eyes. Clothing and accessories: None; a ring of star-charts orbits her. Silhouette: A round owl with orbiting rings.
- Mobile reading: at 96 px the silhouette ("A round owl with orbiting rings") and the first distinguishing feature must still read. Check in grayscale and on light and dark backgrounds, per [ART_BIBLE.md](../../ART_BIBLE.md).
- Asset status: no portrait or sprite asset is registered for this character in `data/assets.json` yet. Artwork follows the pending-approval gate.
- Expression set to draw: 4 (neutral, delighted, worried, proud). Palette values are working swatches from the data; the exact final palette is not locked (see [future-and-scope.md](../future-and-scope.md)).
