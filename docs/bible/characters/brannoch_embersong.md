# Brannoch: Brannoch Embersong

**Status: APPROVED canon (director, 2026-12-15); generated from data/ on 2026-12-15.**

Source record for the model sheet, rendered from [`data/characters.json`](../../../data/characters.json) (authoritative). All 22 FR-009 fields. Wording is restated from the data without added lore. Format follows [wick_candlewhisk.md](wick_candlewhisk.md).

| # | Field | Record |
| --- | --- | --- |
| 1 | Full name | Brannoch Embersong |
| 2 | Nickname | Brannoch |
| 3 | Species | Stag bard |
| 4 | Home dimension | `emberwild` ([Emberwild](../dimensions/emberwild.md)); dimension status `planned` |
| 5 | Role | Festival bard |
| 6 | Personality | Grand, confident and a very bad rhymer. |
| 7 | Strengths / weaknesses | Strength: Boundless enthusiasm. Weakness: Forces rhymes that do not exist. |
| 8 | Motivations | Write the greatest festival ballad. |
| 9 | History | Wanders the forest with a lute strung with glowing leaves. |
| 10 | Relationships | [Ottilie Cinderbrook](ottilie_cinderbrook.md) (`ottilie_cinderbrook`) |
| 11 | Visual description | A proud stag with leaf-bright antlers and a lute. |
| 12 | Clothing and accessories | A red cloak with golden leaf clasps. |
| 13 | Silhouette | Wide leafy antlers above a slim body. |
| 14 | Color palette | Maple red, amber, cream. |
| 15 | Distinguishing features | Antlers hung with glowing leaves and a lute. |
| 16 | Facial expressions | neutral, delighted, worried, proud |
| 17 | Animation requirements | `idle_strum`, `bow`, `toss_antlers` |
| 18 | Voice and dialogue | Rhymes, badly and with total confidence. |
| 19 | Character development | Admits some words simply do not rhyme. |
| 20 | Introduction scene | No `introduction_scene_id` in the data. First appears in `emberwild_finale` (`characters_present`), see [scenes-milestones.md](../scenes-milestones.md#emberwild_finale). |
| 21 | Example dialogue | "Oh hear my tune of the autumn moon, and... pie! Pie does not rhyme with anything. Moving on." (`emberwild_finale`, expression `proud`). Example scenes: `emberwild_finale`. |
| 22 | Quests and orders | Quests: none in the data. Orders: none in the data. |

## Production notes (2D)

- Proportions: a roughly 2-heads-tall chibi (head about half of total height), matching the approved round-bodied item style. For non-humanoid forms keep the same compact, round body-to-head ratio.
- Rendering: matte gouache with a plum outline (`#493244`), softly shaded, same as the approved generator and plants. Light from the upper left. Strictly 2D.
- Locked features (must not drift between images): Antlers hung with glowing leaves and a lute. Clothing and accessories: A red cloak with golden leaf clasps. Silhouette: Wide leafy antlers above a slim body.
- Mobile reading: at 96 px the silhouette ("Wide leafy antlers above a slim body") and the first distinguishing feature must still read. Check in grayscale and on light and dark backgrounds, per [ART_BIBLE.md](../../ART_BIBLE.md).
- Asset status: no portrait or sprite asset is registered for this character in `data/assets.json` yet. Artwork follows the pending-approval gate.
- Expression set to draw: 4 (neutral, delighted, worried, proud). Palette values are working swatches from the data; the exact final palette is not locked (see [future-and-scope.md](../future-and-scope.md)).
