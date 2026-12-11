# Free 2D Asset Tools and Sources

**Research date:** 2026-12-11  
**Scope:** Free, practical tools and individual asset candidates for the moonflower, pantry, restoration, and estate concepts. Research only: no assets were downloaded, approved, or integrated.

## Recommendation

Use **Krita** for original painted sprites and **Inkscape** only where editable vector shapes or repeatable PNG exports help. Neither was detected in the current environment. Install nothing as part of this research. The existing pending moonflower concept already explores the approved working gouache/storybook direction; the candidates below are mostly pixel-art or otherwise visually distinct, so treat them as composition or blockout references only—not production artwork or art to trace.

The visual gap is not filled by finding more unrelated sprites: Whimsywild needs cohesive, transparent, mobile-readable painted assets. Keep new work in `art/pending-approval/<batch-id>/`, with previews, contact sheet, provenance, and license details, and wait for explicit approval before integration.

## Verified project and tool capabilities

| Capability | Finding |
|---|---|
| Current project | `project.godot` and a blank `scenes/main.tscn` (`Node2D`) exist. No active feature pointer (`.specify/feature.json`) was found. |
| Existing art | `art/pending-approval/001-moonflower-concept/` contains the reference sheet, crops, previews, manifest, and review. It is explicitly reference-only; it is not approved production art and its generated-output rights remain unverified. |
| Godot | Godot 4.8 is installed through WinGet, and Godot Tools is installed in VS Code. The editor was launched for Whimsywild and its window was verified responsive on 2026-12-11. The executable is configured in VS Code, although `godot`/`godot4` are not available by name in the current shell. |
| Local image utilities | Python 3.14, .NET, and the Windows `System.Drawing.Bitmap` assembly are available. Python `PIL`, `cv2`, `numpy`, and `cairosvg` are not installed. The project status documents basic cropping via `System.Drawing`; no dedicated image editor or image CLI was detected. |
| Not detected | Krita, Inkscape, GIMP, Aseprite, ImageMagick (`magick`), and FFmpeg were not found on `PATH`. Selected common application locations were also checked; this is not a machine-wide inventory. |
| Other production capability | A Copilot image-generation tool is available in this environment, and the existing concept was made with it. This research did not generate art; tool availability does not clear rights or approve new artwork. |

### Practical free tools to fill the gap

