# Milestone Scene Scripts

**Status: APPROVED canon (director, 2026-12-15); generated from data/ on 2026-12-15.**

Scope: the milestone scenes of the story: the first unlock (Wayroot Heart wakes), a Nursery milestone (Research Loft opens), the Verdant Hollow Keystone (an owner-mystery revelation and the first future-dimension hook), and the five placeholder dimension finales. Fields follow FR-014; dialogue is verbatim from [`data/stories.json`](../../data/stories.json), which is authoritative. The opening chapters are in [scenes-opening.md](scenes-opening.md); structure is in [chapters.md](chapters.md).

Scenes marked PLACEHOLDER stand in for planned dimensions (status `planned` in `data/dimensions.json`). Their text is approved canon for the beat they carry, but the dimension chapters, quests and board content are not built.

## Beat map

| Beat | Scene | What it does (from the data) |
| --- | --- | --- |
| First unlock | [`nursery_wayroot_wakes`](#nursery_wayroot_wakes) | Narrative scene of upgrade `wake_the_wayroot_heart`, whose unlock effects are `advance_stage 3` and `unlock_gateway cloudmere_isles`. Also plants the Night Visitor hook (lamps lit at dusk). |
| Nursery milestone | [`nursery_loft_opens`](#nursery_loft_opens) | Narrative scene of upgrade `open_the_research_loft`; reveals Dr. Ione; the plant encyclopedia opens. |
| Owner-mystery revelation and first future-dimension hook | [`verdant_finale`](#verdant_finale) | Thessaly's echo-bloom says the Wayroot is a plant and points toward Cloudmere. Cloudmere Isles requires this scene and upgrade `wake_the_wayroot_heart`. |
| Hook to Luminara and Emberwild | [`cloudmere_finale`](#cloudmere_finale) | Kite-letter from Thessaly. Completing it is a prerequisite of upgrade `grow_the_second_gate` and of Luminara Deep and Emberwild. |
| Hook to Shimmering Expanse | [`luminara_finale`](#luminara_finale), [`emberwild_finale`](#emberwild_finale) | Field journal; pressed ember-leaf. Both are prerequisites of upgrade `raise_the_conservatory` and of Shimmering Expanse. |
| Hook to Starfall Gardens | [`shimmering_finale`](#shimmering_finale) | A prism keeps saying "Starfall". Prerequisite of upgrade `bloom_the_wayroot` and of Starfall Gardens. |
| Reunion | [`starfall_finale`](#starfall_finale) | Thessaly is found; Wick opens a new ledger page. |

## Verdant Hollow milestones

### `nursery_wayroot_wakes`

| Field | Value |
| --- | --- |
| Scene ID | `nursery_wayroot_wakes` |
| Group | Chapter 3: first unlock (Wayroot Heart wakes) |
| Chapter | `verdant_ch3_keystone` (The Keystone) |
| Location | `nursery_gateway_room` (The Gateway Room); background asset `environment_nursery_neglected` |
| Characters present | Wick (`wick_candlewhisk`) |
| Objective | Wake the Wayroot Heart and plant the Night Visitor hook. |
| Visual composition | A dark round room where a vast trunk begins to glow; a single bud opens among the roots. |
| Character expressions | Wick: worried, proud, distracted (scene list: worried, proud, distracted) |
| Actions | `roots_glow`, `bud_opens`, `lamps_flicker` |
| Player interaction | Tap to advance. The Gateway Room art changes. |
| Transition | `next_scene_id` is null: the scene ends. Next in chapter order: `nursery_loft_opens` (no `next_scene_id` link in the data; what starts that scene is listed in its own Transition row). Data references: Narrative scene of upgrade `wake_the_wayroot_heart`. Chapter prerequisite: completed_quest `verdant_dawn_patrol`. |

Dialogue (verbatim from `data/stories.json`):

1. **Wick** (`wick_candlewhisk`, expression `worried`, position `right`): "Dear proprietor, the Wayroot... it has a heartbeat."
2. **Wick** (`wick_candlewhisk`, expression `proud`, position `right`): "It is awake. A tiny blossom, a knot in the root. The first gate has bloomed."
3. **Wick** (`wick_candlewhisk`, expression `distracted`, position `right`): "Odd. I always find the lamps lit at dusk in here. I never light them. Ooh, a lantern. Sorry."

### `nursery_loft_opens`

| Field | Value |
| --- | --- |
| Scene ID | `nursery_loft_opens` |
| Group | Chapter 3: Research Loft opens |
| Chapter | `verdant_ch3_keystone` (The Keystone) |
| Location | `nursery_research_loft` (The Research Loft); background asset `environment_nursery_neglected` |
| Characters present | Wick (`wick_candlewhisk`), Dr. Ione (`ione_quillfern`) |
| Objective | Open the Research Loft and introduce Dr. Ione. |
| Visual composition | A tall owl with enormous spectacles unpacks specimen drawers in a lamp-lit attic. |
| Character expressions | Dr. Ione: neutral, proud; Wick: delighted (scene list: neutral, delighted, proud) |
| Actions | `ione_unpacks`, `lamp_owl_wakes` |
| Player interaction | Tap to advance. The plant encyclopedia opens. |
| Transition | `next_scene_id` is null: the scene ends. Next in chapter order: `verdant_finale` (no `next_scene_id` link in the data; what starts that scene is listed in its own Transition row). Data references: Narrative scene of upgrade `open_the_research_loft`. |

Dialogue (verbatim from `data/stories.json`):

1. **Dr. Ione** (`ione_quillfern`, expression `neutral`, position `left`): "Point one: the loft is intact. Point two: someone has fed the lamp owl. Point three: I am Dr. Ione Quillfern. How do you do."
2. **Wick** (`wick_candlewhisk`, expression `delighted`, position `right`): "Dr. Ione! Thessaly wrote of you. Welcome."
3. **Dr. Ione** (`ione_quillfern`, expression `proud`, position `left`): "Point four: moonflowers remember sound. I should very much like to know why."

### `verdant_finale`

| Field | Value |
| --- | --- |
| Scene ID | `verdant_finale` |
| Group | Chapter 3: Keystone and Cloudmere hook |
| Chapter | `verdant_ch3_keystone` (The Keystone) |
| Location | `verdant_waygate` (The Last Open Waygate); background asset `environment_verdant_hollow_background` |
| Characters present | Wick (`wick_candlewhisk`), Hortense (`hortense_mossop`), Thessaly (`thessaly_bramblecote`) |
| Objective | Deliver the Keystone and point toward Cloudmere. |
| Visual composition | The Waygate arch in full bloom; an echo-bloom opens and Thessaly's voice fills the clearing. |
| Character expressions | Thessaly: delighted, determined; Wick: proud; Hortense: proud (scene list: delighted, determined, proud) |
| Actions | `echo_bloom_opens`, `waygate_blooms` |
| Player interaction | Tap to advance. Cloudmere Isles becomes available once its upgrade is installed. |
| Transition | `next_scene_id` is null: the scene ends. Last scene of chapter `verdant_ch3_keystone`. Data references: Related scene of quest `verdant_finale`; Prerequisite of the unlock of dimension `cloudmere_isles`. |

Dialogue (verbatim from `data/stories.json`):

1. **Thessaly** (`thessaly_bramblecote`, expression `delighted`, position `center`): "Footnote five: the Wayroot is not a machine. It is a plant. A very large, very old, very sulky plant. It stops blooming when it is not looked after."
2. **Thessaly** (`thessaly_bramblecote`, expression `determined`, position `center`): "I have gone to find its First Seed. If you can hear this, look toward Cloudmere. They are enthusiastic about kites."
3. **Wick** (`wick_candlewhisk`, expression `proud`, position `right`): "Cloudmere. Of course. Dear proprietor, a new door has opened."
4. **Hortense** (`hortense_mossop`, expression `proud`, position `left`): "The chair recognizes a very good beginning."

## Placeholder dimension finales

### `cloudmere_finale`

| Field | Value |
| --- | --- |
| Scene ID | `cloudmere_finale` |
| Group | Placeholder finale: Cloudmere Isles Keystone (kite-letter) |
| Chapter | `cloudmere_ch1_windward` (Windward (placeholder)) |
| Status | PLACEHOLDER: the data marks this scene as standing in for the planned dimension content (dimension status: planned). |
| Location | `cloudmere_windmill_isle` (Windmill Isle); background asset `environment_cloudmere_isles` |
| Characters present | Captain Zephyra (`zephyra_gale_pettibone`), Cumulus (`cumulus_woolsworth`) |
| Objective | Placeholder: stands in for the Cloudmere Keystone (a kite-letter from Thessaly). |
| Visual composition | A windmill islet above the clouds; a puffin captain and a cloud-sheep hold a kite with a letter tied to it. |
| Character expressions | Captain Zephyra: delighted, proud; Cumulus: neutral (scene list: delighted, neutral, proud) |
| Actions | `kite_flutters` |
| Player interaction | Tap to advance. |
| Transition | `next_scene_id` is null: the scene ends. Last scene of chapter `cloudmere_ch1_windward`. Data references: Prerequisite of upgrade `grow_the_second_gate`; Prerequisite of the unlock of dimension `luminara_deep`; Prerequisite of the unlock of dimension `emberwild`. Chapter prerequisite: unlocked_dimension `cloudmere_isles`. |

Dialogue (verbatim from `data/stories.json`):

1. **Captain Zephyra** (`zephyra_gale_pettibone`, expression `delighted`, position `left`): "Ahoy! North is whichever way the windsock says, and the windsock says you are late."
2. **Cumulus** (`cumulus_woolsworth`, expression `neutral`, position `right`): "Late for... what was I saying?"
3. **Captain Zephyra** (`zephyra_gale_pettibone`, expression `proud`, position `left`): "We have a kite-letter for you, from a woman with a thermos."

### `luminara_finale`

| Field | Value |
| --- | --- |
| Scene ID | `luminara_finale` |
| Group | Placeholder finale: Luminara Deep Keystone (field journal) |
| Chapter | `luminara_ch1_descent` (Descent (placeholder)) |
| Status | PLACEHOLDER: the data marks this scene as standing in for the planned dimension content (dimension status: planned). |
| Location | `luminara_shell_town` (The Shell Town); background asset `environment_luminara_deep` |
| Characters present | Auntie Nerine (`nerine_pearlbury`), Finn (`finnegan_gleam`) |
| Objective | Placeholder: stands in for the Luminara Keystone (a field journal). |
| Visual composition | A glowing shell town where everyone's lights blink in embarrassed colors. |
| Character expressions | Auntie Nerine: delighted, proud; Finn: worried (scene list: delighted, worried, proud) |
| Actions | `glow_flashes` |
| Player interaction | Tap to advance. |
| Transition | `next_scene_id` is null: the scene ends. Last scene of chapter `luminara_ch1_descent`. Data references: Prerequisite of upgrade `raise_the_conservatory`; Prerequisite of the unlock of dimension `shimmering_expanse`. Chapter prerequisite: unlocked_dimension `luminara_deep`. |

Dialogue (verbatim from `data/stories.json`):

1. **Auntie Nerine** (`nerine_pearlbury`, expression `delighted`, position `left`): "Dearie! Mind the kelp. Everyone is glowing and nobody means to."
2. **Finn** (`finnegan_gleam`, expression `worried`, position `right`): "Sorry. That was me. Sorry."
3. **Auntie Nerine** (`nerine_pearlbury`, expression `proud`, position `left`): "Here is the journal your Thessaly left. It says the Wayroot is a plant. We did not believe her, dearie."

### `emberwild_finale`

| Field | Value |
| --- | --- |
| Scene ID | `emberwild_finale` |
| Group | Placeholder finale: Emberwild Keystone (pressed ember-leaf) |
| Chapter | `emberwild_ch1_warm_welcome` (Warm Welcome (placeholder)) |
| Status | PLACEHOLDER: the data marks this scene as standing in for the planned dimension content (dimension status: planned). |
| Location | `emberwild_hearth_hall` (The Hearth Hall); background asset `environment_emberwild` |
| Characters present | Tilly (`ottilie_cinderbrook`), Brannoch (`brannoch_embersong`) |
| Objective | Placeholder: stands in for the Emberwild Keystone (a pressed ember-leaf). |
| Visual composition | A hearth hall bright with falling leaves and the smell of pie. |
| Character expressions | Tilly: delighted, proud; Brannoch: proud (scene list: delighted, proud) |
| Actions | `pie_served`, `lute_strum` |
| Player interaction | Tap to advance. |
| Transition | `next_scene_id` is null: the scene ends. Last scene of chapter `emberwild_ch1_warm_welcome`. Data references: Prerequisite of upgrade `raise_the_conservatory`; Prerequisite of the unlock of dimension `shimmering_expanse`. Chapter prerequisite: unlocked_dimension `emberwild`. |

Dialogue (verbatim from `data/stories.json`):

1. **Tilly** (`ottilie_cinderbrook`, expression `delighted`, position `left`): "A heaping measure of welcome! Sit. Eat. Speak after pie."
2. **Brannoch** (`brannoch_embersong`, expression `proud`, position `right`): "Oh hear my tune of the autumn moon, and... pie! Pie does not rhyme with anything. Moving on."
3. **Tilly** (`ottilie_cinderbrook`, expression `proud`, position `left`): "Take this pressed ember-leaf. It shows where she looked next."

### `shimmering_finale`

| Field | Value |
| --- | --- |
| Scene ID | `shimmering_finale` |
| Group | Placeholder finale: Shimmering Expanse Keystone (prism) |
| Chapter | `shimmering_ch1_glass_plain` (The Glass Plain (placeholder)) |
| Status | PLACEHOLDER: the data marks this scene as standing in for the planned dimension content (dimension status: planned). |
| Location | `shimmering_glass_plain` (The Glass Plain); background asset `environment_shimmering_expanse` |
| Characters present | Professor Opaline (`opaline_facet`), The Twain (`mirabel_and_mirabelle_twain`) |
| Objective | Placeholder: stands in for the Shimmering Keystone (a prism that plays Thessaly's voice). |
| Visual composition | A mirror-flat plain of faceted spires splashed with rainbow light. |
| Character expressions | Professor Opaline: delighted, proud; The Twain: delighted (scene list: delighted, proud) |
| Actions | `prism_hums` |
| Player interaction | Tap to advance. |
| Transition | `next_scene_id` is null: the scene ends. Last scene of chapter `shimmering_ch1_glass_plain`. Data references: Prerequisite of upgrade `bloom_the_wayroot`; Prerequisite of the unlock of dimension `starfall_gardens`. Chapter prerequisite: unlocked_dimension `shimmering_expanse`. |

Dialogue (verbatim from `data/stories.json`):

1. **Professor Opaline** (`opaline_facet`, expression `delighted`, position `left`): "Welcome to the Glass Plain! Do not trust your reflection. It certainly does not trust you."
2. **The Twain** (`mirabel_and_mirabelle_twain`, expression `delighted`, position `right`): "We found a prism that plays a voice, and it keeps saying: Starfall."
3. **Professor Opaline** (`opaline_facet`, expression `proud`, position `left`): "Starfall. How dramatic."

### `starfall_finale`

| Field | Value |
| --- | --- |
| Scene ID | `starfall_finale` |
| Group | Placeholder finale: Starfall Gardens reunion and the First Seed |
| Chapter | `starfall_ch1_first_seed` (The First Seed (placeholder)) |
| Status | PLACEHOLDER: the data marks this scene as standing in for the planned dimension content (dimension status: planned). |
| Location | `starfall_first_greenhouse` (The First Greenhouse); background asset `environment_starfall_gardens` |
| Characters present | Vesper (`vesper_almanac`), The Night Visitor (`night_visitor`), Thessaly (`thessaly_bramblecote`), Wick (`wick_candlewhisk`) |
| Objective | Placeholder: stands in for the reunion and the First Seed. |
| Visual composition | A glass dome under wandering constellations; a gardener in a patched coat looks up from a bed of starflowers. |
| Character expressions | Vesper: neutral; The Night Visitor: delighted; Thessaly: delighted, proud; Wick: sheepish (scene list: neutral, delighted, proud, sheepish) |
| Actions | `stars_drift`, `reunion` |
| Player interaction | Tap to advance. |
| Transition | `next_scene_id` is null: the scene ends. Last scene of chapter `starfall_ch1_first_seed`. Chapter prerequisite: unlocked_dimension `starfall_gardens`. |

Dialogue (verbatim from `data/stories.json`):

1. **Vesper** (`vesper_almanac`, expression `neutral`, position `left`): "I will have told you that yesterday: welcome."
2. **The Night Visitor** (`night_visitor`, expression `delighted`, position `left`): "Dear heir... you found the door..."
3. **Thessaly** (`thessaly_bramblecote`, expression `delighted`, position `center`): "Footnote six: I was only gone a little while! Time runs oddly here."
4. **Wick** (`wick_candlewhisk`, expression `sheepish`, position `right`): "Dear Thessaly. The ledger is... still open."
5. **Thessaly** (`thessaly_bramblecote`, expression `proud`, position `center`): "Then let us start a new page."
