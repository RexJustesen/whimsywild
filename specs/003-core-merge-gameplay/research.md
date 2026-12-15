# Phase 0 Research: Core Merge Gameplay

## Decision 1: Use an original in-board seed generator

**Decision**: Replace the external `GENERATE SEED` control with an original in-board `moonflower_generator` board item. It remains in a board cell, moves like an eligible item, activates to create one seed in a valid empty cell, and uses data-defined state.

**Rationale**: The generator is already tested and integrated with board state. Converting it into an in-board mergeable producer would expand scope and add art/content decisions not needed for the core loop.

**Alternatives considered**:
- External control: rejected because the requested core experience is a persistent in-board producer.
- Reference-game identity or artwork: rejected; only the general interaction pattern is used.

## Decision 2: Add save format 2 with format 1 migration

**Decision**: Introduce format 2 and migrate validated format 1 snapshots by adding default generator, zero soft-currency, and initial order state.

**Rationale**: The existing exact-field validator rejects unknown fields, so silently editing format 1 would break existing saves or tests.

**Alternatives considered**:
- Sidecar data: rejected because atomicity across board, economy, and orders could break.
- Unknown fields without migration: rejected because it conflicts with exact-field validation.
- Format 1-only storage: rejected because it cannot durably represent the new state.

## Decision 3: Use separate state modules

**Decision**: Add `GeneratorState`, `OrderState`, and `EconomyState` modules with `load_data`, `to_data`, and explicit transaction methods.

**Rationale**: The existing architecture separates board and progress state. Equivalent separation keeps validation, testing, and migration manageable.

**Alternatives considered**:
- Store new fields directly in `GameSession`: rejected because validation and transactions become harder to test.
- Rewrite `GameSession` around a generic framework: rejected because its queue/recovery implementation is working.

## Decision 4: Stage all gameplay transactions

**Decision**: Clone board, progress, generator, order, and economy state for each action, validate the complete result, and append exactly one snapshot.

**Rationale**: This prevents partial mutations, duplicate rewards, or unconfirmed UI success.

**Alternatives considered**:
- Mutate live state before scheduling a save: rejected because save failure could expose unprotected state.
- A combined generic state object: rejected while focused modules are sufficient.

## Decision 5: Use a temporary three-request chain with tiered marks

**Decision**: Model a chain of three "Visitor" requests: Bloom × 1 → 4 bronze marks; Sprout × 2 + Bloom × 1 → 3 silver marks; Bloom × 3 → 1 gold mark. The currency is just "marks" with bronze, silver and gold tiers (director direction). These are implementation/test hypotheses, not final economy approval.

**Rationale**: It provides a deterministic, reachable, fully testable reward chain that exercises every tier, multi-item requests and replacement orders.

**Alternatives considered**:
- Other request quantities or currency values: deferred pending director approval.
- Tier conversion (e.g. bronze to silver): deferred; not needed for this milestone.
- No currency: rejected because this milestone requires an initial reward foundation.

## Decision 6: Fulfill with deterministic item removal

**Decision**: Remove exactly the configured required quantity from matching occupied board cells and grant the reward once.

**Rationale**: It is deterministic and requires no per-item inventory selection in the first implementation.

**Alternatives considered**:
- Player-selected item instances: deferred because equivalent items have no existing inventory UI.
- Remove every matching item: rejected because it can consume more than the order requires.

## Decision 7: Defer excluded systems and future producer upgrades

**Decision**: Defer inventory, generator component chains and upgrades beyond the initial level, estate projects, character systems, and seasonal events.

**Rationale**: They are future feature-sized systems and are excluded by the specification.

## Decision 8: Generalize the item catalog instead of hardcoding three IDs

**Decision**: The item catalog now validates any number of chains plus an optional `generator` item kind, rather than requiring exactly the three Moonflower IDs. Shipped data still holds only the Moonflower chain and its generator.

**Rationale**: The in-board generator must be a catalog item, and the director asked that the merge system not be hardcoded around one chain. Generic validation (consecutive tiers, no cycles, no converging chains) preserves every previous rejection case.

**Alternatives considered**: Keeping the three-ID check and special-casing the generator was rejected because it would have to be removed again for the second chain.

## Decision 9: Derive the generator's cell from the board

**Decision**: The saved generator state records identity, level, cooldown, and an `active` flag, not a coordinate. Snapshot validation requires the board to hold exactly one matching generator item when active and none when inactive.

**Rationale**: A stored coordinate can drift from the board whenever the generator is moved. Deriving it makes drift impossible, and the validation rule turns accidental duplication or loss of the generator into a load error.

## Decision 10: Match commit records to the stored digest during migration

**Decision**: A migrated snapshot is a new format 2 value with a new digest, but commit records were written against the format 1 file. Validation therefore also returns the stored `source_digest`, and the save store matches commits against it.

**Rationale**: Without this, every existing save would look like a valid snapshot with no valid commit and trigger a recovery prompt or load failure.

## Decision 11: Refresh the order panel only when its inputs change

**Decision**: The panel text is rebuilt only when the session state, pending flag, balance, or active order changes.

**Rationale**: The status refresh runs every frame, and rebuilding strings and duplicating definitions that often is avoidable allocation on Android.