| Tool | Why it fits / automation | License and limitations | Official sources |
|---|---|---|---|
| **Krita** — recommended for painted asset masters | Desktop raster painting suits the art bible’s gouache-like shapes, soft shading, and clean silhouettes. Use layered `.kra` masters and transparent PNG exports. A dependable command-line batch-export workflow was not verified here; plan for GUI review/export unless tested locally. | Krita application is GPL-3.0; its official page says artwork created with it belongs to its creator and may be used freely, including commercially. This describes the app/output, not the license of imported brushes, fonts, or reference material. Not installed/detected. | [Download](https://krita.org/en/download/), [license and artwork terms](https://krita.org/en/about/license/) |
| **Inkscape** — optional for vector motifs and repeatable exports | Useful for scalable simple icons, ornamental details, and layout elements. Its CLI supports batch SVG-to-PNG exports, choosing dimensions, and exporting selected objects; Godot can import SVG but documents feature limitations, so validate SVGs or export PNGs. Not a substitute for painted texture. | Inkscape is GPL-2.0. Its license page says files made in it are owned by their creators, subject to any source works used. Not installed/detected. | [Download](https://inkscape.org/release/), [license/output terms](https://inkscape.org/about/license/), [official CLI manual](https://inkscape.org/doc/inkscape-man-1.2.x.html), [Godot 4.8 image import notes](https://docs.godotengine.org/en/4.8/tutorials/assets_pipeline/importing_images.html) |
| **ImageMagick** — optional pipeline helper, not an art editor | Windows CLI is suited to scripted resizing, format conversion, alpha checks, and contact-sheet assembly. It can automate repetitive processing, but cannot supply the illustration quality/style gap. Not installed/detected; .NET `System.Drawing` already covers basic local raster work. | Free for commercial use under the ImageMagick License; redistribution of the software has attribution/license notice conditions. Those software terms do not license input artwork or generated output. | [Windows downloads](https://imagemagick.org/download/), [CLI guide](https://imagemagick.org/command-line-processing/), [license](https://imagemagick.org/license/) |

The Godot Asset Library is also a possible source of **Godot add-ons and tools**, but its official documentation describes a mix of user-submitted resources under different open-source licenses; “free of charge” does not mean every item is CC0 or artwork. No Asset Library art pack was selected for this visual-style search. Inspect each listing, source repository, engine compatibility, and license individually, and do not execute arbitrary downloaded scripts.

## Individual asset candidates reviewed

The pages below identify these specific uploads as **CC0**. They are relevant for early shape, layout, or merge-chain prototyping, but none matches the approved painted storybook finish closely enough to recommend as production art.

| Asset / creator | Concept fit and visual assessment | License review | Recommendation / unresolved points |
|---|---|---|---|
| **“Plant Tileset” — ARoachIFoundOnMyPillow** ([OpenGameArt product page](https://opengameart.org/content/plant-tileset)) | 2D modular fantasy plants for the moonflower/garden vocabulary. The creator says the base tile is 16×16, some parts span multiple tiles, and side leaves are 32 px tall; it uses the DawnBringer 32 palette. Pixel art conflicts with the painted target and mobile merge-item treatment. | The upload page lists **CC0**. Under the CC0 terms and OGA’s FAQ, commercial use, modification, and redistribution are permitted without required credit; attribution is welcome. See the [CC0 legal code](https://creativecommons.org/publicdomain/zero/1.0/legalcode) and [OGA license FAQ](https://opengameart.org/content/faq). | **Reference/blockout only.** Check actual sprite bounds, alpha, complete pack contents, and uploader authority before any proposed use; those were not verified because no files were downloaded. |
| **“Food Pack 16x16” — Kipperfalcon** ([OpenGameArt product page](https://opengameart.org/content/food-pack-16x16)) | A small 2D “cozy items” upload tagged food, eggs, ice cream, and pixel art; could inform a pantry prototype. Its pixel-art language differs from Whimsywild’s hand-painted target. The listing does not establish a preserve/tart progression. | The upload page lists **CC0**. Commercial use, modification, and redistribution are permitted under CC0 without required attribution; courtesy credit remains appropriate. The same [CC0 legal code](https://creativecommons.org/publicdomain/zero/1.0/legalcode) and [OGA FAQ](https://opengameart.org/content/faq) apply. | **Reference only** for pantry silhouettes. Full contents, exact dimensions/alpha, attribution notice field, and underlying rights were not independently verified; no pack was downloaded. |
| **“2D house Tileset 128 px” — Sekyria** ([OpenGameArt product page](https://opengameart.org/content/2d-house-tileset-128-px)) | 2D house-and-grass tiles, tagged “cute,” for an estate/restoration layout mock-up. Listing includes a layered PSD, PNGs, and a map PNG. A house tile is not a manor-restoration scene, and its visual finish/perspective cannot be confirmed as consistent with the art bible from listing text alone. | The upload page lists **CC0**. Commercial use, modification, and redistribution are permitted under CC0 without required attribution; courtesy credit remains appropriate. See the [CC0 legal code](https://creativecommons.org/publicdomain/zero/1.0/legalcode) and [OGA FAQ](https://opengameart.org/content/faq). | **Layout/blockout reference only.** Verify image dimensions, layer editability, transparency, perspective, and uploader authority before any proposed use; not checked from downloaded files. |

### License interpretation and limits

**CC0 is not a blanket claim that an upload is unrestricted public-domain material.** CC0 1.0 is a public-domain dedication to the extent legally possible, with a fallback public license if the waiver is ineffective. The terms permit use for commercial purposes and do not require attribution, but do not waive patent or trademark rights, include privacy/publicity clearances, or provide warranties; the legal code also disclaims responsibility for third-party rights. OGA’s FAQ says CC0 submissions may be used commercially and copied, modified, and distributed without asking, crediting, or notifying the artist, while encouraging courtesy links. Credit the named creator in internal provenance regardless.

The license labels above are the individual OGA listing metadata, not an independent chain-of-title investigation. The uploader’s authority and any third-party components remain **unverified**. Before considering an asset for use, revisit its listing and license, inspect every file and notice, record provenance, and obtain creative approval. These findings are not legal advice.

## Sources and access date

All pages below were accessed **2026-12-11**.

- Plant Tileset, listing/creator description/license metadata: https://opengameart.org/content/plant-tileset
- Food Pack 16x16, listing/creator description/license metadata: https://opengameart.org/content/food-pack-16x16
- 2D house Tileset 128 px, listing/creator description/license metadata: https://opengameart.org/content/2d-house-tileset-128-px
- OpenGameArt FAQ (commercial use, per-license requirements, CC0 attribution summary): https://opengameart.org/content/faq
- Creative Commons CC0 1.0 legal code: https://creativecommons.org/publicdomain/zero/1.0/legalcode
- Godot 4.8 Asset Library overview: https://docs.godotengine.org/en/4.8/community/asset_library/what_is_assetlib.html
- Godot 4.8 importing images: https://docs.godotengine.org/en/4.8/tutorials/assets_pipeline/importing_images.html
- Krita download and license: https://krita.org/en/download/ ; https://krita.org/en/about/license/
- Inkscape download, license, and CLI manual: https://inkscape.org/release/ ; https://inkscape.org/about/license/ ; https://inkscape.org/doc/inkscape-man-1.2.x.html
- ImageMagick downloads, command-line processing, and license: https://imagemagick.org/download/ ; https://imagemagick.org/command-line-processing/ ; https://imagemagick.org/license/

## Approval status

No researched assets have been approved, downloaded, or integrated. Do not add any to production scenes or the asset register on the basis of this report. Any newly created or proposed artwork must first remain under `art/pending-approval/` with its own preview, contact sheet, manifest, and rights record, then await explicit approval.
