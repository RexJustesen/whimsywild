# Opening Scene Scripts: Chapters 1 to 3 of Verdant Hollow

**Status: APPROVED canon (director, 2026-12-15); generated from data/ on 2026-12-15.**

Scope: the reviewable script for every scene of `verdant_ch1_last_open_door`, `verdant_ch2_council` and `verdant_ch3_keystone` with the FR-014 fields (scene ID, location, characters, objective, visual composition, expressions, actions, dialogue, player interaction, transition). Dialogue is copied verbatim from [`data/stories.json`](../../data/stories.json), which is authoritative; if this file and the data ever differ, the data wins and this file must be regenerated. Chapter structure and reveal order are in [chapters.md](chapters.md). The Chapter 3 scenes are also listed in [scenes-milestones.md](scenes-milestones.md) with the other milestone scenes (identical text).

Living-Nurseries opening rule: a new game plays only `nursery_opening_01` and `nursery_arrival_02` before the hub becomes interactive. Later visitor, journey, discovery and Marks explanations are shown through the goals book and one-time introductions.

Conventions: a scene with `next_scene_id: null` ends; the data records no trigger beyond the references listed in its Transition row, so this file does not invent one. Mark amounts are placeholders. Ship-ready backgrounds for restored Nursery rooms are not registered yet (every Nursery location uses `environment_nursery_neglected` in `data/locations.json`).

