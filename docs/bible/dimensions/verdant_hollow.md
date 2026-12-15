# Verdant Hollow

**Status: APPROVED canon (director, 2026-12-15).** The first playable dimension. It teaches the game and hosts the existing, approved Moonflower content.

| | |
| --- | --- |
| ID | `verdant_hollow` |
| One-line identity | A cozy woodland village built inside enormous fallen trees, lit by lantern mushrooms and fireflies, run entirely by committee |
| Gameplay personality | Gentle and teaching: the standard board plus one friendly twist (fireflies) |
| Unlock | None. Open from the first launch |

## World history

Three hundred years ago the Great Oaks fell in one slow, polite storm, and the woodland folk moved into the hollows rather than argue about it. They founded the **Longlog Council** and have been meeting ever since. The only Waygate that never fully closed is here, because moonflowers grow beside it and the Wayroot likes them.

## Environment and atmosphere

- **Setting:** a valley of mossy fallen trunks ("longlogs") fitted with round doors, kettle chimneys, hedge arches, and root bridges. Lantern mushrooms light the paths; fireflies drift overhead.
- **Climate:** a permanent soft late-spring evening; light rain that never soaks anything important.
- **Atmosphere:** warm, quiet, a little fussy. Everything smells of tea and bark.

## Palette (proposal)

| Role | Hex |
| --- | --- |
| Moss sage (ground, foliage) | `#82956C` |
| Bark umber (logs, doors) | `#7A5A44` |
| Lantern amber (light) | `#E9BA5C` |
| Dusk plum-blue (sky, shadow) | `#493244` |
| Moonflower cream (flowers, paper) | `#FFF3DD` |
| Moonflower honey (accents) | `#E9BA5C` |

All values come from the working palette in `docs/ART_BIBLE.md`, so Verdant Hollow reads as the home palette. Other dimensions push away from it.

## Architecture

Round doors in logs, kettle-spout chimneys, hedge archways, hanging lanterns, root-and-plank bridges, a **Longlog Council Hall** with a very large gavel.

## Inhabitants

Tortoises, voles, hedgehogs, mouse-folk, and lantern moths. Polite, procedural, and snack-loving.

## Characters

| Character | Species | Role |
| --- | --- | --- |
| Magistrate Hortense Mossop (`hortense_mossop`) | Tortoise with a garden on her shell | Recurring visitor; first order |
| Juniper "Junie" Thimble (`juniper_thimble`) | Vole forager | Recurring visitor; fast-talking helper |
| Wick (`wick_candlewhisk`) | Lantern moth | Companion; originally from here |

Full records are in `data/characters.json`.

## Customs and humor

- Every decision needs a motion and a second. ("Seconded!" is a greeting.)
- Tea is mandatory and the order of cups is politics.
- Junie mispronounces every long word on purpose and has never been corrected.
- Running joke: the Council has a standing agenda item, "Item 1: the matter of item 1."

## Botanical collection (all native here)

| Family | Category | ID prefix | Chain (tiers) | Silhouette | Generator |
| --- | --- | --- | --- | --- | --- |
| **Moonflower** (existing, approved) | Flower | `moonflower_` | Seed, Sprout, Bloom (3) | Potted trumpet flower | Crescent Dispenser (`moonflower_generator`) |
| **Lanternshroom** | Mushroom | `lanternshroom_` | Spore, Pinhead, Button, Cap, Great Lantern (5) | Squat glowing cap on a short stem | Toadstool Ring (`lanternshroom_generator`) |
| **Whistlevine** | Vine | `whistlevine_` | Tendril, Loop, Trellis, Garland (4) | A spiral coil that unwinds into a hanging garland | Hedge Spool (`whistlevine_generator`) |

Each family has a unique silhouette (trumpet, dome, spiral) and a unique idea, not a recolor. Moonflower tiers are the approved prototype art and must not be replaced without approval.

### Rare variants (collectibles, not chain items)

