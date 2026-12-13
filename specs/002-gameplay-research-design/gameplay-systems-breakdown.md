# Gameplay Systems Breakdown

**Date**: 2026-12-13  
**Status**: Bounded reference analysis plus original Whimsywild proposals.  
**Sources**: [Evidence report](apk-investigation-report.md), [vision](original-game-vision.md), [project baseline](existing-project-gap-analysis.md).

## What the reference investigation establishes

The inspected APK is a Unity application with IL2CPP metadata and Lua-named TextAssets (E007-E013, E027-E029). Startup renders a loading screen and, after the software-graphics cold boot, an introduction (E020, E026). The separate Game process previously crashed in the emulator Vulkan path (E023). These are packaging/startup facts, not a recovered gameplay architecture.

The continued pass verified a visible 7x9 board, two pair merges and movement of
a level-4 producer (E031-E033/E038). One user-assisted activation produced a new
chain item in an empty tile while retaining the producer (E036), with a displayed
100-to-99 energy change (E037). Exact producer assembly, general costs, output
distribution and cooldowns remain unknown. A request/reward label is visible,
not fulfilled (E041). All eight areas remain partial.

## Published-source supplement

E042-E060 distinguish official descriptions, Google Play editorial guidance,
indexed fan documentation and player opinions. The official core description
links serving/merging to restaurant restoration and story. Fan guidance reports
coin-funded chores; this orders -> coins -> story/restoration relationship is
**reported**, not observed locally. It does not change R004-R007 into observed
reference relationships or approve Whimsywild economics.

The fan grocery list distinguishes producer-component tiers from the separate
flour/dough product chain (E047-E048). Google Play describes automatic orange-tree
spawning (E045), whereas E036 tested a manual bag activation. Separate production
modes, outputs and placement rules in future original designs.

Official episode/event announcements and reported event families provide
follow-up targets (E043/E051). Selected feedback likes merge/event play but
raises energy, narrative and paid-promotion concerns (E053-E058). See the
[online source/sample ledger](apk-investigation-report.md) for authority, dates,
access limits and disagreements. No published numeric table is validated tuning.

### Saved wiki supplement

The supplied local articles E061-E075 remove the indexed-only limitation for
selected Player Guide and Events descriptions. Energy recovery/cap/refill rules
are now readable reported values (E066-E067), not runtime measurements. Coins,
chores and XP connect in the guide (E068), but no local grant/spend was performed.

Event descriptions distinguish order-fed harvest plots, a map-resource-to-merge
loop, key-gated levels, tool-fed scrolling and preplaced-item merging
(E069-E071). These are separate design candidates, not additional approved
features or observed R004-R007/R008-R009 relationships. Carryover and prestige
state handling vary in the source (E072-E073).

Items/Game Mechanics remain link directories, not full generator/merge tables
(E062-E063/E075). Characters are a partly populated context directory (E065),
not original-game content. See the report's saved-file hashes and source lines.

## Player-facing systems

| System | Reference boundary | Original Whimsywild treatment / purpose | Cross-system effect | Decision |
| --- | --- | --- | --- | --- |
| Merge board and production | A1; E031-E033/E036/E038: pair merges, movable producer, one assisted output; producer creation untested | Preserve Moonflower; add the director-requested original mergeable, tappable in-board producer loop in a separate feature. | Producer fills empty space with merge-chain inputs; merges create useful goals/items. | D001, D011 |
| Energy | A2; E037: one assisted activation's net decrease only | Do not import the reference meter/cost. Proposed ordinary production stays free; optional boosts separate. | Avoids mandatory waiting/purchase dependencies. | D002 |
| Economy | A3; declarations are not observed purchases/resources | Propose one gameplay-earned restoration resource; do not add a premium currency. | Converts completed orders into estate choices, not paid progress. | D003 |
| Orders/objectives | A4; E041: visible request/+12 label, transaction unknown | Propose authored character requests with visible required items, rewards and explicit completion. | Consumes board items and grants restoration resources atomically. | D004 |
| Progression/unlocks | A5; gates unknown | Propose estate projects and chapter milestones that unlock new goals/content. | Gives purpose to orders; new chains must have reachable producers before requests appear. | D005 |
| Events/engagement | A6; activity packaging does not establish events | Propose original seasonal realms with distinct objectives and optional rewards. | Uses reusable board/order logic while keeping event expiry separate from permanent progress. | D006 |
| UI/onboarding | A7; startup/intro only | Propose short playable guidance, visible next goals and clear feedback. Keep current touch/mouse normalization. | Teaches the complete production-to-objective loop rather than depending on dialogue alone. | D007 |
| Retention | A8; longitudinal rules unknown | Propose voluntary return through interesting objectives, discoveries and events. | Provides reasons to return without permanent loss, streak penalties or notification pressure. | D008 |
| Storage | A1/A7; reference storage unknown | Defer a separate inventory until board-pressure playtests justify it. | Avoids premature capacity/currency mechanics; preserve existing confirmed discard meanwhile. | D009 |

