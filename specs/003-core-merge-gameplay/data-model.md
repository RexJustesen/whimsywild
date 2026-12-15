# Data Model: Core Merge Gameplay

## Item Definition

| Field | Rule |
| --- | --- |
| `id` | Stable unique string |
| `display_name` | Non-empty display text |
| `tier` | Positive integer, consecutive from 1 along its chain |
| `next_id` | Known successor or `null` |
| `kind` | Optional: `item` (default) or `generator`. A generator has `next_id` of `null`, is not part of any chain, and never merges |

The catalog validates any number of chains: every non-generator item belongs to exactly one chain (no cycles, no two items advancing into one, tiers consecutive from 1). Shipped data holds the Moonflower chain (`moonflower_seed` → `moonflower_sprout` → `moonflower_bloom`) and the `moonflower_generator` item.

## Board State

- `width`: 3–6
- `height`: 3–7
- `cells`: at most one item per `(x, y)` coordinate
- Each item ID must exist in the validated item catalog

## Generator Definition

| Field | Rule |
| --- | --- |
| `id` | Stable unique string |
| `display_name` | Non-empty display text |
| `level` | Positive integer |
| `output_item_id` | Known item ID |
| `board_item_id` | Known catalog ID for the occupied generator item |
| `activation_cost` | Optional nonnegative resource cost; initial value is zero |
| `cooldown_seconds` | Optional nonnegative integer; initial value is zero |

The initial entry is `moonflower_generator`, level 1, occupying the `moonflower_generator` board-item ID and outputting `moonflower_seed` with zero cost and no cooldown.

## Generator State

- `generator_id`: known generator definition
- `level`: positive integer
- `remaining_cooldown_seconds`: nonnegative integer
- `active`: boolean — the generator's board item has been placed

The generator's cell is **not** stored separately. Its position is the cell holding its `board_item_id`, so it cannot disagree with the board. Snapshot validation enforces: when `active` is true the board holds exactly one generator-kind item and it is the definition's `board_item_id`; when `active` is false the board holds no generator-kind item. Activation must preserve the generator and add exactly one output. Rejection must not consume cost or cooldown state.

## Economy State

- `balances`: map of stable currency keys to nonnegative integers

The currency is called **marks** and has three tiers: `bronze_marks`, `silver_marks` and `gold_marks`, each beginning at 0. Bronze is the default currency (used for generator activation cost). Unknown currency keys or negative/non-integer balances fail validation. Large balances display compactly (10,000+ as "12K", above 1,000,000 as "3M"); stored values are never abbreviated.

## Order Definition

| Field | Rule |
| --- | --- |
| `id` | Stable unique string |
| `requester_role` | Non-empty placeholder role |
| `required_items` | Map of known item IDs to positive quantities |
| `reward_currency_id` | Known currency key |
| `reward_amount` | Positive integer |
| `replacement_order_id` | Optional known order or `null` |

All orders use the placeholder requester role `Visitor`. The shipped test chain is a hypothesis pending director approval:

1. `moonflower_first_request`: Bloom × 1 → 4 `bronze_marks`
2. `moonflower_second_request`: Sprout × 2 + Bloom × 1 → 3 `silver_marks`
3. `moonflower_third_request`: Bloom × 3 → 1 `gold_marks`, with no replacement order

## Order State

- `active_order_id`: known order ID or `null`
- `completed_order_ids`: unique known order IDs; never contains the active order

Fulfillment removes exactly the required quantity of each required item, taking the first matching cells in row-major order, and fails as a whole (no removal, no reward) if any required item is short.

## Player Progress

Preserve `milestone_completion` and `badge_awarded`. New economy and order state are committed in the same snapshot.

## Save Snapshot Format 2

Exact top-level fields:

- `format_version`: integer `2`
- `generation`: nonnegative integer
- `board`: valid board data
- `progress`: valid progress data
- `generator`: valid generator state
- `orders`: valid order state
- `economy`: valid economy state
- `integrity`: SHA-256 algorithm and digest metadata

Unknown fields and executable objects are rejected.

## Format 1 Migration

For a validated format 1 snapshot:

1. Preserve `board`, `progress`, and `generation`.
2. Add the initial in-board Moonflower generator at the first empty board cell. If the board is full, migration is rejected without overwriting existing items.
3. Add economy state with 0 bronze, silver and gold marks.
4. Add order state with the initial bloom order active.
5. Set format version to 2.
6. Recalculate integrity.

The migration must not invent milestone, badge, order-reward, or currency history.

## Transaction Rules

1. Stage clones of board, progress, generator, order, and economy state.
2. Apply one gameplay action to the staged state.
3. Reject if save state is failed, queue capacity is exhausted, or validation fails.
4. Validate the complete staged state.
5. Append one snapshot with the next generation.
6. Commit live state only after snapshot construction succeeds.

Order fulfillment and currency rewards are one transaction. Retrying a failed snapshot replays the same transaction and cannot construct a second reward.
