# Botanical Encyclopedia

**Status: APPROVED canon (director, 2026-12-15); generated from data/ on 2026-12-15.**

The per-species entry template for every plant in Whimsywild, followed by complete entries for the three Verdant Hollow families. Entries are rendered from [`data/botanical_families.json`](../data/botanical_families.json), [`data/botanicals/verdant_hollow.json`](../data/botanicals/verdant_hollow.json), `data/generators.json`, `data/moonflower_items.json`, `data/collectibles.json` and `data/assets.json`, which are authoritative. Context: [differentiation.md](bible/differentiation.md) (silhouette matrix), [verdant_hollow.md](bible/dimensions/verdant_hollow.md), [cross-references.md](bible/cross-references.md), [ART_BIBLE.md](ART_BIBLE.md).

## Template

### Required fields

`BotanicalFamily` (data-model fields; "Data" says whether `data/` carries the field today):

| Field | Meaning | Data |
| --- | --- | --- |
| `id` | Stable snake_case family ID | yes |
| `display_name` | Player-facing name | yes |
| `native_dimension_id` | Dimension the family belongs to | yes |
| `category` | flower, mushroom, vine, aquatic, tree, crystal, celestial | yes |
| `rarity` | `common`, `uncommon`, `rare`, `legendary` | yes |
| `description` | One-sentence description | yes |
| `silhouette` | Distinct silhouette (no recolors across families) | yes |
| `primary_colors` | Dominant colors | not yet authored |
| `seed_asset_id` | Asset ID of the first-tier sprite | not yet authored (growth_stage_ids carry it) |
| `growth_stage_ids` | Ordered stage asset IDs | yes for Moonflower and Lanternshroom; none for Whistlevine |
| `merge_chain_ids` | Merge chains of the family | yes for the three Verdant families; none for planned families |
| `environment_requirements` | Where it grows | not authored at family level (species level has it) |
| `generator_ids` | Generators that hand out the first tier | yes for the three Verdant families |
| `character_ids` | Characters tied to the family | yes for the three Verdant families |
| `visitor_relevance` | Why visitors ask for it | yes |
| `collection_entry` | Encyclopedia text | yes |

`BotanicalSpecies`:

| Field | Meaning | Data |
| --- | --- | --- |
| `id` | Species ID, `<dimension>_<plant>` | yes |
| `display_name` | Player-facing name | yes |
| `family_id` | Parent family | yes |
| `native_dimension_id` | Native dimension | yes |
| `rarity` | Rarity enum | yes |
| `description` | Short description | yes |
| `visual_identity` | How the plant is drawn | yes |
| `primary_colors` | Dominant colors | not yet authored |
| `silhouette` | Silhouette | yes |
| `seed_description` | Description of the first-tier item | yes |
| `growth_stage_ids` | Ordered stage asset IDs | Moonflower, Lanternshroom only |
| `bloom_description` | Description of the final-tier item | yes |
| `special_characteristics` | Short list of traits | yes |
| `environment_requirements` | Growing conditions | yes |
| `generator_id` | Generator (resolved via the family when absent) | not on species records |
| `merge_chain_id` | Merge chain (resolved via the family when absent) | not on species records |
| `character_ids` | Tied characters | yes |
| `order_ids` | Orders that request it | Moonflower only |
| `quest_ids` | Quests that involve it | Moonflower only |
| `collection_entry` | Encyclopedia text | yes |
| `discovery_asset_ids` | Discovery art | not yet authored |

### Entry template (copy for each new species)

````markdown
## <Display name> (`<species_id>`)

- Family / chain: `<family_id>` / `<merge_chain_id>` or **collectible-only**
- collectible-only: yes | no   <!-- yes when the flora has no merge chain (FR-018) -->
- Merge chain: <tier 1 item> > <tier 2 item> > ... | none
- Generator: `<generator_id>` (<display name>) | none

| Field | Value |
| --- | --- |
| (every BotanicalFamily and BotanicalSpecies field above) | |