## Relationship register

| ID | From / to systems | Relationship | Evidence references | Status |
| --- | --- | --- | --- | --- |
| R001 | Installed package / introduction | The matched installed application reached a rendered introduction after the cold boot. | E019, E025-E026 | observed |
| R002 | Close control / crash-return loop | Startup retry followed by a separate Game-process crash plausibly returns to the surviving splash screen. | E021, E023-E024 | inferred |
| R003 | Production / merge board | Free seeds feed the existing Whimsywild pair-merge chain. | B002-B003 in project baseline | observed |
| R004 | Board / orders | Required items can be deliberately consumed to fulfill requests. | D004; reference behavior unknown | proposed |
| R005 | Orders / restoration resource | Once-only rewards exchange completed item goals for estate progress. | D003-D004 | proposed |
| R006 | Restoration resource / estate projects | Players spend earned marks on visible projects. | D003, D005 | proposed |
| R007 | Estate projects / content | Chapter milestones unlock reachable new goals and chain definitions. | D005, D010 | proposed |
| R008 | Event realm / event objectives | Optional realm objectives provide a distinct session loop. | D006 | proposed |
| R009 | Event objectives / rewards | Optional participation grants explicitly described rewards without threatening permanent progression. | D006, D008 | proposed |
| R010 | Accepted action / persistence | Board and milestone state already enter ordered snapshots together; future orders/resources must extend that transaction. | B004-B006; D010 | proposed |
| R011 | Reference producer / board item | One assisted activation leaves the producer intact and places an output in a previously empty tile. | E033, E036 | observed |
| R012 | Reference production / energy | Displayed energy drops by one across that assisted activation. | E037 | observed |
| R013 | Reference matching items / next tier | Matching flour-chain items become Proofed Dough (Lvl 2) at the target, emptying the dragged source. | E032, E038 | observed |
| R014 | Original producer chain / board production | Merge original components into an in-board producer; deliberate activation generates chain inputs without consuming the producer. | Director direction E035; D011; MGR016 | proposed |

R010's expansion remains proposed. R011-R013 are bounded reference observations,
not general cost/distribution rules. R014's functional direction is requested by
the director; exact original content and economics remain proposals.

## Diagram

Legend: solid arrows are observed; dotted arrows are inferred/proposed and labeled.
The assisted reference activation is separate from Whimsywild's proposed economy.

```mermaid
flowchart LR
  subgraph Reference["Reference: bounded observations"]
    APK["Matched installed package"] -->|R001 observed| Intro["Rendered introduction"]
    Close["Close / startup retry"] -.->|R002 inferred| Crash["Game crash / splash return"]
    Bag["Level-4 producer"] -->|R011 assisted activation| Output["Empty-tile output"]
    Bag -->|R012 observed net decrease| Energy["Displayed energy"]
    Output -->|R013 observed matching pair| Dough["Level-2 item"]
  end
  subgraph Whimsywild["Whimsywild: existing slice plus proposals"]
    Produce["Free seed generation"] -->|R003 observed in source| Board["Pair-merge board"]
    Components["Original producer components"] -.->|R014 proposed realization| Producer["Mergeable tappable producer"]
    Producer -.->|R014 proposed free outputs| Board
    Board -.->|R004 proposed| Orders["Character orders"]
    Orders -.->|R005 proposed| Marks["Restoration marks"]
    Marks -.->|R006 proposed| Estate["Estate projects"]
    Estate -.->|R007 proposed| Content["Reachable new content"]
    Realm["Optional event realm"] -.->|R008 proposed| Goals["Event objectives"]
    Goals -.->|R009 proposed| Rewards["Optional rewards"]
    Orders -.->|R010 proposed extension| Save["Versioned local snapshot"]
  end
```

## Trade-offs and next evidence

Free production reduces paid/waiting pressure but means content and board decisions, not energy scarcity, must sustain interest. Orders can give merges purpose but must not demand unavailable items. Events can motivate return but need bounded content scope and nonpunitive expiry.

Extend the bounded reference facts before asserting complete loops. Before
implementation, specify D011/MGR016 with original content, approved economics and
save migration; D002-D006/D009-D010 still have their separate approval gates.
