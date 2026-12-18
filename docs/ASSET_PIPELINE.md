# Asset Pipeline

## Living Hub Texture Budget

Hub content is loaded on entry and released on exit. Use a 720 x 1280 design stage for each hub.

- Backdrops: 720 x 1280 or smaller in the engine, with no baked-in upgradeable area pieces.
- Piece vignettes: no more than 384 px on the long edge.
- Hub budget: backdrop plus at most 12 pieces, roughly 16 MB decoded per hub.
- Pieces: PNG with alpha; preserve a transparent border and test at 360 x 640.
- Approved-only rule: lifecycle must be `approved` or later before `ItemArt` loads a hub asset.
- Pending assets: remain under `art/pending-approval/<batch-id>/` until the director records approval.

## Android Hub Device Test

Before Android release:

1. Export with an Android preset and the Godot 4.8 stable templates.
2. Install on a phone or API 37 emulator.
3. Open each hub with every piece loaded.
4. Record peak/steady memory and frame time for 60 seconds.
5. Verify touch targets, overlap, text, alpha, transparency, rotation and close/reopen behavior.
6. Repeat with the oldest supported Android profile planned for release.
