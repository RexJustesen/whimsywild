# Gameplay Contracts

This feature is internal to the Godot process. These contracts describe the module and UI behavior as implemented.

## Item Catalog (`scripts/game/item_catalog.gd`)

```text
load_from_file(path) -> bool
load_definitions(raw_definitions) -> bool
has_item(item_id) -> bool
get_definition(item_id) -> Dictionary          # id, display_name, tier, next_id, kind
get_all_definitions() -> Array[Dictionary]
is_generator(item_id) -> bool
next_item_id(item_id) -> String                # "" when terminal or unknown
can_merge(item_id) -> bool                     # false for generators and final tiers
```

Rejects unknown, duplicate, cyclic, converging, and non-consecutive-tier chains and malformed generators. A rejected load leaves no partial definitions and sets `error_message`.

## Board and Rules (`board_state.gd`, `board_rules.gd`)

```text
BoardState.remove_item_at(x, y) -> String        # removed item ID, or "" with error_message
BoardState.find_item_positions(item_id) -> Array[Vector2i]   # row-major
BoardState.first_empty_position() -> Vector2i    # (-1, -1) when full

BoardRules.produce_item(item_id) -> Dictionary   # places one item in the first empty cell
BoardRules.has_empty_cell() -> bool
BoardRules.drop(source, target) -> Dictionary
BoardRules.discard(position) -> Dictionary
```

Action dictionaries contain `status`, `message`, `position`, and `item_id` as applicable. Statuses: `generated`, `moved`, `merged`, `discarded`, `board_full`, `cancelled`, `rejected`. A generator can be moved to an empty cell, but cannot be merged, dropped onto, or discarded.

## Generator Catalog and State

```text
GeneratorCatalog.load_from_file(item_catalog, path) -> bool
GeneratorCatalog.load_definitions(raw_definitions, item_catalog) -> bool
GeneratorCatalog.get_definition(generator_id) -> Dictionary
GeneratorCatalog.default_generator_id() -> String
GeneratorCatalog.generator_for_board_item(board_item_id) -> String

GeneratorState.initialize(generator_catalog) -> bool          # unplaced, active = false
GeneratorState.place_on_board(board, item_catalog, generator_catalog) -> Dictionary  # ok, position, error
GeneratorState.load_data(raw_state, generator_catalog = null) -> bool
GeneratorState.check_board(board, item_catalog, generator_catalog) -> String   # "" when consistent
GeneratorState.find_position(board, generator_catalog) -> Vector2i
GeneratorState.activate(generator_catalog, rules, economy, position = (-1,-1)) -> Dictionary
GeneratorState.advance_time(seconds)                          # transient cooldown countdown
GeneratorState.to_data() -> Dictionary
```

`activate` returns the placement result with status `generated` (plus `generator_position`), or `board_full`, or `rejected` (generator absent, wrong cell, recharging, or unaffordable). Nothing is mutated unless the status is `generated`, and the generator remains on the board.

## Order Catalog and State

```text
OrderCatalog.load_from_file(item_catalog, path) -> bool
OrderCatalog.load_definitions(raw_definitions, item_catalog) -> bool
OrderCatalog.get_definition(order_id) -> Dictionary
OrderCatalog.initial_order_id() -> String

OrderState.initialize(order_catalog) -> bool
OrderState.load_data(raw_state, order_catalog = null) -> bool
OrderState.fulfill(order_id, order_catalog, board, economy) -> Dictionary
OrderState.to_data() -> Dictionary
```

`fulfill` returns `fulfilled`, `missing_items` (with a `missing` map), `already_completed`, or `rejected`. The board, economy, and order state change only on `fulfilled`; callers pass staged copies.

## Economy State

```text
EconomyState.load_data(raw_state) -> bool
EconomyState.get_balance(currency_id) -> int
EconomyState.grant(currency_id, amount) -> bool     # positive amounts of known currencies only
EconomyState.can_afford(currency_id, amount) -> bool
EconomyState.spend(currency_id, amount) -> bool     # never goes negative
EconomyState.to_data() -> Dictionary
```

Negative or non-integer balances, unknown currencies, and balances above `MAX_BALANCE` are rejected; a rejected load or grant leaves the state unchanged.

## Game Session (`session.gd`)

```text
configure(item_catalog, store, generator_catalog = null, order_catalog = null)
start_new_game(confirmed, board_width, board_height) -> Dictionary
activate_generator(position = (-1,-1)) -> Dictionary   # generate_seed() is an alias
drop(source, target) -> Dictionary
discard(position, confirmed) -> Dictionary
fulfill_order(order_id, confirmed) -> Dictionary
advance_time(seconds)
process_next_save() -> Dictionary
retry_save() -> bool
choose_candidate(candidate_id) -> Dictionary
board_data() / progress_data() / generator_data() / order_data() / economy_data() -> Dictionary
balance(currency_id = "bronze_marks") -> int   # also "silver_marks", "gold_marks"
active_order_id() -> String
quit_warning() -> Dictionary
```

Every accepted action stages clones of all five state objects, applies the action, validates the result, and queues exactly one snapshot. Accepted results have status `saving` with the underlying result under `action`. Actions are refused (and nothing changes) while a save has failed, the initial state is unconfirmed, or the 32-snapshot queue is full (`queue_full`).

## Save Snapshot (`save_snapshot.gd`)

```text
create(generation, board, progress, generator, orders, economy, item_catalog) -> Dictionary
validate(snapshot_data, item_catalog) -> Dictionary   # ok, snapshot, source_digest, migrated, error
from_json(json_text, item_catalog) -> Dictionary
to_json(snapshot_data) -> String
set_content(generator_catalog, order_catalog)         # share validated definitions
```

`validate` accepts format 2 exactly. A format 1 snapshot is verified against its own digest and migrated deterministically in memory (generator placed at the first empty cell, initial order, zero balance); a full board rejects the migration without overwriting anything. `source_digest` is the digest stored in the file, which is what commit records refer to.

## UI Contracts

- The generator is a board cell. Tapping it (press and release on the same cell) activates it; dragging it moves it. It is never a separate button.
- Order panel: names the requester role, the required items and quantities, the reward, and the balance as `saved` or `pending`.
- Fulfill button: enabled whenever play is ready and a request is active. Pressing it without the items explains what is missing and changes nothing.
- Discard is disabled while the generator is selected.
- Feedback text names each outcome in words (generated, moved, `MERGE!`, `NOT MERGED`, `NOT YET`, `REQUEST COMPLETE!`, `BOARD FULL`, cancelled), never color alone.
- Save status: `PROGRESS SAVED LOCALLY`, `SAVING - NOT CONFIRMED`, `SAVE FAILED - RETRY OR QUIT`, or `PROGRESS NOT YET AVAILABLE`.
- Recovery dialogs keep candidate states separate and never label one latest or older without evidence.
