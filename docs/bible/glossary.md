# Whimsywild Glossary and Naming Rules

**Status: APPROVED canon (director, 2026-12-15).**

## Core terms

| Term | Meaning | Notes |
| --- | --- | --- |
| **The Nursery** | Thessaly's Crossroads Nursery, the player's home base | Housed in **Bramblecote Hall** and its grounds |
| **Bramblecote Hall** | The old manor house at the heart of the estate | Approved estate concept: old manor facade, overgrown courtyard, repairable greenhouse |
| **The Wayroot** | A single living plant whose roots and branches run between worlds | Its blossoms are the gateways. Nobody knows who planted it |
| **Waygate** | A gateway to one dimension, grown as a knot or blossom of the Wayroot | One per dimension; a dead gate is a "sleeping" gate |
| **Wayroot Heart** | The trunk of the Wayroot, in the Gateway Room | Waking it is the first big restoration |
| **Dimension** | One of the six Waygate worlds | Never "realm" or "world" in data; those are prose words |
| **Visitor** | Anyone who comes to the Nursery for a plant | A "Seeker" in older letters |
| **Order** | A visitor's request, fulfilled with finished plants | Data term. In prose, "a request" |
| **Marks** | Reputation stamped in the Nursery ledger by the Wayroot when a request is met | `bronze_marks`, `silver_marks`, `gold_marks`. Earned by orders and quests, spent only by upgrades, read as thresholds by unlocks (approved 2026-12-15) |
| **Dispenser** | The generator machine that gives out seeds | The Verdant Hollow one is the **Moonflower Generator** in data and menus, shown as the teal **Crescent Dispenser** (approved teal crescent design). Use "Moonflower Generator" in the UI and "Crescent Dispenser" in prose |
| **Outbound crate** | The cell on each board that sends one finished item to the Nursery order tray | Approved decision OD-1 |
| **Order tray** | The Nursery shelf that holds items sent from any dimension | Four slots (placeholder) |
| **Echo-bloom** | A moonflower that has recorded a voice | Moonflowers remember sound. Thessaly's messages live in echo-blooms |
| **Ledger** | Wick's book of every request, Mark, and visitor | A recurring prop |

## Item vocabulary (growth stages)

Every chain uses ordered tiers. Stage words are fixed so players learn the pattern: **Seed → Sprout → (Bud) → Bloom**, or the family's own words for non-flowering plants (Spore → Pinhead → Cap, and so on). The first tier is always the thing a generator hands out.

## Naming rules

1. IDs are lowercase snake_case, begin with a letter, and never change. Display names may change; IDs may not.
2. Dimensions: `verdant_hollow`, `cloudmere_isles`, `luminara_deep`, `emberwild`, `shimmering_expanse`, `starfall_gardens`. The Nursery is `nursery` (a hub, not a dimension).
3. Characters: the person's given and family name, `wick_candlewhisk`. Pairs and groups get one ID.
4. Plants: `<dimension>_<plant>` for the species (`verdant_moonflower`); items add the stage (`moonflower_seed`). **Existing approved IDs stay exactly as they are** (`moonflower_seed`, `moonflower_sprout`, `moonflower_bloom`, `moonflower_generator`).
5. Scenes: `<place>_<topic>[_<number>]`, for example `nursery_opening_01`. Named milestone scenes (`nursery_wayroot_wakes`, `verdant_finale`) need no number. IDs are never renamed.
6. Assets: `<category>_<entity_id>[_<variant>]`, files named from the same ID.
7. Nothing in a name may be taken from a reference game. Every name is checked by `tests/test_originality_names.gd` (T126).

## Aliases

| Canon | Also written as | Rule |
| --- | --- | --- |
| Wickham Candlewhisk | Wick | Nickname used in dialogue and UI; the record's `nickname` |
| Dame Thessaly Bramblecote | Thessaly, "the Gardener of Crossings" | Title used in letters |
| Magistrate Hortense Mossop | Hortense | |
| Juniper Thimble | Junie | |
| Old Burdock | Burdock Thistlewhistle | |
| Verdant Hollow | the Hollow | Prose only |

## Tone rule

Whimsical, warm, and a little silly. Humor comes from character and situation, never from cruelty. Nothing frightens a young reader; mysteries are curious, not menacing.
