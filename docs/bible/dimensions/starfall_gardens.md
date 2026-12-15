# Starfall Gardens

**Status: APPROVED canon (director, 2026-12-15).** Combines the world bible (T025) and the content package (T123).

| | |
| --- | --- |
| ID | `starfall_gardens` |
| One-line identity | Night gardens among wandering constellations, around the ancient First Greenhouse where time runs sideways |
| Gameplay personality | Meditative and meaningful: constellations reward patterns |
| Unlock | Upgrade `bloom_the_wayroot` installed, scene `shimmering_finale` complete |

## World and atmosphere

- **History:** the First Greenhouse stood here before the Wayroot had a name. Its stars wander because nobody has told them to stop. Thessaly came for the First Seed and stayed to garden.
- **Setting:** floating terraces of night-blooming plants around a brass orrery and a great glass dome, with starlight rivers and constellation herds.
- **Climate:** cool, hushed, and timeless; clocks disagree.
- **Atmosphere:** wondrous, patient, a little funny about time.

## Palette (proposal)

Deep indigo `#1E1B4B`, star gold `#F4D77A`, nebula magenta `#B65FA8`, silver-blue `#A9B8E8`, cream. The darkest dimension, lit only by small bright accents.

## Architecture, inhabitants, customs

- **Architecture:** ruined stone arches grown with starvines, brass orreries, glass domes.
- **Inhabitants:** the Astrals (constellation-herds shaped in light, like star-deer and star-foxes) and the orrery keepers.
- **Customs:** speak in slow riddles; say "ask yesterday." **Humor:** tenses go wrong ("I will have told you that tomorrow").

## Characters

| Character | Species | Role and voice |
| --- | --- | --- |
| Vesper Almanac (`vesper_almanac`) | Brass owl-orrery | Keeper of the sky's calendar; confuses tenses |
| The Night Visitor (`night_visitor`) | An echo of Thessaly in a moonflower | The mysterious figure who lights the Gateway Room at dusk; reveals themselves here |
| Dame Thessaly Bramblecote (`thessaly_bramblecote`) | Human gardener | Home is the Nursery; she is *found* here, alive and cheerful, and is not one of the dimension's residents |

## Botanical family: Constellflower (celestial)

| Tier | Item ID | Description |
| --- | --- | --- |
| 1 | `constellflower_stardust` | A pinch of glittering dust |
| 2 | `constellflower_glint` | A single bright point |
| 3 | `constellflower_twinklebud` | A bud joined to others by thin lines of light |
| 4 | `constellflower_constellflower` | A flower whose petals form a drawn constellation |

Silhouette: a flower whose petals are connected by lines, like a star chart (linear and sparse). **Generator:** the Orrery Seeder (`constellflower_generator`), a small brass orrery whose planet drops one stardust. Rare variant: `moonstar_lily`, a hybrid discovered by combining Moonflower and Constellflower through the order tray.

## Mechanic: Constellations

Placing three matching tiers in a line draws a constellation for a small Marks bonus. Optional and calm.

## Visitor requests, quests, collectibles

- **Requests:** Vesper, 1 Constellflower ("to mark the date"); the Night Visitor, 2 Twinklebuds ("for a letter"); Thessaly, a hybrid Moonstar Lily ("for the First Seed").
- **Quest arc "The First Seed":** `starfall_first_glint`, `starfall_wake_the_orrery`, `starfall_the_visitor`, `starfall_finale` (reunion and the First Seed).
- **Chapters:** 1 Starfall, 2 Ask Yesterday, 3 The First Seed.
- **Collectibles:** `star_chart_old`, `orrery_gear`, `first_greenhouse_key`, `shooting_star_jar`, `the_first_seed`.

## Environmental artwork (2D)

A portrait night-garden background (at most 1080 x 1920) with terraces, dome, and a constellation herd; props: orrery, starvine arch, star-deer, glass dome; a star-ring Waygate. Silhouette: the domed First Greenhouse. Local UI: an indigo board frame with star points.
