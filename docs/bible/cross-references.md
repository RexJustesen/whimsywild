# Cross-References

**Status: APPROVED canon (director, 2026-12-15); generated from data/ on 2026-12-15.**

Lookup tables built from `data/`. IDs are exact. Where the data has no entry the cell says so; nothing here adds content. Related: [chapters.md](chapters.md), [scenes-opening.md](scenes-opening.md), [scenes-milestones.md](scenes-milestones.md), [continuity-notes.md](continuity-notes.md).

## 1. Character to quests and orders

Every quest in `quests.json` (by `character_id`) and every order in `orders.json` (by `requester_character_id`) is listed on the matching character in `characters.json` (checked when this file was generated). Characters not listed below have no quests or orders in the current data (planned dimensions have none yet).

| Character | Home | Introduced in | Quests | Orders |
| --- | --- | --- | --- | --- |
| [Wick](characters/wick_candlewhisk.md) (`wick_candlewhisk`) | `verdant_hollow` | `nursery_arrival_02` | `verdant_first_bloom` (The First Bloom) | none |
| [Thessaly](characters/thessaly_bramblecote.md) (`thessaly_bramblecote`) | `nursery` | `nursery_opening_01` | none | none |
| [Hortense](characters/hortense_mossop.md) (`hortense_mossop`) | `verdant_hollow` | `nursery_first_visitor_03` | `verdant_dawn_patrol` (Dawn Patrol)<br>`verdant_finale` (The Gate Opens) | `moonflower_first_request`<br>`moonflower_second_request`<br>`moonflower_third_request` |
| [Junie](characters/juniper_thimble.md) (`juniper_thimble`) | `verdant_hollow` | `verdant_junie_intro_08` | `verdant_seed_supply` (Seeds, Seeds, Seeds)<br>`verdant_sprout_sorting` (Sprout Sorting)<br>`verdant_bloom_bouquet` (A Bouquet for the Hall) | none |
| [Old Burdock](characters/burdock_thistlewhistle.md) (`burdock_thistlewhistle`) | `nursery` | `nursery_upgrade_01` | none | none |
| [Dr. Ione](characters/ione_quillfern.md) (`ione_quillfern`) | `nursery` | `nursery_loft_opens` | none | none |
| [Fitch](characters/fitch_magpiestraw.md) (`fitch_magpiestraw`) | `nursery` | `nursery_fitch_arrives` | none | none |
| [Captain Zephyra](characters/zephyra_gale_pettibone.md) (`zephyra_gale_pettibone`) | `cloudmere_isles` | `cloudmere_finale` | none | none |
| [Cumulus](characters/cumulus_woolsworth.md) (`cumulus_woolsworth`) | `cloudmere_isles` | `cloudmere_finale` (first appearance; no `introduction_scene_id`) | none | none |
| [Auntie Nerine](characters/nerine_pearlbury.md) (`nerine_pearlbury`) | `luminara_deep` | `luminara_finale` | none | none |
| [Finn](characters/finnegan_gleam.md) (`finnegan_gleam`) | `luminara_deep` | `luminara_finale` (first appearance; no `introduction_scene_id`) | none | none |
| [Tilly](characters/ottilie_cinderbrook.md) (`ottilie_cinderbrook`) | `emberwild` | `emberwild_finale` | none | none |
| [Brannoch](characters/brannoch_embersong.md) (`brannoch_embersong`) | `emberwild` | `emberwild_finale` (first appearance; no `introduction_scene_id`) | none | none |
| [Professor Opaline](characters/opaline_facet.md) (`opaline_facet`) | `shimmering_expanse` | `shimmering_finale` | none | none |
| [The Twain](characters/mirabel_and_mirabelle_twain.md) (`mirabel_and_mirabelle_twain`) | `shimmering_expanse` | `shimmering_finale` (first appearance; no `introduction_scene_id`) | none | none |
| [Vesper](characters/vesper_almanac.md) (`vesper_almanac`) | `starfall_gardens` | `starfall_finale` | none | none |
| [The Night Visitor](characters/night_visitor.md) (`night_visitor`) | `starfall_gardens` | `starfall_finale` (first appearance; no `introduction_scene_id`) | none | none |

### Quests