### 2D production interpretation
- Silhouette note: <one clear focal shape; must differ from every other family>
- Mobile size: <registered sprite size>; check at 96 px, in grayscale, on light and dark backgrounds
- Rendering: matte gouache, plum outline (#493244), light from upper left, transparent PNG
- Stage sprites: <asset IDs and lifecycle>
````

### Rules

- **Merge-chain flora** has a `merge_chain_id`, a generator and ordered stage IDs. **`collectible-only` flora** (a rare variant, keepsake plant or display specimen) has no merge chain and no generator; it is obtained through the unlock condition in `data/collectibles.json` and appears only in the collection. Prose-only mentions of a plant are neither.
- Silhouettes must differ between families; do not create recolors (see [differentiation.md](bible/differentiation.md)).
- Source sprites are 192 x 192 px transparent PNGs; every stage must read at 96 px.
- Palette values are working swatches; the exact final palette is not locked.

## Verdant Hollow families

### Moonflower (`verdant_moonflower`)

- collectible-only: **no** (has merge chain `moonflower_chain`)
- Merge chain: `moonflower_seed` > `moonflower_sprout` > `moonflower_bloom`
- Generator: `moonflower_generator` (Moonflower Generator); output `moonflower_seed`; activation cost 0, cooldown 0 s

| Field | Family `moonflower` | Species `verdant_moonflower` |
| --- | --- | --- |
| display_name | Moonflower | Moonflower |
| native_dimension_id | `verdant_hollow` | `verdant_hollow` |
| category / rarity | flower / common | rarity common |
| description | A trumpet-shaped night flower that records the sounds it hears and plays them back at dusk. | A trumpet-shaped night flower. |
| visual_identity | not on family record | Cream trumpet petals with a honey-gold centre in a terracotta pot. |
| silhouette | Potted trumpet flower | Potted trumpet flower |
| primary_colors | not yet authored | not yet authored |
| seed_description / seed_asset_id | first growth stage: `botanical_moonflower_seed` | A glowing honey-gold seed with a crescent. |
| bloom_description | not on family record | A cream-and-gold moonflower with berry-rose accents. |
| special_characteristics | not on family record | records sound, opens at dusk |
| environment_requirements | not authored at family level | Moonlight and a quiet evening. |
| growth_stage_ids | `botanical_moonflower_seed`, `botanical_moonflower_sprout`, `botanical_moonflower_bloom` | `botanical_moonflower_seed`, `botanical_moonflower_sprout`, `botanical_moonflower_bloom` |
| merge_chain_ids / merge_chain_id | `moonflower_chain` | via family: `moonflower_chain` |
| generator_ids / generator_id | `moonflower_generator` | via family: `moonflower_generator` |
| character_ids | `hortense_mossop`, `wick_candlewhisk` | `hortense_mossop`, `wick_candlewhisk` |
| order_ids | not on family record | `moonflower_first_request`, `moonflower_second_request`, `moonflower_third_request` |
| quest_ids | not on family record | `verdant_first_bloom`, `verdant_dawn_patrol`, `verdant_finale` |
| visitor_relevance | Hortense's Council centerpiece orders. | not on species record |
| collection_entry | Moonflowers remember sound. If you listen closely at dusk, they hum back whatever they heard last. | Moonflowers remember sound. If you listen closely at dusk, they hum back whatever they heard last. |
| discovery_asset_ids | not yet authored | not yet authored |

Chain tiers:

| Tier | Item ID | Display name |
| --- | --- | --- |
| 1 | `moonflower_seed` | Moonflower Seed |
| 2 | `moonflower_sprout` | Potted Moonflower Sprout |
| 3 | `moonflower_bloom` | Moonflower Bloom |

2D production interpretation:

- Silhouette note: Potted trumpet flower. One clear focal shape; it must not read as another family at thumbnail size.
- Mobile size: sprites are 192 x 192 px transparent PNG; check at 96 px.
- Stage sprites (approved prototype art; must not be replaced without approval): `botanical_moonflower_seed` (integrated, approved 2026-12-14, `res://assets/sprites/items/moonflower_seed.png`); `botanical_moonflower_sprout` (integrated, approved 2026-12-14, `res://assets/sprites/items/moonflower_sprout.png`); `botanical_moonflower_bloom` (integrated, approved 2026-12-14, `res://assets/sprites/items/moonflower_bloom.png`).
- Limitation recorded in the data: prototype sprites; rights review pending (T131).

### Lanternshroom (`verdant_lanternshroom`)

- collectible-only: **no** (has merge chain `lanternshroom_chain`)
- Merge chain: `lanternshroom_spore` > `lanternshroom_pinhead` > `lanternshroom_button` > `lanternshroom_cap` > `lanternshroom_great_lantern`
- Generator: `lanternshroom_generator` (Toadstool Ring); output `lanternshroom_spore`; activation cost 0, cooldown 0 s

| Field | Family `lanternshroom` | Species `verdant_lanternshroom` |
| --- | --- | --- |
| display_name | Lanternshroom | Lanternshroom |
| native_dimension_id | `verdant_hollow` | `verdant_hollow` |
| category / rarity | mushroom / common | rarity common |
| description | A squat, glowing mushroom that lights Hollow paths from underneath. | A squat glowing mushroom. |
| visual_identity | not on family record | Warm amber dome cap with soft glowing gills. |
| silhouette | Squat dome cap on a short stem | Squat dome cap on a short stem |
| primary_colors | not yet authored | not yet authored |
| seed_description / seed_asset_id | first growth stage: `botanical_lanternshroom_spore` | A tiny glowing honey-gold spore speck in a crescent puff. |
| bloom_description | not on family record | A great glowing dome lantern with a ring on its stem. |
| special_characteristics | not on family record | glows from underneath |
| environment_requirements | not authored at family level | Damp shade. |
| growth_stage_ids | `botanical_lanternshroom_spore`, `botanical_lanternshroom_pinhead`, `botanical_lanternshroom_button`, `botanical_lanternshroom_cap`, `botanical_lanternshroom_great_lantern` | `botanical_lanternshroom_spore`, `botanical_lanternshroom_pinhead`, `botanical_lanternshroom_button`, `botanical_lanternshroom_cap`, `botanical_lanternshroom_great_lantern` |
| merge_chain_ids / merge_chain_id | `lanternshroom_chain` | via family: `lanternshroom_chain` |
| generator_ids / generator_id | `lanternshroom_generator` | via family: `lanternshroom_generator` |
| character_ids | `juniper_thimble` | `juniper_thimble` |
| order_ids | not on family record | none in data |
| quest_ids | not on family record | none in data |
| visitor_relevance | Junie wants very bright mushrooms. | not on species record |
| collection_entry | The warm glow is real: stand a lanternshroom in a dark room and you can read by it. | The warm glow is real: stand a lanternshroom in a dark room and you can read by it. |
| discovery_asset_ids | not yet authored | not yet authored |

Chain tiers:

| Tier | Item ID | Display name |
| --- | --- | --- |
| 1 | `lanternshroom_spore` | Lanternshroom Spore |
| 2 | `lanternshroom_pinhead` | Lanternshroom Pinhead |
| 3 | `lanternshroom_button` | Lanternshroom Button |
| 4 | `lanternshroom_cap` | Lanternshroom Cap |
| 5 | `lanternshroom_great_lantern` | Great Lantern |

2D production interpretation:

- Silhouette note: Squat dome cap on a short stem. One clear focal shape; it must not read as another family at thumbnail size.
- Mobile size: sprites are 192 x 192 px transparent PNG; check at 96 px.
- Approved sprite stages (lifecycle `approved`, 2026-12-15, batch `016-master-art-direction`):

| Tier | Asset ID | Canonical path | Lifecycle | Limitation |
| --- | --- | --- | --- | --- |
| 1 | `botanical_lanternshroom_spore` | `res://assets/sprites/botanicals/lanternshroom/lanternshroom_spore.png` | approved 2026-12-15 (lifecycle `approved`, not yet `integrated`) | Programmatic cutout; relative tier scale not preserved |
| 2 | `botanical_lanternshroom_pinhead` | `res://assets/sprites/botanicals/lanternshroom/lanternshroom_pinhead.png` | approved 2026-12-15 (lifecycle `approved`, not yet `integrated`) | Programmatic cutout; relative tier scale not preserved |
| 3 | `botanical_lanternshroom_button` | `res://assets/sprites/botanicals/lanternshroom/lanternshroom_button.png` | approved 2026-12-15 (lifecycle `approved`, not yet `integrated`) | Programmatic cutout; relative tier scale not preserved |
| 4 | `botanical_lanternshroom_cap` | `res://assets/sprites/botanicals/lanternshroom/lanternshroom_cap.png` | approved 2026-12-15 (lifecycle `approved`, not yet `integrated`) | Programmatic cutout; relative tier scale not preserved |
| 5 | `botanical_lanternshroom_great_lantern` | `res://assets/sprites/botanicals/lanternshroom/lanternshroom_great_lantern.png` | approved 2026-12-15 (lifecycle `approved`, not yet `integrated`) | Programmatic cutout; relative tier scale not preserved |

- License status of all five: `unreviewed`. Rendering: the approved Lanternshroom sheet was split into stages; the relative tier scale is not preserved, so do not infer size progression from the stage files.

### Whistlevine (`verdant_whistlevine`)

- collectible-only: **no** (has merge chain `whistlevine_chain`)
- Merge chain: `whistlevine_tendril` > `whistlevine_loop` > `whistlevine_trellis` > `whistlevine_garland`
- Generator: `whistlevine_generator` (Hedge Spool); output `whistlevine_tendril`; activation cost 0, cooldown 0 s

| Field | Family `whistlevine` | Species `verdant_whistlevine` |
| --- | --- | --- |
| display_name | Whistlevine | Whistlevine |
| native_dimension_id | `verdant_hollow` | `verdant_hollow` |
| category / rarity | vine / uncommon | rarity uncommon |
| description | A spiralling vine that hums when the wind passes through its loops. | A spiralling humming vine. |
| visual_identity | not on family record | Sage-green spiral with pale loops. |
| silhouette | Spiral coil unwinding into a hanging garland | Spiral coil unwinding into a hanging garland |
| primary_colors | not yet authored | not yet authored |
| seed_description / seed_asset_id | not on family record | A curled tendril. |
| bloom_description | not on family record | A hanging garland of looped vine. |
| special_characteristics | not on family record | hums in wind |
| environment_requirements | not authored at family level | A breeze and a trellis. |
| growth_stage_ids | none in data | none in data |
| merge_chain_ids / merge_chain_id | `whistlevine_chain` | via family: `whistlevine_chain` |
| generator_ids / generator_id | `whistlevine_generator` | via family: `whistlevine_generator` |
| character_ids | `juniper_thimble` | `juniper_thimble` |
| order_ids | not on family record | none in data |
| quest_ids | not on family record | none in data |
| visitor_relevance | Junie ties her parcels with it. | not on species record |
| collection_entry | Every whistlevine hums a slightly different note; the Council keeps a choir of them on the Hall roof. | Every whistlevine hums a slightly different note. |
| discovery_asset_ids | not yet authored | not yet authored |

Chain tiers:

| Tier | Item ID | Display name |
| --- | --- | --- |
| 1 | `whistlevine_tendril` | Whistlevine Tendril |
| 2 | `whistlevine_loop` | Whistlevine Loop |
| 3 | `whistlevine_trellis` | Whistlevine Trellis |
| 4 | `whistlevine_garland` | Whistlevine Garland |

2D production interpretation:

- Silhouette note: Spiral coil unwinding into a hanging garland. One clear focal shape; it must not read as another family at thumbnail size.
- Mobile size: not registered (no stage assets yet); target the same 192 x 192 px transparent PNG and the 96 px check.
- Stage sprites: none registered in `data/assets.json`; art follows the pending-approval gate. `growth_stage_ids` is absent from the Whistlevine family and species records.

## Collectible-only flora

Rare variants with no merge chain and no generator. Marker: `collectible-only: yes`. Records come from `data/collectibles.json`; there is no species record for them.

| Variant ID | collectible-only | Display name | Category / rarity | Description | Collection page | Unlock condition |
| --- | --- | --- | --- | --- | --- | --- |
| `dawn_moonflower` | yes | Dawn Moonflower | rare_variant / rare | A pink-and-gold moonflower that only opens at dawn. | `verdant_hollow` | completed_quest `verdant_dawn_patrol` (Dawn Patrol) |
| `starlit_moonflower` | yes | Starlit Moonflower | rare_variant / legendary | A deep-blue bloom with silver speckles. | `verdant_hollow` | completed_quest `verdant_finale` (The Gate Opens) |

Both are Moonflower variants by name and description. The data records no silhouette or art for them; no variant asset is registered yet.

## Planned families

Family records only: no species records, merge chains, generators or stage assets in the data yet (`collection_entry` reads "Planned for ..."). Proposed chains and generators are in the dimension documents and are not data.

| Family | Native dimension | Silhouette | Category / rarity | Description | Visitor relevance | collectible-only |
| --- | --- | --- | --- | --- | --- | --- |
| Kiteflower (`kiteflower`) | Cloudmere Isles (`cloudmere_isles`, [doc](bible/dimensions/cloudmere_isles.md)) | Diamond fan on radiating strings | flower / common | A flower whose petals are tiny kites on strings. | Captain Zephyra flies kiteflower flags. | no (chain planned, not yet authored) |
| Pearlbloom (`pearlbloom`) | Luminara Deep (`luminara_deep`, [doc](bible/dimensions/luminara_deep.md)) | Fringed round cup with a bright center | aquatic / common | A fringed sea flower that grows a glowing pearl. | Auntie Nerine's brooches. | no (chain planned, not yet authored) |
| Cindermaple (`cindermaple`) | Emberwild (`emberwild`, [doc](bible/dimensions/emberwild.md)) | Round glowing lollipop crown | tree / common | A tree whose leaves glow red-gold all year. | Tilly's smoker boxes. | no (chain planned, not yet authored) |
| Geodebloom (`geodebloom`) | Shimmering Expanse (`shimmering_expanse`, [doc](bible/dimensions/shimmering_expanse.md)) | Angular faceted rosette | crystal / uncommon | A crystal flower that grows from a split geode. | Professor Opaline's lectures. | no (chain planned, not yet authored) |
| Constellflower (`constellflower`) | Starfall Gardens (`starfall_gardens`, [doc](bible/dimensions/starfall_gardens.md)) | Linked-petal star chart | celestial / rare | A flower whose petals are linked by lines of light like a star chart. | Vesper marks the date with it. | no (chain planned, not yet authored) |
