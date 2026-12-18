# Nursery Progression Map

**Status: APPROVED canon (director, 2026-12-15).** Mark amounts are **placeholders**; the Marks *semantics* are director-approved (2026-12-15): earned by orders and quests, spent only by upgrades, read as thresholds by dimension unlocks. T110 and T112 prove the amounts are reachable.

## Stages

| Stage | Name | Visual | Narrative purpose |
| --- | --- | --- | --- |
| 0 | Neglected | Brambles, dust sheets, boarded greenhouse, a dark Gateway Room | You inherit a mess; Wick has kept the ledger open for twelve years |
| 1 | Tidied | Swept courtyard, lantern posts lit, reception desk | The Nursery looks cared for; visitors can queue |
| 2 | Glasshouse | Greenhouse glass restored, growing beds, hanging pots | The first focal landmark returns; plants are visible progress |
| 3 | Waking | The Gateway Room glows, roots flower along the path | The Wayroot answers; the first gateway opens |
| 4 | Welcoming | Research Loft lit, specimen drawers, tea cart | Visitors stay for tea; plants get catalogued |
| 5 | Wondrous | Conservatory domes, rare plants on plinths | The Nursery is a destination |
| 6 | Crossroads in Bloom | The Wayroot in full bloom, six gates glowing | The finale; the Nursery is complete but never finished |

## Upgrade table

| # | Upgrade ID | Player-facing purpose | Narrative purpose | Visual change | Unlock effect | Gameplay consequence | Prerequisites | Cost (placeholder) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | `clear_the_courtyard` | Open the front door to visitors | Burdock shows up with his barrow | Brambles gone, lanterns lit | Reception and Burdock | Order tray visible | Scene `nursery_order_06` complete | 4 bronze |
| 2 | `mend_the_greenhouse` | Show plants growing | The glasshouse is the Nursery's heart | Glass repaired, beds planted | Greenhouse display | Verdant board frame decorated | Upgrade 1 | 6 bronze |
| 3 | `wake_the_wayroot_heart` | Open the first gateway | The Wayroot answers a first time | Gateway Room glows | Cloudmere Isles unlock available | New dimension, new plants | Upgrade 2; quest `verdant_first_bloom` complete | 3 silver |
| 4 | `open_the_research_loft` | Catalog every plant | Dr. Ione arrives to study the Wayroot | Loft lit, drawers filled | Encyclopedia opens | Collection page | Upgrade 3 | 4 silver |
| 5 | `grow_the_second_gate` | Open two more worlds | The Wayroot branches | Two new knots light up | Luminara Deep and Emberwild | Two dimensions available | Upgrade 4; Cloudmere finale complete | 6 silver, 1 gold |
| 6 | `raise_the_conservatory` | Display rare plants | The Nursery becomes a destination | Domes and plinths | Shimmering Expanse | Rare variants shown | Upgrade 5; Luminara and Emberwild finales complete | 3 gold |
| 7 | `bloom_the_wayroot` | Reach the last door | The Wayroot blooms fully | Full bloom, six gates | Starfall Gardens | Final dimension | Upgrade 6; Shimmering finale complete | 5 gold |

## Living Nursery hub effects

The hub uses installed upgrades as its source of truth. Greenhouse level 1 and 2 add one extra Moonflower seed per activation. Seed storage level 1 and 2 add 2 tray slots each, capped at 8 total. Reception level 1 and 2 release one explicitly gated visitor chain each. The gateway room opens Verdant Hollow after `mend_the_gateway` is installed.

## Dimension unlock graph (provisional)

Prerequisites use the approved `Prerequisite` shape. A dimension unlock reads balances and does **not** spend them.

```
nursery
 └─ verdant_hollow            (start; no prerequisites)
     └─ cloudmere_isles       (installed_upgrade wake_the_wayroot_heart; completed_scene verdant_finale)
         ├─ luminara_deep     (installed_upgrade grow_the_second_gate; completed_scene cloudmere_finale)
         └─ emberwild         (installed_upgrade grow_the_second_gate; completed_scene cloudmere_finale)
             └─ shimmering_expanse (installed_upgrade raise_the_conservatory; completed_scene luminara_finale; completed_scene emberwild_finale)
                 └─ starfall_gardens (installed_upgrade bloom_the_wayroot; completed_scene shimmering_finale)
```

## Marks supply and the reachability check (T110, T112)

Authored supply for Verdant Hollow (each order and quest paid once): **bronze 14, silver 10, gold 3** (orders 4 bronze, 3 silver, 1 gold; quests 10 bronze, 7 silver, 2 gold). Upgrade costs 1 to 4 (the first slice, which ends with Cloudmere unlocked) total **bronze 10, silver 7**, so the first slice has 40 percent bronze and 43 percent silver slack. Upgrades 5 to 7 need silver 6 and gold 9 more, which must come from Cloudmere, Luminara, Emberwild and Shimmering orders and quests that are not authored yet. Until then those upgrades are **intentionally unreachable** and the validator reports them as such rather than hiding it.

- No cost may depend on timers or on missed events.
- Every cost must be satisfiable from content reachable before that upgrade, with at least 25 percent slack, once the later dimensions are authored.
