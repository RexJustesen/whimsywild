# Continuity Notes

**Status: APPROVED canon (director, 2026-12-15); generated from data/ on 2026-12-15.** Review of the bible documents against `data/` and against each other, performed 2026-12-15.

Rule applied: [`data/`](../../data/) is authoritative. Nothing below was silently fixed. No file in `data/`, `scripts/`, `tests/`, `specs/` or `art/` was edited, and the pre-existing prose docs (glossary, story, nursery, nursery-progression, relationships, differentiation, dimensions, `wick_candlewhisk.md`) were left as they were. Each finding names what differs and a suggested resolution for the owner (data editor or director).

## What was checked

- All 17 characters in `characters.json` for the 22 FR-009 fields, ID uniqueness, relationship reciprocity, and whether every `quest_ids` and `order_ids` entry resolves and matches `quests.json` and `orders.json`.
- All 8 chapters and 18 scenes in `stories.json`: every `location_id` resolves to `locations.json`; every speaker is in `characters_present`; every dialogue `expression_id` is in the speaker's `expression_ids`; every chapter `scene_ids` entry exists and points back to its chapter; every `next_scene_id` resolves.
- Upgrades, quests, collectibles and dimension unlocks for scene, quest, upgrade and dimension ID references.
- The unlock graph in `dimensions.json` and `nursery_upgrades.json` against [nursery-progression.md](nursery-progression.md) and the dimension documents (IDs, prerequisites, palettes, inhabitants).
- Dialogue against each character's `dialogue_voice`; tone against the guardrails in [story.md](story.md).
- Names: the 44 character, place, plant and term names were searched (case-sensitive) in the five saved wiki pages under `docs/references/`; no match was found. This is not a trademark or originality clearance; test T126 and review still apply.
- Mark supply against upgrade costs.

Results that were clean: every speaker is present in its scene; every line uses an expression the speaker has; every location, chapter and `next_scene_id` resolves; all 6 quests and 3 orders are listed on their characters; the unlock prerequisites in the data match nursery-progression.md for all six dimensions; the five planned dimensions' palette hex values, inhabitants and silhouettes in the documents match `dimensions.json` and `botanical_families.json` (silhouettes in substance, with minor wording differences); Thessaly's footnotes run 1, 2, 3 (`nursery_opening_01`), 4 (`nursery_first_discovery_05`), 5 (`verdant_finale`), 6 (`starfall_finale`) in story order; Hortense's rewards in verdant_hollow.md match `orders.json`.

## Resolution status (2026-12-15, after the review)

The prose-document findings **P-01 to P-10** were fixed in the documents (the data won): status banners, `nursery-progression.md` gold costs and supply text, `verdant_hollow.md` orders and quests, `wick_candlewhisk.md` quest list, `relationships.md` scene ID, `story.md` gate wording, the generator name rule in `glossary.md`, the scene-ID rule, `starfall_gardens.md` Thessaly note, and the `nursery.md` reception wording.

