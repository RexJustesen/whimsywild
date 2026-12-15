# Future Content and Scope

**Status: APPROVED canon (director, 2026-12-15); generated from data/ on 2026-12-15.**

What the bible deliberately leaves open, where story can grow after launch, the boundaries new content must respect, and what is explicitly excluded because it is not ready for approval (FR-029, FR-030, SC-010). Sources: [story.md](story.md), [relationships.md](relationships.md), [glossary.md](glossary.md), [`data/`](../../data/), [`specs/004-worldbuilding-bible/spec.md`](../../specs/004-worldbuilding-bible/spec.md).

## 1. Deliberate unresolved mysteries

No authored scene may present these as answered. Resolving one is a creative-director decision and needs its own specification.

| # | Mystery | What the canon already says | Where it surfaces |
| --- | --- | --- | --- |
| 1 | Who planted the first Wayroot? | The Night Visitor's lantern bears a crescent-and-leaf mark older than anyone's records. | `night_visitor` record (`distinguishing_features`, `development`: "the lantern's mark remains a mystery"); Starfall |
| 2 | Are there more than six doors? | The Wayroot has branches with no gate yet. | After the finale ([story.md](story.md)) |
| 3 | What does a Wayroot want? | It seems to like Wick. | [story.md](story.md) |
| 4 | Why do moonflowers remember sound? | Thessaly has a theory involving a very patient moon. Dr. Ione's motivation is to find out. | `nursery_opening_01`, `nursery_loft_opens` |
| 5 | Who keeps the First Seed? | "A seed needs a keeper" ([story.md](story.md)). The data does not name a keeper. | Starfall (placeholder scene `starfall_finale`) |

Threads that are intended to resolve (and so are not "open"): where Thessaly is, what the Night Visitor is, why the Wayroot stopped blooming. See [chapters.md](chapters.md) for the reveal order. Several of these resolve only in placeholder scenes; the full scenes are not authored.

## 2. Post-launch story opportunities

Proposals that continue canonical lore. None is approved content; each needs a specification, director approval and, for art, the pending-approval gate.

| Opportunity | Built from | Notes |
| --- | --- | --- |
| A seventh door | Mystery 2 (branches with no gate) | Would be a new dimension; the glossary and [differentiation.md](differentiation.md) rules apply (unique palette, silhouette vocabulary, inhabitants and mechanic). Requires the director to decide to answer mystery 2. |
| Wick's new ledger | `wick_candlewhisk` development: closes the old ledger and opens a new one | Stories of the Nursery after the main arc: visitors, a Nursery that is "complete but never finished" ([nursery-progression.md](nursery-progression.md)). |
| Thessaly as teacher | [story.md](story.md): she stays to teach rather than take the Nursery back | Stories using her established footnote voice. |
| Dr. Ione's research | `ione_quillfern` development: from observer to research partner | A thread on moonflower memory that must not answer mystery 4 without approval. |
| Fitch's trades | `fitch_magpiestraw` history and development: drifts between worlds trading curiosities; from pedlar to trusted supplier | Visits built around his stock; Wick's weakness for shiny things is an established comic hook. |
| Deeper dimension chapters | Each planned dimension's local problem ([chapters.md](chapters.md)); the dimension documents propose three chapters per dimension | The data holds one placeholder finale scene per planned dimension. |
| Rare variants and keepsakes | `collectibles.json` pattern; planned collectibles in the dimension documents | Add to collection pages without touching merge chains. See [BOTANICAL_ENCYCLOPEDIA.md](../BOTANICAL_ENCYCLOPEDIA.md). |

## 3. Seasonal story opportunities

Seasonal content continues the canon and never gates permanent progression (spec assumption; constitution: "Missing an event MUST NOT punish permanent progression").

Rules for any seasonal story:

- No upgrade, dimension unlock, Keystone, quest or order in the permanent data may require a seasonal item, scene or event. Today none does.
- A seasonal scene may be a visit from an existing character or a short trip to a Wayroot branch, and must keep the tone rules (no villain, no peril, no cruelty).
- Seasonal events must not resolve the deliberate mysteries above.
- How a missed seasonal story is archived or replayed is a later product decision; it must not affect permanent progression either way.

Hooks already in the canon that suit a seasonal treatment:

| Hook | Source |
| --- | --- |
| The Emberwild Harvest Festival and its borrowed recipe | `emberwild` `world_history`; Tilly and Brannoch |
| A festival necklace and kite-flag convoys | Luminara and Cloudmere dimension documents (proposals) |
| Dusk lamps in the Gateway Room | `nursery_wayroot_wakes`; the Night Visitor |

## 4. Future content boundaries

- Six dimensions (`verdant_hollow`, `cloudmere_isles`, `luminara_deep`, `emberwild`, `shimmering_expanse`, `starfall_gardens`) plus the Nursery hub. A seventh needs director approval.
- One Waygate per dimension. The word is "dimension" in data; "realm" and "world" are prose only.
- IDs never change; display names may. New names must pass the originality test (T126) and must not come from a reference game.
- Strictly 2D art. Character appearances, names and designs are approved canon as of 2026-12-15; replacing or changing an approved design needs the director.
- No new characters, plants, scenes or dialogue are implied by this bible beyond what is in `data/`. Proposals in the dimension documents (extra chapters, quests, items, collectibles) are not data until authored and validated.
- Every new asset goes to `art/pending-approval/<batch>/` and waits for explicit approval.
- Story guardrails: no villain, no on-screen death or peril, problems solved by cooperation and an excellent plant, humor from voices and situations.

## 5. Explicit exclusions (not ready for approval)

| Excluded | State | Consequence |
| --- | --- | --- |
| Exact final palette values | The working palette in [ART_BIBLE.md](../ART_BIBLE.md) (v0.1) and the per-character and per-dimension swatches are working values, not a locked brand identity. | Do not treat any hex value as final; record revisions in the Art Bible and asset register. |
| Generated-art rights | Every asset in `data/assets.json` has `license_status: unreviewed`; the rights review is task T131. | No claim of commercial-use clearance. Hand-finishing and review are still open. |
| Android | Windows is the only platform with execution evidence; Android export and device or emulator tests have not been run ([PRODUCTION_STATUS.md](../PRODUCTION_STATUS.md)). | Mobile readability checks in this bible are targets (96 px), not results. |
| Economy amounts | Every Marks cost and reward in the data and docs is a placeholder; the reachability tests (T110 to T112) tune them. In the current data the gold Marks costs of the upgrades exceed the authored gold supply. | Do not publish Mark amounts as final. See [continuity-notes.md](continuity-notes.md). |
| Planned-dimension content | Only placeholder finales exist; no quests, orders, merge chains, species records, collectibles or art for dimensions 2 to 6. | Documented as planned, not as built. |
| Character art | Only Wick has registered (planned) portrait and sprite asset IDs; the other 16 characters have none. | Model sheets are needed before production art. |
| Whistlevine stage art | No stage assets or `growth_stage_ids`. | Pending-approval batch needed. |
| Third-party artwork and reference games | Not used as source art or for names. | Reference wikis under `docs/references/` are analysis material only. |