| Variant ID | Description |
| --- | --- |
| `dawn_moonflower` | A pink-and-gold moonflower that only opens at dawn; found by finishing the Dawn Patrol quest |
| `starlit_moonflower` | A deep-blue bloom with silver speckles; a late-game reward |

## Seeds and resources

Exclusive to Verdant Hollow: moonflower seeds, lanternshroom spores, whistlevine tendrils, and **lantern moss** (a resource that appears in quests and decor, not in chains).

## Generator concepts

- **Crescent Dispenser** (approved teal crescent on stilt legs): drips moonflower seeds. Existing art and data.
- **Toadstool Ring**: a ring of small toadstools that puff one spore when tapped. Silhouette: a flat ring with a glowing center.
- **Hedge Spool**: a wooden spool on a tripod that unspools one tendril. Silhouette: tall and thin.

All generators remain on the board as movable items.

## Environmental mechanic: Fireflies

After a merge, a firefly may settle on an empty cell. Tapping it gives one free seed of a random native family. It does not expire and costs nothing. A calm, optional bonus, not a timer.

## Visitor requests

Authored in `data/orders.json` (all three are Hortense's, paid once):

| Order ID | Visitor | Request | Reward (placeholder) |
| --- | --- | --- | --- |
| `moonflower_first_request` | Hortense | 1 Moonflower Bloom ("for the Council centerpiece") | 4 bronze |
| `moonflower_second_request` | Hortense | 2 Sprouts + 1 Bloom | 3 silver |
| `moonflower_third_request` | Hortense | 3 Moonflower Blooms ("for the formal vote") | 1 gold |

**Planned, not authored yet:** Junie asks for a Lanternshroom Cap ("a very bright mushroom, please") and a Whistlevine Garland ("for tying things, mostly parcels"). They need orders for the Lanternshroom and Whistlevine chains, which are tracked with the rest of the Verdant content work.

## Quests (arc: "The Longlog Council")

As authored in `data/quests.json`:

| Quest ID | Title | Giver | Objective | Reward (placeholder) |
| --- | --- | --- | --- | --- |
| `verdant_first_bloom` | The First Bloom | Wick | Fulfill `moonflower_first_request` | 4 bronze |
| `verdant_seed_supply` | Seeds, Seeds, Seeds | Junie | Produce 10 moonflower seeds | 3 bronze |
| `verdant_sprout_sorting` | Sprout Sorting | Junie | Merge to a sprout 5 times | 3 bronze |
| `verdant_dawn_patrol` | Dawn Patrol | Hortense | Merge to a bloom 3 times | 4 silver |
| `verdant_bloom_bouquet` | A Bouquet for the Hall | Junie | Merge to a bloom 6 times | 3 silver |
| `verdant_finale` | The Gate Opens | Hortense | Fulfill `moonflower_third_request` | 2 gold |

**Planned, not authored yet:** `Lantern Night` (merge to a Lanternshroom Cap) and `A Garland for the Gate` (merge to a Whistlevine Garland).

## Story chapters

1. **The Last Open Door:** arrival, Wick, Hortense's first request.
2. **A Matter for the Council:** the Hollow's problems in order; Junie joins.
3. **The Keystone:** an echo-bloom reveals the Wayroot is a plant and points to Cloudmere.

## World collectibles

`longlog_gavel`, `junies_lucky_thimble`, `firefly_jar`, `hedge_post_stamp`, `dawn_moonflower`, `starlit_moonflower`.

## Dimension progression

The board frame gains decorations as quests complete: lanterns, a moonflower arch, then a kettle-chimney silhouette. Nothing changes the board rules.

## Environmental artwork requirements (2D)

- One portrait background, at most 1080 x 1920, with a calm center for the grid and a busier frame.
- Props: longlog door, kettle chimney, hedge arch, lantern mushroom, root bridge, firefly.
- Portal: a moonflower-framed Waygate in the same look as the Nursery's.
- Silhouette: a large log with a round door and a kettle chimney must read at thumbnail size.
- Local UI: board frame with moss and lantern corners.
