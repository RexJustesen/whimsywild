# Junie: Juniper Thimble

**Status: APPROVED canon (director, 2026-12-15); generated from data/ on 2026-12-15.**

Source record for the model sheet, rendered from [`data/characters.json`](../../../data/characters.json) (authoritative). All 22 FR-009 fields. Wording is restated from the data without added lore. Format follows [wick_candlewhisk.md](wick_candlewhisk.md).

| # | Field | Record |
| --- | --- | --- |
| 1 | Full name | Juniper Thimble |
| 2 | Nickname | Junie |
| 3 | Species | Vole forager |
| 4 | Home dimension | `verdant_hollow` ([Verdant Hollow](../dimensions/verdant_hollow.md)); dimension status `canonical` |
| 5 | Role | Recurring visitor and fast-talking helper |
| 6 | Personality | Quick, cheerful and delightfully careless with long words. |
| 7 | Strengths / weaknesses | Strength: Finds anything edible or useful within a minute. Weakness: Mispronounces everything and has never been corrected. |
| 8 | Motivations | Get a good price for her finds and prove she belongs on the Council. |
| 9 | History | Grew up foraging the Hollow's roots and trades with every shop in the valley. |
| 10 | Relationships | [Magistrate Hortense Mossop](hortense_mossop.md) (`hortense_mossop`), [Burdock Thistlewhistle](burdock_thistlewhistle.md) (`burdock_thistlewhistle`) |
| 11 | Visual description | A small round vole with a huge satchel and a thimble on one finger. |
| 12 | Clothing and accessories | A patchwork satchel, a red scarf and a thimble she wears as a lucky hat on special days. |
| 13 | Silhouette | A round body under an oversized satchel: a walking bun. |
| 14 | Color palette | Russet #A86B3C, red #B85F78, cream, sage. |
| 15 | Distinguishing features | The lucky thimble; a bulging satchel; a perpetually twitching nose. |
| 16 | Facial expressions | neutral, delighted, worried, proud |
| 17 | Animation requirements | `idle_twitch`, `scamper`, `satchel_dig` |
| 18 | Voice and dialogue | Rapid-fire with comic mispronunciations ('prosperity' becomes 'porosity'). |
| 19 | Character development | Starts as a hurried trader and becomes a Council apprentice. |
| 20 | Introduction scene | `verdant_junie_intro_08` ([script](../scenes-opening.md#verdant_junie_intro_08)) |
| 21 | Example dialogue | "Prosperity! Porosity! Whatever the word is, I have goods and the Council has coin." (`verdant_junie_intro_08`, expression `delighted`). Example scenes: `verdant_junie_intro_08`. |
| 22 | Quests and orders | Quests: `verdant_seed_supply` (Seeds, Seeds, Seeds), `verdant_sprout_sorting` (Sprout Sorting), `verdant_bloom_bouquet` (A Bouquet for the Hall). Orders: none in the data. |

## Production notes (2D)

- Proportions: a roughly 2-heads-tall chibi (head about half of total height), matching the approved round-bodied item style. For non-humanoid forms keep the same compact, round body-to-head ratio.
- Rendering: matte gouache with a plum outline (`#493244`), softly shaded, same as the approved generator and plants. Light from the upper left. Strictly 2D.
- Locked features (must not drift between images): The lucky thimble; a bulging satchel; a perpetually twitching nose. Clothing and accessories: A patchwork satchel, a red scarf and a thimble she wears as a lucky hat on special days. Silhouette: A round body under an oversized satchel: a walking bun.
- Mobile reading: at 96 px the silhouette ("A round body under an oversized satchel: a walking bun") and the first distinguishing feature must still read. Check in grayscale and on light and dark backgrounds, per [ART_BIBLE.md](../../ART_BIBLE.md).
- Asset status: no portrait or sprite asset is registered for this character in `data/assets.json` yet. Artwork follows the pending-approval gate.
- Expression set to draw: 4 (neutral, delighted, worried, proud). Palette values are working swatches from the data; the exact final palette is not locked (see [future-and-scope.md](../future-and-scope.md)).
