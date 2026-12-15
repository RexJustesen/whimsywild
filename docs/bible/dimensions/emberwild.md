# Emberwild

**Status: APPROVED canon (director, 2026-12-15).** Combines the world bible (T023) and the content package (T121).

| | |
| --- | --- |
| ID | `emberwild` |
| One-line identity | A forest stuck in the best week of autumn, where every visitor must be fed immediately and pie is a serious matter |
| Gameplay personality | Cozy and strategic: hearth cells ripen items over time-in-merges |
| Unlock | Upgrade `grow_the_second_gate` installed, scene `cloudmere_finale` complete |

## World and atmosphere

- **History:** the trees keep their glowing leaves because an old recipe for ember-sap was never finished. The Harvest Festival cannot start without it, and the recipe was borrowed twelve years ago.
- **Setting:** a forest of red-gold ember-leaf trees, timber smokehouses with lantern eaves, hearth halls with leaf-pile roofs, and warm-lit paths.
- **Climate:** crisp, cinnamon-scented, with drifting sparks that never burn anything.
- **Atmosphere:** warm, busy, delicious.

## Palette (proposal)

Burnt orange `#C0562F`, maple red `#A8352B`, amber gold `#E0A23A`, smoke plum `#4B2E3A`, cream. Hot warm hues, separate from the Nursery's terracotta and from the cool dimensions.

## Architecture, inhabitants, customs

- **Architecture:** timber smokehouses, lantern eaves, hearth halls, leaf-pile roofs.
- **Inhabitants:** squirrels, foxes, deer, and owls.
- **Customs:** the **Warm Welcome**: any guest is fed before they can speak. **Humor:** recipe measurements used as emotions ("a heaping measure of delight") and bitter pie rivalries.

## Characters

| Character | Species | Role and voice |
| --- | --- | --- |
| Ottilie "Tilly" Cinderbrook (`ottilie_cinderbrook`) | Squirrel chef | Hoards ingredients; talks in recipe measures |
| Brannoch Embersong (`brannoch_embersong`) | Stag bard | Rhymes badly, with great confidence |

## Botanical family: Cindermaple (tree)

| Tier | Item ID | Description |
| --- | --- | --- |
| 1 | `cindermaple_keyseed` | A winged seed with a glowing tip |
| 2 | `cindermaple_whip` | A thin glowing shoot |
| 3 | `cindermaple_sapling` | A small tree with a few red leaves |
| 4 | `cindermaple_cindermaple` | A full tree with glowing red-gold leaves |

Silhouette: a round, lollipop-crowned tree with a glowing canopy (tall and round). **Generator:** the Sap Kettle (`cindermaple_generator`), a bubbling kettle that spits one keyseed. Rare variant: `frostfire_cindermaple`.

## Mechanic: Ripening

Hearth cells ripen what rests on them: after three merges elsewhere, an item on a hearth cell moves up one tier. No timers.

## Visitor requests, quests, collectibles

- **Requests:** Tilly, 1 Cindermaple Sapling ("for a smoker box"); Brannoch, 2 Whips ("for a stage prop"); Tilly, 3 Cindermaples ("the festival fire").
- **Quest arc "The Borrowed Recipe":** `emberwild_first_warmth`, `emberwild_find_the_recipe`, `emberwild_pie_off`, `emberwild_finale` (the Keystone: a pressed ember-leaf that marks where Thessaly looked next).
- **Chapters:** 1 Warm Welcome, 2 The Borrowed Recipe, 3 The Ember-Leaf.
- **Collectibles:** `festival_lantern`, `recipe_card_torn`, `wooden_spoon_of_valor`, `pie_plate_champion`, `thessaly_ember_leaf`.

## Environmental artwork (2D)

A portrait autumn-forest background (at most 1080 x 1920) with a lit lodge and falling leaves; props: smokehouse, hearth hall, pie stall, ember tree; a leaf-wreath Waygate. Silhouette: a lantern-eave smokehouse. Local UI: a leaf-and-lantern board frame.