| Quest | Giver | Objectives | Prerequisites | Reward (placeholder) | Related orders | Related scenes |
| --- | --- | --- | --- | --- | --- | --- |
| `verdant_first_bloom` (The First Bloom) | [Wick](characters/wick_candlewhisk.md) | fulfill_order `moonflower_first_request` x1 | none | 4 bronze_marks | `moonflower_first_request` | `nursery_order_06` |
| `verdant_seed_supply` (Seeds, Seeds, Seeds) | [Junie](characters/juniper_thimble.md) | produce_item `moonflower_seed` x10 | Complete quest `verdant_first_bloom` (The First Bloom) | 3 bronze_marks | none | `verdant_junie_intro_08` |
| `verdant_sprout_sorting` (Sprout Sorting) | [Junie](characters/juniper_thimble.md) | merge_to_item `moonflower_sprout` x5 | Complete quest `verdant_first_bloom` (The First Bloom) | 3 bronze_marks | none | none |
| `verdant_dawn_patrol` (Dawn Patrol) | [Hortense](characters/hortense_mossop.md) | merge_to_item `moonflower_bloom` x3 | Complete quest `verdant_first_bloom` (The First Bloom) | 4 silver_marks | none | none |
| `verdant_bloom_bouquet` (A Bouquet for the Hall) | [Junie](characters/juniper_thimble.md) | merge_to_item `moonflower_bloom` x6 | Complete quest `verdant_dawn_patrol` (Dawn Patrol) | 3 silver_marks | none | none |
| `verdant_finale` (The Gate Opens) | [Hortense](characters/hortense_mossop.md) | fulfill_order `moonflower_third_request` x1 | Complete quest `verdant_dawn_patrol` (Dawn Patrol) | 2 gold_marks | `moonflower_third_request` | `verdant_finale` |

### Orders

| Order | Requester | Dimension | Required items | Reward (placeholder) | Replacement order | Delivery |
| --- | --- | --- | --- | --- | --- | --- |
| `moonflower_first_request` | [Hortense](characters/hortense_mossop.md) | `verdant_hollow` | 1 x `moonflower_bloom` | 4 bronze_marks | `moonflower_second_request` | `dimension_board` |
| `moonflower_second_request` | [Hortense](characters/hortense_mossop.md) | `verdant_hollow` | 2 x `moonflower_sprout`, 1 x `moonflower_bloom` | 3 silver_marks | `moonflower_third_request` | `dimension_board` |
| `moonflower_third_request` | [Hortense](characters/hortense_mossop.md) | `verdant_hollow` | 3 x `moonflower_bloom` | 1 gold_marks | none | `dimension_board` |

## 2. Plant and family to generator and merge chain

| Family | Native dimension | Category / rarity | Generator (output) | Merge chain | Chain tiers (item ID: display name) | Status |
| --- | --- | --- | --- | --- | --- | --- |
| Moonflower (`moonflower`) | `verdant_hollow` | flower / common | `moonflower_generator` (Moonflower Generator; output `moonflower_seed`) | `moonflower_chain` | 1. `moonflower_seed`: Moonflower Seed<br>2. `moonflower_sprout`: Potted Moonflower Sprout<br>3. `moonflower_bloom`: Moonflower Bloom | Playable data |
| Lanternshroom (`lanternshroom`) | `verdant_hollow` | mushroom / common | `lanternshroom_generator` (Toadstool Ring; output `lanternshroom_spore`) | `lanternshroom_chain` | 1. `lanternshroom_spore`: Lanternshroom Spore<br>2. `lanternshroom_pinhead`: Lanternshroom Pinhead<br>3. `lanternshroom_button`: Lanternshroom Button<br>4. `lanternshroom_cap`: Lanternshroom Cap<br>5. `lanternshroom_great_lantern`: Great Lantern | Playable data |
| Whistlevine (`whistlevine`) | `verdant_hollow` | vine / uncommon | `whistlevine_generator` (Hedge Spool; output `whistlevine_tendril`) | `whistlevine_chain` | 1. `whistlevine_tendril`: Whistlevine Tendril<br>2. `whistlevine_loop`: Whistlevine Loop<br>3. `whistlevine_trellis`: Whistlevine Trellis<br>4. `whistlevine_garland`: Whistlevine Garland | Playable data |
| Kiteflower (`kiteflower`) | `cloudmere_isles` | flower / common | none yet | none yet | not yet authored | Planned (family record only) |
| Pearlbloom (`pearlbloom`) | `luminara_deep` | aquatic / common | none yet | none yet | not yet authored | Planned (family record only) |
| Cindermaple (`cindermaple`) | `emberwild` | tree / common | none yet | none yet | not yet authored | Planned (family record only) |
| Geodebloom (`geodebloom`) | `shimmering_expanse` | crystal / uncommon | none yet | none yet | not yet authored | Planned (family record only) |
| Constellflower (`constellflower`) | `starfall_gardens` | celestial / rare | none yet | none yet | not yet authored | Planned (family record only) |

