# Chapter Outline: Opening to the First Unlock and the Keystone

**Status: APPROVED canon (director, 2026-12-15); generated from data/ on 2026-12-15.**

This outline follows the chapters in [`data/stories.json`](../../data/stories.json) (authoritative) and the story in [story.md](story.md). It covers the opening, the first unlock, the Verdant Hollow Keystone, the reveal sequence, and the threads left unresolved on purpose (FR-011, SC-010). Full scene scripts: [scenes-opening.md](scenes-opening.md) and [scenes-milestones.md](scenes-milestones.md). Lookups: [cross-references.md](cross-references.md). Mark amounts are placeholders.

## Chapters in the data

| Chapter ID | Dimension | Order | Title | Scenes (in order) | Prerequisites | State |
| --- | --- | --- | --- | --- | --- | --- |
| `verdant_ch1_last_open_door` | `verdant_hollow` | 1 | The Last Open Door | `nursery_opening_01`, `nursery_arrival_02`, `nursery_first_visitor_03`, `nursery_first_journey_04`, `nursery_first_discovery_05`, `nursery_order_06`, `nursery_upgrade_01` | none | Authored |
| `verdant_ch2_council` | `verdant_hollow` | 2 | A Matter for the Council | `verdant_junie_intro_08`, `nursery_fitch_arrives`, `nursery_greenhouse_mended` | completed_quest `verdant_first_bloom` | Authored |
| `verdant_ch3_keystone` | `verdant_hollow` | 3 | The Keystone | `nursery_wayroot_wakes`, `nursery_loft_opens`, `verdant_finale` | completed_quest `verdant_dawn_patrol` | Authored |
| `cloudmere_ch1_windward` | `cloudmere_isles` | 1 | Windward (placeholder) | `cloudmere_finale` | unlocked_dimension `cloudmere_isles` | Placeholder |
| `luminara_ch1_descent` | `luminara_deep` | 1 | Descent (placeholder) | `luminara_finale` | unlocked_dimension `luminara_deep` | Placeholder |
| `emberwild_ch1_warm_welcome` | `emberwild` | 1 | Warm Welcome (placeholder) | `emberwild_finale` | unlocked_dimension `emberwild` | Placeholder |
| `shimmering_ch1_glass_plain` | `shimmering_expanse` | 1 | The Glass Plain (placeholder) | `shimmering_finale` | unlocked_dimension `shimmering_expanse` | Placeholder |
| `starfall_ch1_first_seed` | `starfall_gardens` | 1 | The First Seed (placeholder) | `starfall_finale` | unlocked_dimension `starfall_gardens` | Placeholder |

Each placeholder chapter holds one scene that stands in for that dimension's Keystone until the dimension is built. The dimension documents propose three chapters per dimension; those are not in the data.

## The opening to the Keystone (Verdant Hollow)

Premise (from [story.md](story.md)): the player inherits the crumbling Nursery from a great-aunt who went to check on one seed, and wakes the Wayroot one grateful visitor at a time. The emotional core is tending: neglected things return when someone pays attention.

### Chapter 1: The Last Open Door

Summary (data): you inherit the Nursery, meet Wick, and answer Hortense's first request.

| # | Scene | Location | Beat | Gameplay link in the data |
| --- | --- | --- | --- | --- |
| 1 | `nursery_opening_01` | `nursery_courtyard` | Opening. Thessaly's echo-bloom letter at dusk: the Nursery is the heir's; "Wake the Wayroot. Meet Wick. Mind the brambles." | First launch ([story.md](story.md)) |
| 2 | `nursery_arrival_02` | `nursery_courtyard` | Arrival and companion. Wick has kept the ledger open for twelve years, calls the player "dear proprietor", and proposes moonflowers. | Introduces Wick (`introduction_scene_id`) |
| 3 | `nursery_first_visitor_03` | `nursery_courtyard` | First visitor. Magistrate Hortense Mossop squeezes through the half-stuck gate and asks for one moonflower bloom. | Order `moonflower_first_request` appears on the board screen |
| 4 | `nursery_first_journey_04` | `verdant_waygate` | First journey. Wick shows the last open Waygate, which leads to Verdant Hollow. | The Verdant Hollow board opens |
| 5 | `nursery_first_discovery_05` | `verdant_waygate` | First discovery. The first bloom hums; Thessaly's voice is in it (footnote four). | none recorded |
| 6 | `nursery_order_06` | `nursery_reception` | First order. Hortense takes the bloom; Wick stamps four bronze Marks and suggests tidying the courtyard. | Quest `verdant_first_bloom`; upgrade screen highlights Clear the Courtyard; scene completion gates upgrade `clear_the_courtyard` |
| 7 | `nursery_upgrade_01` | `nursery_courtyard` | First upgrade. Brambles clear, lanterns light, Burdock arrives with his squeaky barrow. | Narrative scene of upgrade `clear_the_courtyard` (4 bronze): `advance_stage 1`, `reveal_character burdock_thistlewhistle` |

