# Asset Review: 002-generator-and-marks-concepts

**Status: APPROVED by the director on 2026-12-14 for use as prototype sprites. The generator and round-3 marks are integrated (see batch 003 for the production files). Rights review still open.**  
**Batch type:** Three iteration rounds of generated 2D concept sheets, cropped into previews and transparent cutouts.  
**Proposed use:** The Moonflower in-board generator item, and the bronze / silver / gold marks currency.

## Director decisions (2026-12-14)

The director accepted all recommendations: **G2-A teal crescent dispenser** is the generator (G2-C is kept as a fallback); **marks direction A** (round / scalloped / star-burst) with the silver and small-icon fixes; retry round 3; and create matching seed, sprout and bloom art (batch `003-moonflower-plants-concept`). The director then asked for all ten cutouts to be used as prototype sprites, which approves the round-3 marks and the cutouts. Rights for generated output remain unreviewed.

Start with `contact-sheet.png`. `cell-scale-check.png` shows every candidate at the real board-cell size (96 design px, and 48 px on a 360x640 phone), in colour and grayscale.

## Iteration history

| Round | Subject | What was tried | Outcome |
|---|---|---|---|
| 1 | Generator | G1-A moon lantern, G1-B moon well, G1-C crescent chest, G1-D seed jar | Chest has the strongest silhouette; the others have problems (below). |
| 1 | Marks | Direction A: round / scalloped / star-burst coins. Direction B: ribbon seals | A wins: tiers differ by silhouette, not only colour. B rejected: tiers look too alike. |
| 2 | Generator | G2-A teal crescent dispenser, G2-B moonstone crescent, G2-C glass seed globe | G2-A recommended, G2-C alternate. |
| 2 | Marks | Large coins plus simplified small icons for the marks bar | Silver drifted too blue; small icons are glossier than the matte style. |
| 3 | Marks polish | Desaturated cool-grey silver, matte small icons (retried once after director authorised it) | **Succeeded.** Silver is now a neutral grey and all finishes are matte. Silver reads slightly stone-like rather than metallic; the small icons now match the large coins. Awaiting director sign-off. |

## Generator candidates

| ID | Verdict | Notes |
|---|---|---|
| G1-A moon lantern | Rejected | Magical but tall, thin and over-detailed; poor at cell size. |
| G1-B moon well | Rejected | Mossy green blends with the plant items. |
| G1-C crescent chest | Superseded | Best silhouette; spout shows what it produces. Led to G2-A/B. |
| G1-D seed jar | Rejected | Reads as a terracotta pot, so it is confused with the Sprout. |
| **G2-A teal crescent dispenser** | **Recommended** | Teal and gold avoid the terracotta and green the plants use. Crescent silhouette plus glowing seed at the spout. Holds up at 48 px and in grayscale. |
| G2-B moonstone crescent | Rejected | Low contrast against the cream cells (`#FFFAF0`). |
| G2-C glass seed globe | Alternate | Shows seeds instantly. Slightly resembles a gumball machine. |

## Marks candidates

- **Direction A (recommended):** bronze = round coin, silver = scalloped coin, gold = star-burst with a crown notch. Each tier is readable by shape alone, which matters for colour-blind players and grayscale.
- **Needed fixes:** silver should be a desaturated cool grey rather than saturated blue (as in M2); the small marks-bar icons should be matte gouache, not glossy; keep the moon-and-flower emblem on the large coins only.
- **Direction B (ribbon seals):** rejected.

## Limitations

- All source sheets have opaque cream backgrounds. Transparent cutouts (`cutouts/`) were made programmatically by removing the background and feathering the edge by about 1 px; they are suitable for prototype use but have not been hand-cleaned, and a faint soft shadow remains on some.
- Round-3 marks have been checked on light and dark cells at 96 and 48 px (see batch 003 `cell-scale-check.png`). No in-engine, Android or touch check yet.
- The new seed, sprout and bloom are in batch 003, so the generator now has matching companions. 
- Generated-output commercial-use and redistribution terms have not been independently reviewed. See `licenses.json`.

## Remaining decisions for the director

None open. The cutouts were integrated as prototype sprites on 2026-12-14; hand-finishing and a rights review remain before any release.

## Files

- `contact-sheet.png`, `cell-scale-check.png` (rounds 1 and 2)
- `round-1/`, `round-2/`, `round-3/` — untouched generated source sheets
- `previews/` — 19 individual crops
- `cutouts/` — transparent PNGs: G2-A generator and the round-3 marks (large and icon)
- `asset-manifest.json`, `licenses.json`
