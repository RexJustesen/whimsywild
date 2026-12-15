# Finn: Finnegan Gleam

**Status: APPROVED canon (director, 2026-12-15); generated from data/ on 2026-12-15.**

Source record for the model sheet, rendered from [`data/characters.json`](../../../data/characters.json) (authoritative). All 22 FR-009 fields. Wording is restated from the data without added lore. Format follows [wick_candlewhisk.md](wick_candlewhisk.md).

| # | Field | Record |
| --- | --- | --- |
| 1 | Full name | Finnegan Gleam |
| 2 | Nickname | Finn |
| 3 | Species | Anglerfish courier |
| 4 | Home dimension | `luminara_deep` ([Luminara Deep](../dimensions/luminara_deep.md)); dimension status `planned` |
| 5 | Role | Shy courier |
| 6 | Personality | Bashful, loyal and visibly nervous. |
| 7 | Strengths / weaknesses | Strength: Delivers anything anywhere, in the dark. Weakness: His light switches on whenever he is embarrassed. |
| 8 | Motivations | Make one delivery without blushing. |
| 9 | History | Runs messages between the town's shell towers. |
| 10 | Relationships | [Auntie Nerine Pearlbury](nerine_pearlbury.md) (`nerine_pearlbury`) |
| 11 | Visual description | A small anglerfish with a glowing lure and a courier's satchel. |
| 12 | Clothing and accessories | A satchel with a brass clasp. |
| 13 | Silhouette | A round fish with a dangling lure. |
| 14 | Color palette | Navy, violet glow, seafoam. |
| 15 | Distinguishing features | The glowing lure that brightens when he is flustered. |
| 16 | Facial expressions | neutral, delighted, worried, proud |
| 17 | Animation requirements | `idle_bob`, `blush_glow`, `swim_dash` |
| 18 | Voice and dialogue | Soft and hesitant, with many apologies. |
| 19 | Character development | Grows confident enough to glow on purpose. |
| 20 | Introduction scene | No `introduction_scene_id` in the data. First appears in `luminara_finale` (`characters_present`), see [scenes-milestones.md](../scenes-milestones.md#luminara_finale). |
| 21 | Example dialogue | "Sorry. That was me. Sorry." (`luminara_finale`, expression `worried`). Example scenes: `luminara_finale`. |
| 22 | Quests and orders | Quests: none in the data. Orders: none in the data. |

## Production notes (2D)

- Proportions: a roughly 2-heads-tall chibi (head about half of total height), matching the approved round-bodied item style. For non-humanoid forms keep the same compact, round body-to-head ratio.
- Rendering: matte gouache with a plum outline (`#493244`), softly shaded, same as the approved generator and plants. Light from the upper left. Strictly 2D.
- Locked features (must not drift between images): The glowing lure that brightens when he is flustered. Clothing and accessories: A satchel with a brass clasp. Silhouette: A round fish with a dangling lure.
- Mobile reading: at 96 px the silhouette ("A round fish with a dangling lure") and the first distinguishing feature must still read. Check in grayscale and on light and dark backgrounds, per [ART_BIBLE.md](../../ART_BIBLE.md).
- Asset status: no portrait or sprite asset is registered for this character in `data/assets.json` yet. Artwork follows the pending-approval gate.
- Expression set to draw: 4 (neutral, delighted, worried, proud). Palette values are working swatches from the data; the exact final palette is not locked (see [future-and-scope.md](../future-and-scope.md)).