Species records exist for the three Verdant Hollow families only (`data/botanicals/verdant_hollow.json`): `verdant_moonflower`, `verdant_lanternshroom`, `verdant_whistlevine`. See [BOTANICAL_ENCYCLOPEDIA.md](../BOTANICAL_ENCYCLOPEDIA.md). Flora that is a collectible without a merge chain is marked `collectible-only` there; the two rare variants (`dawn_moonflower`, `starlit_moonflower`) are the current examples.

### Growth-stage asset IDs

| Family | `growth_stage_ids` in data | Asset lifecycle (`data/assets.json`) |
| --- | --- | --- |
| Moonflower | `botanical_moonflower_seed` | integrated, approved 2026-12-14 |
| Moonflower | `botanical_moonflower_sprout` | integrated, approved 2026-12-14 |
| Moonflower | `botanical_moonflower_bloom` | integrated, approved 2026-12-14 |
| Lanternshroom | `botanical_lanternshroom_spore` | approved (not yet integrated), 2026-12-15 |
| Lanternshroom | `botanical_lanternshroom_pinhead` | approved (not yet integrated), 2026-12-15 |
| Lanternshroom | `botanical_lanternshroom_button` | approved (not yet integrated), 2026-12-15 |
| Lanternshroom | `botanical_lanternshroom_cap` | approved (not yet integrated), 2026-12-15 |
| Lanternshroom | `botanical_lanternshroom_great_lantern` | approved (not yet integrated), 2026-12-15 |
| Whistlevine | none in data | no stage assets registered |

## 3. Dimension to chapter and scene

| Dimension | Status | Chapters | Scenes (in order) | Characters | Unlock prerequisites |
| --- | --- | --- | --- | --- | --- |
| Verdant Hollow (`verdant_hollow`) | canonical | `verdant_ch1_last_open_door` (The Last Open Door)<br>`verdant_ch2_council` (A Matter for the Council)<br>`verdant_ch3_keystone` (The Keystone) | `nursery_opening_01`<br>`nursery_arrival_02`<br>`nursery_first_visitor_03`<br>`nursery_first_journey_04`<br>`nursery_first_discovery_05`<br>`nursery_order_06`<br>`nursery_upgrade_01`<br>`verdant_junie_intro_08`<br>`nursery_fitch_arrives`<br>`nursery_greenhouse_mended`<br>`nursery_wayroot_wakes`<br>`nursery_loft_opens`<br>`verdant_finale` | [Wick](characters/wick_candlewhisk.md), [Hortense](characters/hortense_mossop.md), [Junie](characters/juniper_thimble.md) | none (open from first launch) |
| Cloudmere Isles (`cloudmere_isles`) | planned | `cloudmere_ch1_windward` (Windward (placeholder)) | `cloudmere_finale` | [Captain Zephyra](characters/zephyra_gale_pettibone.md), [Cumulus](characters/cumulus_woolsworth.md) | Install upgrade `wake_the_wayroot_heart`; Complete scene `verdant_finale` |
| Luminara Deep (`luminara_deep`) | planned | `luminara_ch1_descent` (Descent (placeholder)) | `luminara_finale` | [Auntie Nerine](characters/nerine_pearlbury.md), [Finn](characters/finnegan_gleam.md) | Install upgrade `grow_the_second_gate`; Complete scene `cloudmere_finale` |
| Emberwild (`emberwild`) | planned | `emberwild_ch1_warm_welcome` (Warm Welcome (placeholder)) | `emberwild_finale` | [Tilly](characters/ottilie_cinderbrook.md), [Brannoch](characters/brannoch_embersong.md) | Install upgrade `grow_the_second_gate`; Complete scene `cloudmere_finale` |
| Shimmering Expanse (`shimmering_expanse`) | planned | `shimmering_ch1_glass_plain` (The Glass Plain (placeholder)) | `shimmering_finale` | [Professor Opaline](characters/opaline_facet.md), [The Twain](characters/mirabel_and_mirabelle_twain.md) | Install upgrade `raise_the_conservatory`; Complete scene `luminara_finale`; Complete scene `emberwild_finale` |
| Starfall Gardens (`starfall_gardens`) | planned | `starfall_ch1_first_seed` (The First Seed (placeholder)) | `starfall_finale` | [Vesper](characters/vesper_almanac.md), [The Night Visitor](characters/night_visitor.md) | Install upgrade `bloom_the_wayroot`; Complete scene `shimmering_finale` |