| Order | Scene | Group |
| --- | --- | --- |
| 1 | [`nursery_opening_01`](#nursery_opening_01) | Opening |
| 2 | [`nursery_arrival_02`](#nursery_arrival_02) | Arrival and companion (Wick) |
| 3 | [`nursery_first_visitor_03`](#nursery_first_visitor_03) | First visitor and first order request |
| 4 | [`nursery_first_journey_04`](#nursery_first_journey_04) | First dimensional journey |
| 5 | [`nursery_first_discovery_05`](#nursery_first_discovery_05) | First discovery |
| 6 | [`nursery_order_06`](#nursery_order_06) | First order fulfilled (Marks) |
| 7 | [`nursery_upgrade_01`](#nursery_upgrade_01) | First upgrade |
| 8 | [`verdant_junie_intro_08`](#verdant_junie_intro_08) | Chapter 2: Junie joins |
| 9 | [`nursery_fitch_arrives`](#nursery_fitch_arrives) | Chapter 2: Fitch arrives |
| 10 | [`nursery_greenhouse_mended`](#nursery_greenhouse_mended) | Chapter 2: second upgrade (Greenhouse) |
| 11 | [`nursery_wayroot_wakes`](#nursery_wayroot_wakes) | Chapter 3: first unlock (Wayroot Heart wakes) |
| 12 | [`nursery_loft_opens`](#nursery_loft_opens) | Chapter 3: Research Loft opens |
| 13 | [`verdant_finale`](#verdant_finale) | Chapter 3: Keystone and Cloudmere hook |

## Chapter 1: The Last Open Door (`verdant_ch1_last_open_door`)

You inherit the Nursery, meet Wick, and answer Hortense's first request.

### `nursery_opening_01`

| Field | Value |
| --- | --- |
| Scene ID | `nursery_opening_01` |
| Group | Opening |
| Chapter | `verdant_ch1_last_open_door` (The Last Open Door) |
| Location | `nursery_courtyard` (The Courtyard); background asset `environment_nursery_neglected` |
| Characters present | Thessaly (`thessaly_bramblecote`) |
| Objective | Open the story with Thessaly's echo-bloom letter. |
| Visual composition | Portrait: the neglected Bramblecote Hall at dusk, a single glowing moonflower in the foreground cracking open to play a voice. |
| Character expressions | Thessaly: delighted, determined, proud (scene list: delighted, determined, proud) |
| Actions | `moonflower_opens`, `camera_drifts_up_to_the_manor` |
| Player interaction | Tap to advance each line. |
| Transition | Advances to `nursery_arrival_02`. |

Dialogue (verbatim from `data/stories.json`):

1. **Thessaly** (`thessaly_bramblecote`, expression `delighted`, position `center`): "Hello, dear heir! If you can hear this, the moonflower worked. (Footnote one: moonflowers remember sound. Footnote two: I should have mentioned that sooner.)"
2. **Thessaly** (`thessaly_bramblecote`, expression `determined`, position `center`): "I have gone to check on one seed. Back by tea. If tea has become inconvenient, the Nursery is yours."
3. **Thessaly** (`thessaly_bramblecote`, expression `proud`, position `center`): "Wake the Wayroot. Meet Wick. Mind the brambles. (Footnote three: there are a great many brambles.)"

### `nursery_arrival_02`

| Field | Value |
| --- | --- |
| Scene ID | `nursery_arrival_02` |
| Group | Arrival and companion (Wick) |
| Chapter | `verdant_ch1_last_open_door` (The Last Open Door) |
| Location | `nursery_courtyard` (The Courtyard); background asset `environment_nursery_neglected` |
| Characters present | Wick (`wick_candlewhisk`) |
| Objective | Introduce Wick and the player's role. |
| Visual composition | Wick at the iron gate holding the ledger, lanterns unlit behind him, brambles framing the path. |
| Character expressions | Wick: flustered, delighted, neutral, distracted, proud (scene list: flustered, delighted, neutral, distracted, proud) |
| Actions | `wick_hops_back`, `bow`, `lamp_glance` |
| Player interaction | Tap to advance. The player is addressed as 'dear proprietor'. |
| Transition | Advances to `nursery_first_visitor_03`. Entered from `nursery_opening_01`. |

Dialogue (verbatim from `data/stories.json`):

1. **Wick** (`wick_candlewhisk`, expression `flustered`, position `right`): "Oh! Oh my. A person. At the gate. Standing! Forgive me, I have been talking to the fountain."
2. **Wick** (`wick_candlewhisk`, expression `delighted`, position `right`): "Welcome home, dear proprietor. Mind the brambles. And the other brambles. Those are different brambles."
3. **Wick** (`wick_candlewhisk`, expression `neutral`, position `right`): "I am Wickham Candlewhisk, but Wick will do. Twelve years I have kept the ledger open. Not one page lost."
4. **Wick** (`wick_candlewhisk`, expression `distracted`, position `right`): "Ooh, a lantern. Sorry. Where was I? Ledgers."
5. **Wick** (`wick_candlewhisk`, expression `proud`, position `right`): "Now. A nursery needs visitors, visitors need plants, and plants need you. Shall we begin with moonflowers?"

### `nursery_first_visitor_03`

| Field | Value |
| --- | --- |
| Scene ID | `nursery_first_visitor_03` |
| Group | First visitor and first order request |
| Chapter | `verdant_ch1_last_open_door` (The Last Open Door) |
| Location | `nursery_courtyard` (The Courtyard); background asset `environment_nursery_neglected` |
| Characters present | Wick (`wick_candlewhisk`), Hortense (`hortense_mossop`) |
| Objective | Bring the first visitor and give the first order. |
| Visual composition | A slow tortoise with a garden on her shell squeezes through the half-stuck gate while Wick flaps in alarm. |
| Character expressions | Hortense: neutral, proud; Wick: flustered, delighted (scene list: neutral, flustered, proud, delighted) |
| Actions | `gate_creaks`, `hortense_enters`, `wick_flaps` |
| Player interaction | Tap to advance. The first order, moonflower_first_request, appears on the board screen. |
| Transition | Advances to `nursery_first_journey_04`. Entered from `nursery_arrival_02`. |

Dialogue (verbatim from `data/stories.json`):

1. **Hortense** (`hortense_mossop`, expression `neutral`, position `left`): "The chair recognizes... a very overgrown gate. Is anyone in?"
2. **Wick** (`wick_candlewhisk`, expression `flustered`, position `right`): "Magistrate Mossop! A visitor! Dear proprietor, a visitor!"
3. **Hortense** (`hortense_mossop`, expression `proud`, position `left`): "I require one moonflower bloom for the Council Hall. A matter of centerpieces. I have a motion, and I shall second it myself."
4. **Wick** (`wick_candlewhisk`, expression `delighted`, position `right`): "Merge two seeds into a sprout, dear proprietor, and two sprouts into a bloom. I shall write it in the ledger."

### `nursery_first_journey_04`

| Field | Value |
| --- | --- |
| Scene ID | `nursery_first_journey_04` |
| Group | First dimensional journey |
| Chapter | `verdant_ch1_last_open_door` (The Last Open Door) |
| Location | `verdant_waygate` (The Last Open Waygate); background asset `environment_verdant_hollow_background` |
| Characters present | Wick (`wick_candlewhisk`) |
| Objective | Explain the first dimensional journey to Verdant Hollow. |
| Visual composition | The last open Waygate, a glowing root-and-flower arch among mossy logs, with fireflies drifting past. |
| Character expressions | Wick: delighted, distracted (scene list: delighted, distracted) |
| Actions | `wick_gestures_at_the_waygate`, `fireflies_pass` |
| Player interaction | Tap to advance. The board for Verdant Hollow opens. |
| Transition | `next_scene_id` is null: the scene ends. Next in chapter order: `nursery_first_discovery_05` (no `next_scene_id` link in the data; what starts that scene is listed in its own Transition row). Entered from `nursery_first_visitor_03`. |

Dialogue (verbatim from `data/stories.json`):

1. **Wick** (`wick_candlewhisk`, expression `delighted`, position `right`): "This is the last open Waygate, dear proprietor. It leads to Verdant Hollow, where the moonflowers grow."
2. **Wick** (`wick_candlewhisk`, expression `distracted`, position `right`): "Ooh, fireflies. Sorry. Lovely. Anyway, step through."

### `nursery_first_discovery_05`

| Field | Value |
| --- | --- |
| Scene ID | `nursery_first_discovery_05` |
| Group | First discovery |
| Chapter | `verdant_ch1_last_open_door` (The Last Open Door) |
| Location | `verdant_waygate` (The Last Open Waygate); background asset `environment_verdant_hollow_background` |
| Characters present | Wick (`wick_candlewhisk`), Thessaly (`thessaly_bramblecote`) |
| Objective | Celebrate the first bloom and reveal that moonflowers speak. |
| Visual composition | A cream-and-gold moonflower bloom fills the center; a faint hum rises from it. |
| Character expressions | Wick: delighted, proud; Thessaly: delighted (scene list: delighted, proud) |
| Actions | `bloom_glows`, `hum_plays` |
| Player interaction | Tap to advance. |
| Transition | `next_scene_id` is null: the scene ends. Next in chapter order: `nursery_order_06` (no `next_scene_id` link in the data; what starts that scene is listed in its own Transition row). |

Dialogue (verbatim from `data/stories.json`):

1. **Wick** (`wick_candlewhisk`, expression `delighted`, position `right`): "A bloom! Dear proprietor, listen. It is humming something."
2. **Thessaly** (`thessaly_bramblecote`, expression `delighted`, position `left`): "(Footnote four: if you can hear this, you grew one. Well done, dear heir.)"
3. **Wick** (`wick_candlewhisk`, expression `proud`, position `right`): "That voice. I would know it anywhere. Hold the bloom, dear proprietor, Hortense will be waiting."

### `nursery_order_06`

| Field | Value |
| --- | --- |
| Scene ID | `nursery_order_06` |
| Group | First order fulfilled (Marks) |
| Chapter | `verdant_ch1_last_open_door` (The Last Open Door) |
| Location | `nursery_reception` (Reception); background asset `environment_nursery_neglected` |
| Characters present | Wick (`wick_candlewhisk`), Hortense (`hortense_mossop`) |
| Objective | Pay out the first order and explain Marks. |
| Visual composition | Hortense admires the bloom at a dusty reception desk while Wick stamps the ledger. |
| Character expressions | Hortense: delighted; Wick: proud, neutral (scene list: delighted, proud, neutral) |
| Actions | `ledger_stamp`, `marks_glow` |
| Player interaction | Tap to advance. The upgrade screen highlights Clear the Courtyard. |
| Transition | `next_scene_id` is null: the scene ends. Next in chapter order: `nursery_upgrade_01` (no `next_scene_id` link in the data; what starts that scene is listed in its own Transition row). Data references: Prerequisite of upgrade `clear_the_courtyard`; Related scene of quest `verdant_first_bloom`. |

Dialogue (verbatim from `data/stories.json`):

1. **Hortense** (`hortense_mossop`, expression `delighted`, position `left`): "Splendid. The chair thanks you. The centerpiece is exactly what the Hall needed."
2. **Wick** (`wick_candlewhisk`, expression `proud`, position `right`): "Four bronze Marks, stamped in the ledger! The Wayroot counts them, dear proprietor."
3. **Wick** (`wick_candlewhisk`, expression `neutral`, position `right`): "A tidier courtyard would coax more visitors. Spend your Marks on it, whenever you like."

### `nursery_upgrade_01`

| Field | Value |
| --- | --- |
| Scene ID | `nursery_upgrade_01` |
| Group | First upgrade |
| Chapter | `verdant_ch1_last_open_door` (The Last Open Door) |
| Location | `nursery_courtyard` (The Courtyard); background asset `environment_nursery_neglected` |
| Characters present | Wick (`wick_candlewhisk`), Old Burdock (`burdock_thistlewhistle`) |
| Objective | Show the first upgrade and introduce Burdock. |
| Visual composition | The brambles are gone and the lanterns glow; an old hedgehog pushes a squeaky wheelbarrow through the gate. |
| Character expressions | Old Burdock: neutral, proud; Wick: sheepish, delighted (scene list: sheepish, delighted, neutral, proud) |
| Actions | `brambles_clear`, `lanterns_light`, `wheelbarrow_squeak` |
| Player interaction | Tap to advance. The courtyard art changes to its restored state. |
| Transition | `next_scene_id` is null: the scene ends. Last scene of chapter `verdant_ch1_last_open_door`. Data references: Narrative scene of upgrade `clear_the_courtyard`. |

Dialogue (verbatim from `data/stories.json`):

1. **Old Burdock** (`burdock_thistlewhistle`, expression `neutral`, position `left`): "Hmph. Someone cleared the gate. Took you long enough."
2. **Wick** (`wick_candlewhisk`, expression `sheepish`, position `right`): "Burdock! You are here. Of course you are. Twelve years of mowing never done."
3. **Old Burdock** (`burdock_thistlewhistle`, expression `proud`, position `left`): "Hmph. The barrow squeaks. It always squeaks. Good soil though."
4. **Wick** (`wick_candlewhisk`, expression `delighted`, position `right`): "The mower is right where you left it, dear Burdock."

## Chapter 2: A Matter for the Council (`verdant_ch2_council`)

The Hollow's problems, in order. Junie joins, and the Greenhouse is mended. Chapter prerequisite: completed_quest `verdant_first_bloom`.

### `verdant_junie_intro_08`

| Field | Value |
| --- | --- |
| Scene ID | `verdant_junie_intro_08` |
| Group | Chapter 2: Junie joins |
| Chapter | `verdant_ch2_council` (A Matter for the Council) |
| Location | `verdant_council_hall` (The Longlog Council Hall); background asset `environment_verdant_hollow_background` |
| Characters present | Junie (`juniper_thimble`), Hortense (`hortense_mossop`) |
| Objective | Introduce Junie and the Council's habits. |
| Visual composition | The Longlog Council Hall with its huge gavel; a vole in a too-big satchel skids to a stop in front of the Magistrate. |
| Character expressions | Junie: delighted, worried; Hortense: neutral (scene list: delighted, neutral, worried) |
| Actions | `junie_skids`, `gavel_taps` |
| Player interaction | Tap to advance. Junie's quests become available. |
| Transition | `next_scene_id` is null: the scene ends. Next in chapter order: `nursery_fitch_arrives` (no `next_scene_id` link in the data; what starts that scene is listed in its own Transition row). Data references: Related scene of quest `verdant_seed_supply`; Unlocks collectible `hedge_post_stamp`. Chapter prerequisite: completed_quest `verdant_first_bloom`. |

Dialogue (verbatim from `data/stories.json`):

1. **Junie** (`juniper_thimble`, expression `delighted`, position `left`): "Prosperity! Porosity! Whatever the word is, I have goods and the Council has coin."
2. **Hortense** (`hortense_mossop`, expression `neutral`, position `right`): "The chair recognizes Juniper Thimble. Briefly."
3. **Junie** (`juniper_thimble`, expression `worried`, position `left`): "Briefly. It is always briefly. Shopkeeper, I need seeds, and I need them yesterday, which is to say, soon!"

### `nursery_fitch_arrives`

| Field | Value |
| --- | --- |
| Scene ID | `nursery_fitch_arrives` |
| Group | Chapter 2: Fitch arrives |
| Chapter | `verdant_ch2_council` (A Matter for the Council) |
| Location | `nursery_reception` (Reception); background asset `environment_nursery_neglected` |
| Characters present | Wick (`wick_candlewhisk`), Fitch (`fitch_magpiestraw`) |
| Objective | Introduce Fitch and his tab with Wick. |
| Visual composition | A glossy magpie in a checked waistcoat sets a clinking bag on the reception desk. |
| Character expressions | Fitch: delighted, neutral; Wick: sheepish, distracted (scene list: delighted, sheepish, neutral, distracted) |
| Actions | `bag_rattle`, `wink` |
| Player interaction | Tap to advance. |
| Transition | `next_scene_id` is null: the scene ends. Next in chapter order: `nursery_greenhouse_mended` (no `next_scene_id` link in the data; what starts that scene is listed in its own Transition row). |

Dialogue (verbatim from `data/stories.json`):

1. **Fitch** (`fitch_magpiestraw`, expression `delighted`, position `left`): "Friend! Fitch Magpiestraw, purveyor of the shiny and the singular."
2. **Wick** (`wick_candlewhisk`, expression `sheepish`, position `right`): "Fitch, you still owe a button from last time."
3. **Fitch** (`fitch_magpiestraw`, expression `neutral`, position `left`): "A button for a lantern. A bargain, friend."
4. **Wick** (`wick_candlewhisk`, expression `distracted`, position `right`): "A lantern..."

### `nursery_greenhouse_mended`

| Field | Value |
| --- | --- |
| Scene ID | `nursery_greenhouse_mended` |
| Group | Chapter 2: second upgrade (Greenhouse) |
| Chapter | `verdant_ch2_council` (A Matter for the Council) |
| Location | `nursery_greenhouse` (The Greenhouse); background asset `environment_nursery_neglected` |
| Characters present | Wick (`wick_candlewhisk`), Old Burdock (`burdock_thistlewhistle`) |
| Objective | Mark the greenhouse restoration. |
| Visual composition | Fresh glass catches the dusk light; hanging pots and growing beds fill the glasshouse. |
| Character expressions | Old Burdock: neutral; Wick: delighted (scene list: proud, neutral, delighted) |
| Actions | `glass_gleams` |
| Player interaction | Tap to advance. |
| Transition | `next_scene_id` is null: the scene ends. Last scene of chapter `verdant_ch2_council`. Data references: Narrative scene of upgrade `mend_the_greenhouse`. |

Dialogue (verbatim from `data/stories.json`):

1. **Old Burdock** (`burdock_thistlewhistle`, expression `neutral`, position `left`): "Glass is in. Roof is sound. Don't touch the hinges."
2. **Wick** (`wick_candlewhisk`, expression `delighted`, position `right`): "The greenhouse, dear proprietor. Thessaly's pride. Look at the light!"

## Chapter 3: The Keystone (`verdant_ch3_keystone`)

The Wayroot wakes, and an echo-bloom reveals that the gateways are a plant and points toward Cloudmere. Chapter prerequisite: completed_quest `verdant_dawn_patrol`.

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
