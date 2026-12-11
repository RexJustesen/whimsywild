# Data Model: Moonflower Merge Board

This is a planned model, not an existing save file or implementation. Interface and failure behavior are defined in [slice-contracts.md](contracts/slice-contracts.md).

## Item Definition and Catalog

| Field | Rule |
| --- | --- |
| `id` | Stable, unique string: `moonflower_seed`, `moonflower_sprout`, or `moonflower_bloom`. |
| `display_name` | Human-readable placeholder label; not used for identity. |
| `tier` | Ordered positive integer, unique within this chain. |
| `next_id` | The next catalog ID, or null for the final tier. |

Load definitions from editable project data, not from art file names. Validate unique IDs and tiers, known next IDs, a single noncyclic seed-to-bloom chain, and the expected final tier before a new or saved game starts. Invalid definitions surface an error rather than silently changing existing items.

## Board and Item Instances

- `width`: integer from 3 through 6 columns; `height`: integer from 3 through 7 rows. Configure these before a new game; saved dimensions are authoritative for an existing game.
- `cells`: a grid indexed from zero by `(x, y)`, with either no item or exactly one catalog ID. A serialized occupied-cell list must have unique, in-range coordinates and known IDs.
- Default board: 5 columns by 6 rows, empty at first launch. The fixed generator is a control outside the grid.
- Configuration validation must reject dimensions outside these bounds and report the problem; do not silently resize a saved board. The layout must support every in-range combination at the reference display.
- A drag is transient UI state; it is not an extra board item or persisted position. Generation scans rows top-to-bottom, cells left-to-right. Movement or a merge is one state transition.
- A seed pair becomes one sprout at the target, and a sprout pair becomes one bloom at the target; the source becomes empty. Mismatches and bloom pairs do not change state.

## Progress

- `milestone_completion`: one persistent ordered group of exactly three boolean flags: generate seed, merge seeds, merge sprouts. A later flag cannot be true unless all earlier flags are true.
- `badge_awarded`: boolean, false initially and true exactly when the third milestone completes; completion remains true after later discards.
- A successful action and any milestone/badge update it triggers form one saved snapshot. Validation enforces milestone order and badge consistency; a malformed state causes load failure rather than invented progress.
- A pending-save queue holds immutable snapshots in action order. It is transient memory, not proof of persistence; closing before confirmation can lose pending snapshots. Its internal capacity is 32 snapshots total, including the snapshot being written. Reserve a slot before mutating the board, and release it only after the snapshot is confirmed; it is not a player setting.
- A selected item, drag, pending confirmation, toast, sound, and animation are transient and are not saved.

## Save Snapshot

| Field | Rule |
| --- | --- |
| `format_version` | Explicit supported version; unknown versions trigger recovery, not implicit conversion or overwrite. |
| `generation` | Nonnegative monotonically increasing commit identity; detects ordering and mismatched records. |
| `board` | Valid dimensions and unique occupied `(x, y, item_id)` entries. |
| `progress` | Ordered milestone flags and consistent badge state. |
| Integrity metadata | Detects incomplete or damaged records; not authentication or encryption. |

Use an ordinary data-only serialization; never deserialize executable objects. Reject missing fields, wrong types, duplicates, unknown IDs, impossible progress, and unsupported versions without partially loading a snapshot. Save-file artifacts and commit metadata are private storage details; the durable user-facing contract is in [slice-contracts.md](contracts/slice-contracts.md).

## Recovery States

| State | Entry | Allowed transitions |
| --- | --- | --- |
| `READY` | A recoverable save has been selected or a new game's initial state has been confirmed. | Valid actions reserve capacity and enqueue snapshots while capacity remains; process snapshots in order. When full, refuse further changes with saving-in-progress feedback until capacity returns. Failure → matching error state. |
| `SAVE_FAILED` | Writing or committing a changed snapshot fails. | Retain the failed snapshot and all later pending snapshots in memory; retry the failed snapshot. Successful retry → `READY` and continued ordered processing; quit warns that recent progress may be lost. Further board mutations are blocked. |
| `LOAD_FAILED` | Existing save or catalog cannot safely be loaded. | Retry or quit; request fresh game only with confirmation and successful exact preservation of existing save artifacts. A catalog/configuration error must also be fixed before play. |
| `RECOVERY_CHOICE` | Active slots contain two distinct valid player states, including after an apparently successful session or when a valid snapshot lacks a valid commit record. | Offer both candidates without unsupported claims about confirmation or age; report damaged or inconsistent metadata. Verify recoverable copies of relevant originals before restoring the selected state and resuming board changes. Block recovery if preservation fails. |

Write and confirm the initial state before allowing the first board action, so the pre-action state is a recoverable candidate. If only damaged or interrupted newer data exists, never silently pretend an older snapshot is the latest confirmed save; preserve affected artifacts before any recovery. Do not equate inaccessible storage with a first launch or assume a valid newer record proves confirmation.
