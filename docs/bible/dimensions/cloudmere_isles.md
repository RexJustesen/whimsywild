# Cloudmere Isles

**Status: APPROVED canon (director, 2026-12-15).** Combines the world bible (T021) and the content package (T119).

| | |
| --- | --- |
| ID | `cloudmere_isles` |
| One-line identity | Floating islets stitched together with kite-rope and patchwork sails, where every agreement is a kite and nobody agrees which way is north |
| Gameplay personality | Lively and breezy: a "gust" lets you slide a row of the board |
| Unlock | Upgrade `wake_the_wayroot_heart` installed, scene `verdant_finale` complete |

## World and atmosphere

- **History:** the islands were once one mountain. A very large sneeze (the locals insist on this) broke it apart, and the kite-folk have been tying it back together since.
- **Setting:** islets of grass and windmills linked by rope bridges, sail-roofed houses, and birdcage lanterns, floating above a sea of cloud.
- **Climate:** a constant breeze; the sun is always slightly in the wrong place.
- **Atmosphere:** bright, airy, always faintly late.

## Palette (proposal)

Pale lemon `#F6E7A8`, sky blue `#8DB7D6`, cloud white `#FFFFFF`, sail tan `#D9C3A0`, coral flag `#E8826E`. High value, light and open, in contrast to Verdant Hollow's dark, enclosed greens.

## Architecture, inhabitants, customs

- **Architecture:** patchwork-sail roofs, windmill towers, rope bridges, birdcage lanterns.
- **Inhabitants:** puffins, cloud-sheep, and the kite-folk.
- **Customs:** a **kite contract** is valid only while its kite stays up. **Humor:** endless arguments about north; every greeting is a weather report.

## Characters

| Character | Species | Role and voice |
| --- | --- | --- |
| Captain Zephyra Gale-Pettibone (`zephyra_gale_pettibone`) | Puffin airship captain | First dimension visitor; sails metaphors, "on schedule" and never is |
| Cumulus Woolsworth (`cumulus_woolsworth`) | Cloud-sheep | Literal-minded helper; drifts off mid-sentence |

## Botanical family: Kiteflower (flower, floating)

| Tier | Item ID | Description |
| --- | --- | --- |
| 1 | `kiteflower_tether` | A seed on a tiny string |
| 2 | `kiteflower_streamer` | A curled ribbon sprout |
| 3 | `kiteflower_kitebud` | A closed diamond bud |
| 4 | `kiteflower_kiteflower` | A bloom whose petals are little kites on strings |

Silhouette: a diamond fan on radiating strings (angular, airy). **Generator:** the Weathervane Sower (`kiteflower_generator`), a spinning weathervane that flicks one seed. Rare variant: `golden_kiteflower`.

## Mechanic: Gust

A gust meter fills as you merge. When full, the windsock lets you slide one row of the board one step. It never expires and costs nothing.

## Visitor requests, quests, collectibles

- **Requests:** Zephyra, 1 Kiteflower ("to fly a flag"); Cumulus, 2 Kitebuds ("for the washing"); Zephyra, 3 Kiteflowers ("for a convoy").
- **Quest arc "The Matter of North":** `cloudmere_first_flag`, `cloudmere_fix_the_windsock`, `cloudmere_convoy`, `cloudmere_finale` (finale grants the Keystone: a kite-letter from Thessaly).
- **Chapters:** 1 Windward, 2 A Matter of North, 3 The Kite-Letter.
- **Collectibles:** `brass_compass_wrong`, `cloud_wool_tuft`, `convoy_pennant`, `weathervane_ribbon`, `thessaly_kite_letter`.

## Environmental artwork (2D)

One portrait sky background (at most 1080 x 1920) with islets on cloud; props: rope bridge, windmill, windsock, kite; a kite-shaped Waygate. Silhouette: a windmill islet that reads at thumbnail size. Local UI: a rope-and-sail board frame.