Note: `verdant_finale` is both a quest ID and a scene ID (different record kinds). The Nursery hub (`nursery`) is not a dimension; its scenes (`nursery_*`) belong to Verdant Hollow chapters in the data. Scenes by chapter are in [chapters.md](chapters.md).

### Nursery upgrades to scenes and unlocks

| Upgrade | Cost (placeholder) | Prerequisites | Narrative scene | Unlock effects |
| --- | --- | --- | --- | --- |
| `clear_the_courtyard` (Clear the Courtyard) | 4 bronze_marks | Complete scene `nursery_order_06` | `nursery_upgrade_01` | advance_stage `1`, reveal_character `burdock_thistlewhistle` |
| `mend_the_greenhouse` (Mend the Greenhouse) | 6 bronze_marks | Install upgrade `clear_the_courtyard` | `nursery_greenhouse_mended` | advance_stage `2` |
| `wake_the_wayroot_heart` (Wake the Wayroot Heart) | 3 silver_marks | Install upgrade `mend_the_greenhouse`; Complete quest `verdant_first_bloom` (The First Bloom) | `nursery_wayroot_wakes` | advance_stage `3`, unlock_gateway `cloudmere_isles` |
| `open_the_research_loft` (Open the Research Loft) | 4 silver_marks | Install upgrade `wake_the_wayroot_heart` | `nursery_loft_opens` | advance_stage `4`, reveal_character `ione_quillfern` |
| `grow_the_second_gate` (Grow the Second Gate) | 6 silver_marks, 1 gold_marks | Install upgrade `open_the_research_loft`; Complete scene `cloudmere_finale` | none in data | unlock_gateway `luminara_deep`, unlock_gateway `emberwild` |
| `raise_the_conservatory` (Raise the Conservatory) | 3 gold_marks | Install upgrade `grow_the_second_gate`; Complete scene `luminara_finale`; Complete scene `emberwild_finale` | none in data | advance_stage `5`, unlock_gateway `shimmering_expanse` |
| `bloom_the_wayroot` (Bloom the Wayroot) | 5 gold_marks | Install upgrade `raise_the_conservatory`; Complete scene `shimmering_finale` | none in data | advance_stage `6`, unlock_gateway `starfall_gardens` |

## 4. Collectible to unlock condition

| Collectible | Display name | Dimension | Category / rarity | Unlock condition |
| --- | --- | --- | --- | --- |
| `longlog_gavel` | The Longlog Gavel | `verdant_hollow` | keepsake / common | Complete quest `verdant_first_bloom` (The First Bloom) |
| `junies_lucky_thimble` | Junie's Lucky Thimble | `verdant_hollow` | keepsake / common | Complete quest `verdant_seed_supply` (Seeds, Seeds, Seeds) |
| `firefly_jar` | Firefly Jar | `verdant_hollow` | keepsake / uncommon | Complete quest `verdant_sprout_sorting` (Sprout Sorting) |
| `hedge_post_stamp` | Hedge Post Stamp | `verdant_hollow` | keepsake / common | Complete scene `verdant_junie_intro_08` |
| `dawn_moonflower` | Dawn Moonflower | `verdant_hollow` | rare_variant / rare | Complete quest `verdant_dawn_patrol` (Dawn Patrol) |
| `starlit_moonflower` | Starlit Moonflower | `verdant_hollow` | rare_variant / legendary | Complete quest `verdant_finale` (The Gate Opens) |

Collectibles exist for Verdant Hollow only. Collectibles proposed for the planned dimensions in the dimension documents are not in the data yet.