### Chapter 2: A Matter for the Council

Summary (data): the Hollow's problems, in order. Junie joins, and the Greenhouse is mended. Prerequisite: quest `verdant_first_bloom`.

| # | Scene | Location | Beat | Gameplay link in the data |
| --- | --- | --- | --- | --- |
| 8 | `verdant_junie_intro_08` | `verdant_council_hall` | Junie skids into the Council Hall with goods and a request for seeds. | Junie's quests become available; unlocks collectible `hedge_post_stamp`; related scene of quest `verdant_seed_supply` |
| 9 | `nursery_fitch_arrives` | `nursery_reception` | Fitch sets a clinking bag on the desk; Wick owes a button and eyes a lantern. | none recorded |
| 10 | `nursery_greenhouse_mended` | `nursery_greenhouse` | Fresh glass, hanging pots, growing beds. | Narrative scene of upgrade `mend_the_greenhouse` (6 bronze): `advance_stage 2` |

### Chapter 3: The Keystone

Summary (data): the Wayroot wakes, and an echo-bloom reveals that the gateways are a plant and points toward Cloudmere. Prerequisite: quest `verdant_dawn_patrol`.

| # | Scene | Location | Beat | Gameplay link in the data |
| --- | --- | --- | --- | --- |
| 11 | `nursery_wayroot_wakes` | `nursery_gateway_room` | First unlock. The trunk glows, a bud opens, Wick notes the lamps are always lit at dusk and he never lights them. | Narrative scene of upgrade `wake_the_wayroot_heart` (3 silver): `advance_stage 3`, `unlock_gateway cloudmere_isles` |
| 12 | `nursery_loft_opens` | `nursery_research_loft` | Nursery milestone. Dr. Ione unpacks the loft and asks why moonflowers remember sound. | Narrative scene of upgrade `open_the_research_loft` (4 silver): `advance_stage 4`, `reveal_character ione_quillfern`; the plant encyclopedia opens |
| 13 | `verdant_finale` | `verdant_waygate` | The Keystone. The Wayroot is a plant; Thessaly has gone to find its First Seed; "look toward Cloudmere". | Related scene of quest `verdant_finale` (fulfill order `moonflower_third_request`); required with upgrade `wake_the_wayroot_heart` to unlock Cloudmere Isles |

The scene lists above are the chapter orders from the data. Triggers are conditions, not a fixed sequence; where the trigger conditions and the listed order differ, see [continuity-notes.md](continuity-notes.md).

## The first unlock

Cloudmere Isles unlocks when the player has installed upgrade `wake_the_wayroot_heart` and completed scene `verdant_finale` (`data/dimensions.json`). The data chain behind it:

1. Scene `nursery_order_06` completes (first order paid out).
2. Upgrade `clear_the_courtyard` (4 bronze) installs; scene `nursery_upgrade_01`.
3. Upgrade `mend_the_greenhouse` (6 bronze) installs; scene `nursery_greenhouse_mended`.
4. Quest `verdant_first_bloom` is complete, then upgrade `wake_the_wayroot_heart` (3 silver) installs; scene `nursery_wayroot_wakes`.
5. Scene `verdant_finale` completes (quest `verdant_finale`, order `moonflower_third_request`, after quest `verdant_dawn_patrol`).

Later unlocks follow the same pattern: an installed upgrade plus the completed finale scene of the previous dimension (see [nursery-progression.md](nursery-progression.md) and [cross-references.md](cross-references.md)).

## Reveal sequence

What the player learns, in story order. "Open" means not answered by the end of the authored content.