Data and dialogue findings fixed in `data/`: **D-01** (`introduction_scene_id` added for the five characters that lacked one), **D-02** (`wake_the_wayroot_heart` now also requires quest `verdant_dawn_patrol`, so Chapter 3 scenes cannot appear early), **D-03** (Nerine now lists Ottilie), **D-09** (unused `proud` expression removed from `nursery_greenhouse_mended`), **V-01** (Wick now says "The mower is right where you left it, dear Burdock."), **V-03** (the Night Visitor's line is now "Dear heir... you found the door..."). Open by decision: D-04 to D-08, D-10 to D-12, V-02, V-04, V-05 (placeholders or later content). The table below is the original review, kept as a record.

## Findings

Severity: **High** blocks a data or code decision; **Medium** needs an editorial choice; **Low** is cosmetic or wording.

### Data inconsistencies (data editor or director)

| ID | Severity | Finding | Suggested resolution (not applied) |
| --- | --- | --- | --- |
| D-01 | High | `introduction_scene_id` is missing for `cumulus_woolsworth`, `finnegan_gleam`, `brannoch_embersong`, `mirabel_and_mirabelle_twain` and `night_visitor`. FR-009 requires an introduction. Their first appearance is in `cloudmere_finale`, `luminara_finale`, `emberwild_finale`, `shimmering_finale` and `starfall_finale`. The character documents say so. | Add the field to those records, using the scene named here. |
| D-02 | Medium | Chapter `verdant_ch3_keystone` requires completed quest `verdant_dawn_patrol`, but its first two scenes belong to upgrades that do not: `wake_the_wayroot_heart` needs only `mend_the_greenhouse` and `verdant_first_bloom`, and `open_the_research_loft` needs only `wake_the_wayroot_heart`. A player can see the Chapter 3 scenes `nursery_wayroot_wakes` and `nursery_loft_opens` before the chapter's own prerequisite is met. | Either add `verdant_dawn_patrol` to the prerequisites of `wake_the_wayroot_heart`, or state that the chapter prerequisite only gates `verdant_finale`. |
| D-03 | Medium | Relationship reciprocity: `ottilie_cinderbrook` lists `nerine_pearlbury`, but Nerine's `relationship_ids` has only `finnegan_gleam`. [relationships.md](relationships.md) draws the Tilly and Nerine pie rivalry as a link. All other links are reciprocal. | Add `ottilie_cinderbrook` to Nerine's relationships. |
| D-04 | Medium | The "Wayroot is a plant" revelation appears twice: `verdant_finale` (Thessaly's echo-bloom) and `luminara_finale` (the journal: "It says the Wayroot is a plant. We did not believe her"). [story.md](story.md) assigns it to the Luminara Keystone. The lines do not contradict, but the Luminara Keystone adds no new information in the placeholder. | When the Luminara scene is written in full, give the journal a new fact. Do not invent one now. |
| D-05 | Medium | Order delivery: `orders.json` sets `delivery_location: dimension_board` for all three orders and `nursery_first_visitor_03` says the order "appears on the board screen", but the glossary describes the Outbound crate sending finished items to the Nursery order tray (decision OD-1). | Confirm that the order tray is the delivery path for later content and that the first orders are an intentional exception. |
| D-06 | Low | Economy: Wick says "Four bronze Marks" in `nursery_order_06`; order `moonflower_first_request` and quest `verdant_first_bloom` each pay 4 bronze. The data does not say whether both pay. Authored supply if each pays once: bronze 14, silver 10, gold 3. Upgrade costs in the data: bronze 10, silver 13, gold 9. Silver and gold costs exceed supply, which is the known risk for T110 to T112. | Placeholders; tune in T110 to T112. Keep Wick's line consistent with the final reward. |
| D-07 | Low | Scene IDs break the naming rule `<place>_<topic>_<number>` in [glossary.md](glossary.md): `nursery_fitch_arrives`, `nursery_greenhouse_mended`, `nursery_wayroot_wakes`, `nursery_loft_opens` and the `*_finale` scenes have no number; `verdant_junie_intro_08` implies a missing 07; `nursery_upgrade_01` restarts numbering after `nursery_order_06`. IDs never change. | Relax the rule in the glossary to allow named milestone scenes. Do not rename. |
| D-08 | Low | No trigger is recorded for `nursery_fitch_arrives` (no quest, upgrade or prerequisite references it) or for the end scene `starfall_finale`. `nursery_first_journey_04` and `nursery_first_discovery_05` have `next_scene_id: null`, so 04 to 05 is implied by play, not data. | Add triggers when the scene flow is implemented. |
| D-09 | Low | `nursery_greenhouse_mended` lists the expression `proud` in its `expressions` but no line uses it. | Remove it or add a line. |
| D-10 | Low | `nursery_first_journey_04` and `nursery_first_discovery_05` are at `verdant_waygate`, a Verdant Hollow location, while Wick says "step through". The Nursery-side Waygate before the Wayroot Heart wakes has no location. | Decide whether a Nursery-side Waygate location is needed. |
| D-11 | Low | Whistlevine has no `growth_stage_ids` on its family or species record, and no stage assets in `assets.json`. Lanternshroom and Whistlevine species have no `order_ids` or `quest_ids`. | Add when art and orders exist. |
| D-12 | Low | `fitch_magpiestraw` distinguishing feature: "a gold tooth-shaped beak ring" is ambiguous (a ring on the beak, or a tooth shape?). | Clarify before the model sheet. |

### Documents that differ from the data (prose docs to update; data wins)

| ID | Severity | Finding | Suggested resolution (not applied) |
| --- | --- | --- | --- |
| P-01 | Medium | [verdant_hollow.md](dimensions/verdant_hollow.md) lists quests `verdant_lantern_night` and `verdant_garland_for_the_gate`, which are not in `quests.json`; the data has `verdant_seed_supply`, `verdant_sprout_sorting` and `verdant_bloom_bouquet` instead. The doc's Junie requests for a Lanternshroom Cap and a Whistlevine Garland are not in `orders.json`. | Update the doc to the data, or author the quests and orders. |
| P-02 | Medium | [nursery-progression.md](nursery-progression.md) costs: `raise_the_conservatory` is 4 gold (data: 3 gold) and `bloom_the_wayroot` is 8 gold (data: 5 gold). Other costs match. The doc's "known risks" sentence about authored supply ignores quest rewards. | Update the doc to the data; see D-06. |
| P-03 | Medium | [wick_candlewhisk.md](characters/wick_candlewhisk.md) row 22 names `wick_lantern_errand`, which is not in `quests.json`; the data gives Wick only `verdant_first_bloom`. This file was not edited. | Remove the quest from the doc, or author it. |
| P-04 | Medium | [relationships.md](relationships.md) introduces the Night Visitor at `nursery_gateway_dusk`, which does not exist. The hook is in `nursery_wayroot_wakes` (lamps lit at dusk). | Change the ID in the doc. |
| P-05 | Low | Status banners say "Proposed canon, pending director approval (T107)" in glossary, story, nursery, nursery-progression, relationships, all six dimension documents and `wick_candlewhisk.md`. T107 records approval on 2026-12-15. [CREATIVE_BIBLE.md](../CREATIVE_BIBLE.md) and the new files carry the approved status. | Update the banners in a separate pass. |
| P-06 | Low | The Verdant generator is the "Crescent Dispenser" in the glossary and verdant_hollow.md; `generators.json` and `moonflower_items.json` call it "Moonflower Generator". | Pick the player-facing name and align the data `display_name` or the docs. |
| P-07 | Low | The dimension documents propose three chapters, quest arcs and collectibles per planned dimension; the data has one placeholder chapter and no quests, orders or collectibles for them. The documents also reuse IDs such as `cloudmere_finale` for quests, while the data uses them for scenes (the same overlap already exists for `verdant_finale`). | Treat the documents as proposals; when quests are authored, use distinct IDs or accept the overlap. |
| P-08 | Low | [starfall_gardens.md](dimensions/starfall_gardens.md) lists Thessaly as a Starfall character; `dimensions.json` lists only `vesper_almanac` and `night_visitor`; Thessaly's `home_dimension_id` is `nursery`. | Keep Thessaly's home as `nursery` and say she is "found" there, or add her to the dimension's list. |
| P-09 | Low | [nursery.md](nursery.md) says `clear_the_courtyard` makes "Reception opens"; `nursery_order_06` (a "dusty reception desk") happens in `nursery_reception` before that upgrade. | Read "opens" as "opens to visitors", or adjust the scene's setting. |
| P-10 | Low | [story.md](story.md) says visitors arrive "through the last working gate"; in `nursery_first_visitor_03` Hortense comes through the Nursery's half-stuck courtyard gate. | Say "courtyard gate" in the prose, or keep as an intended double meaning. |

### Character and dialogue continuity

| ID | Severity | Finding | Suggested resolution (not applied) |
| --- | --- | --- | --- |
| V-01 | Low | Burdock's history says he "never left, just stopped mowing", but `nursery_upgrade_01` has him arrive through the gate, `reveal_character` shows him as appearing, and Wick says "Welcome back to the Nursery, dear Burdock." | Change "Welcome back" to a greeting that fits a groundskeeper who stayed, or stage him as nearby and unseen. |
| V-02 | Low | The Twain: voice is "alternate halves of every sentence", but their one line is a single unsplit sentence under one speaker ID. | Split the sentence across halves in the text when the full scene is written. |
| V-03 | Low | The Night Visitor: voice is "soft, echoing, half-finished sentences"; the line "Dear heir. You found the door." is two complete sentences. | Add trailing echo (for example an ellipsis) when the scene is written. |
| V-04 | Low | Fitch: voice has "rhymes"; his two lines have none (the "friend" patter is present). Burdock: voice has "plant-related insults"; his lines are grumbly, with only "Good soil though". | Add a rhyme or insult in later lines. Not needed now. |
| V-05 | Low | Brannoch says "Pie does not rhyme with anything." It does (sky, high). In character for a bad rhymer ("forces rhymes that do not exist"), but a reader may take it as an error. | Keep as a joke or have Tilly react. |

## Tone and broad-audience check

No line or description is cruel, frightening or exclusionary. No villain, death or peril appears in any scene. Humor comes from voices and situations. The only wording watched: "drowned lighthouse" in the Luminara `world_history` and in Nerine's `history`. It is gentle in context; "sunken" would be softer if wanted.

## Names, origins and relationships

- Character IDs match the glossary rule (given and family name; one ID for the Twain). Aliases in the glossary match the data (`Old Burdock` is Burdock's nickname; `Junie`, `Hortense`, `Wick`).
- Home dimensions are consistent between documents and data (Wick, Hortense, Junie at Verdant Hollow; Burdock, Ione, Fitch and Thessaly at the Nursery).
- The relationship map matches the data except D-03.
- Twelve years is used consistently (Wick's ledger, the Wayroot's sleep, the Emberwild recipe).

## Not verified

- Name originality beyond the five saved wiki pages (T126 is the real test).
- That the placeholder scenes will survive into the full dimension chapters.
- Any gameplay behavior beyond what the data records (triggers, Marks flow, board behavior).
