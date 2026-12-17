# Contract: Hub Session Interface

The UI never mutates state. These are the new or changed `GameSession` calls the hub screens rely on. All write calls follow the existing rule: **one staged transaction through `_perform_action`, exactly one queued snapshot, atomic rollback on failure**. Result dictionaries use the existing `{"status", "message", ...}` shape (`saving`, `rejected`, `locked`, `insufficient_marks`, `queue_full`, `not_ready`, `invalid`).

## Reads (no state change)

| Call | Returns |
|---|---|
| `hub_view(hub_id)` | `{"hub_id", "display_name", "placeholder", "areas": [{"id", "display_name", "state": "neglected|restored|upgraded", "piece_asset_id", "anchor_rect", "next_upgrade_id", "can_afford", "highlighted"}], "residents": [{"character_id", "anchor", "scene_id"}], "board_ready": bool, "current_goal_id"}` |
| `area_sheet(hub_id, area_id)` | `{"title", "state", "next_upgrade_id", "effect_text", "cost": {currency: amount}, "missing_marks", "missing_prerequisites", "installable": bool}` |
| `current_goal(hub_id)` | `{"goal_id", "title", "description", "reward_text", "progress_text", "highlight_area_id"}` or `{}` when the hub's goals are done |
| `goal_list(hub_id)` | all revealed goals with `done` flags |
| `tips()` | seen introductions, in the order they were first shown |
| `pending_introduction()` | the next unseen introduction whose trigger has fired, or `{}` |
| `tray_capacity()` | derived capacity, 4 to 8 |
| `waiting_orders(hub_id)` | `{"waiting": bool, "requires_upgrade_id"}` |

## Writes

| Call | Effect |
|---|---|
| `install_upgrade(upgrade_id)` | existing; now also applies derived effects and releases waiting orders in the same transaction |
| `enter_hub(hub_id)` | existing `switch_dimension` generalised to hub ids; first entry creates the slice; a locked hub returns `locked` with its requirement text |
| `mark_introduction_seen(introduction_id)` | moves a pending introduction to `hubs.seen_introduction_ids` in the same transaction |
| `begin_scene(scene_id)` | existing; residents and goals call it |

## Guarantees the tests must prove

1. An install that cannot be saved (queue full) changes nothing in the live state.
2. `hub_view` is a pure function of saved state: calling it twice, or after save and reload, returns equal data.
3. A waiting order chain becomes active in the same transaction as the install that releases it, and never twice.
4. Tray capacity never lets `slots` exceed the derived value after load.
5. Entering a hub never changes another hub's board, generator, orders, goals or areas.
6. Accepted triggering actions queue their unseen introductions in the same snapshot; rejected actions do not. Pending and seen order survive reopening, and acknowledgement removes the pending entry atomically.

## Screen contract (view-level, testable headlessly)

- Every hub view exposes a board icon control at `board_icon_rect`, at least 96 x 96 on the 720 x 1280 design stage, in the bottom-right quadrant.
- Tapping an area emits `area_requested(hub_id, area_id)`; tapping a resident emits `resident_requested(character_id)`.
- No view calls a write method except through the session calls above.