| Step | Scene | Revelation | State |
| --- | --- | --- | --- |
| 1 | `nursery_opening_01` | Thessaly has gone to check on one seed, "back by tea"; the Nursery is the heir's; moonflowers remember sound. | Sets up "Where is Thessaly?" |
| 2 | `nursery_arrival_02` | Wick has kept the ledger open for twelve years. | Answered |
| 3 | `nursery_first_discovery_05` | A bloom hums Thessaly's voice. | Confirms echo-blooms |
| 4 | `nursery_order_06` | The Wayroot counts Marks. | Answered |
| 5 | `nursery_wayroot_wakes` | The Wayroot has a heartbeat and the first gate has bloomed. The lamps in the Gateway Room are lit at dusk and Wick does not light them. | The lamp hook sets up "Who is the Night Visitor?" (open) |
| 6 | `nursery_loft_opens` | Dr. Ione wants to know why moonflowers remember sound. | Open |
| 7 | `verdant_finale` | The Wayroot is a plant that stops blooming when it is not looked after; Thessaly went to find its First Seed; the trail leads to Cloudmere. | Answers "Why did the Wayroot stop?" in part |
| 8 | `cloudmere_finale` (placeholder) | A kite-letter from Thessaly waits "from a woman with a thermos". | Trail continues |
| 9 | `luminara_finale` (placeholder) | A journal Thessaly left says the Wayroot is a plant ("We did not believe her"). | Corroborates step 7 |
| 10 | `emberwild_finale` (placeholder) | A pressed ember-leaf "shows where she looked next". | Trail continues |
| 11 | `shimmering_finale` (placeholder) | A prism keeps saying "Starfall". | Names the last door |
| 12 | `starfall_finale` (placeholder) | Thessaly is found, alive; "Time runs oddly here"; the Night Visitor, an echo of Thessaly in a moonflower, greets the heir; Wick's ledger is "still open" and Thessaly says to start a new page. | Resolves "Where is Thessaly?". The Night Visitor's nature (an echo, per `characters.json` and [relationships.md](relationships.md)) is not stated in the placeholder scene's dialogue. |

Per [story.md](story.md), the main arc resolves when the Wayroot blooms again and every Waygate wakes; Thessaly chooses to stay and teach rather than take the Nursery back. The Starfall scene is a placeholder in the data; the full resolution scene is not yet authored.

## Planned chapters (placeholders)

The local problem and Keystone for each planned dimension, from [story.md](story.md). Only the finale scene exists in the data.

| Dimension | Local problem (funny, solvable) | Keystone | Placeholder scene |
| --- | --- | --- | --- |
| Cloudmere Isles | The islands keep drifting apart because nobody agrees where "north" is | A kite-letter from Thessaly | `cloudmere_finale` |
| Luminara Deep | Everyone's glow-signals got crossed and the town thinks it is permanently embarrassed | A waterlogged field journal | `luminara_finale` |
| Emberwild | The Harvest Festival cannot start without a recipe that was borrowed twelve years ago | A pressed ember-leaf | `emberwild_finale` |
| Shimmering Expanse | Light bends the wrong way and no one can find their own reflection | A prism that plays Thessaly's voice and names Starfall | `shimmering_finale` |
| Starfall Gardens | The First Greenhouse; time runs oddly | The reunion and the First Seed | `starfall_finale` |

## Threads left unresolved on purpose

These must not be presented as resolved by any authored scene (SC-010). Expanded in [future-and-scope.md](future-and-scope.md).

| Thread | Introduced | Clues in the data | Status after the authored story |
| --- | --- | --- | --- |
| Who planted the first Wayroot? | Starfall | The Night Visitor's lantern bears a crescent-and-leaf mark "older than any records" | Open on purpose |
| Are there more than six doors? | After the finale | The Wayroot has branches with no gate yet ([story.md](story.md)) | Open on purpose |
| What does a Wayroot want? | Not tied to a scene in the data | It seems to like Wick ([story.md](story.md)) | Open on purpose |
| Why do moonflowers remember sound? | `nursery_opening_01`, `nursery_loft_opens` | Dr. Ione's research question; Thessaly has a theory involving "a very patient moon" ([story.md](story.md)) | Open on purpose |
| Who keeps the First Seed? | Starfall | "a seed needs a keeper" ([story.md](story.md)) | The keeper is not named in the data or story.md; no authored scene resolves it |

## Tone guardrails

No villain; no death or peril on screen; every dimension's problem is solved by cooperation and an excellent plant; humor comes from voices and situations, never cruelty. Full rules: [story.md](story.md) and [glossary.md](glossary.md).
