---
description: "Executable tasks for evidence-based Gossip Harbor APK research and original Whimsywild design documentation"
---

# Tasks: Gameplay Research and Design Blueprint

**Input**: [spec.md](spec.md), [plan.md](plan.md), [research.md](research.md), [data-model.md](data-model.md), and [quickstart.md](quickstart.md).

**Tests**: No automated test tasks are requested. Validate this documentation feature with the evidence, coverage, cross-reference, and scope checks in [quickstart.md](quickstart.md).

**Scope**: Documentation and research tooling only. Do not modify Whimsywild gameplay code, scenes, assets, player data, or the supplied APKs. Install tools only in the user-local REA tools directory; use the existing Android Studio AVD and never install the reference game on a physical/personal device.

## Format and Paths

- `[P]` means the task can run concurrently with other tasks marked at the same checkpoint: separate files/artifacts and no unfinished prerequisite.
- `[US1]` through `[US3]` map to the prioritized user stories in [spec.md](spec.md).
- All repository paths are relative to the repository root. External tool/APK paths are absolute Windows paths.
- Use only official tool release sources and verify published digests before running downloaded tools.
- Run static APK inspection before any emulator installation. For runtime, use the whole compatible `base.apk` plus `split_config.arm64_v8a.apk` set on the authorized isolated AVD; never fall back to installing only the base APK.

---

## Phase 1: Setup

**Purpose**: Prepare the free analysis tools, user-local tool storage, and the authorized Android Studio emulator without changing the game project.

- [X] T001 Verify the existing Android Studio JDK at `C:\Program Files\Android\Android Studio\jbr` is a full JDK 17+ with `jdk.compiler`, verify the resolved Android SDK `adb.exe`, and create `C:\Users\rexju\AppData\Local\Whimsywild\REA-tools\`; record actual versions and paths in `research.md` without editing `.mcp.json`.
- [X] T002 [P] Download the official `jadx-headless-mcp-0.7.1-all.jar` from `https://github.com/1013503897/jadx-headless-mcp/releases/download/v0.7.1/jadx-headless-mcp-0.7.1-all.jar` to `C:\Users\rexju\AppData\Local\Whimsywild\REA-tools\jadx-headless-mcp-0.7.1-all.jar`; verify SHA-256 `6e5eacf500b64292bfb73c49797c1958f6ee44646e43e868039ae7feb573ff75` before use.
- [X] T003 [P] Download Apktool `3.0.3` from `https://github.com/iBotPeaches/Apktool/releases/download/v3.0.3/apktool_3.0.3.jar` to `C:\Users\rexju\AppData\Local\Whimsywild\REA-tools\apktool\apktool.jar`, verify SHA-256 `dbf930b076c6b9be08d57c449cacefc3bdd6b71ebd59b3066fc0e1f5b14f9423`, and save the official v3.0.3 Windows wrapper from `https://raw.githubusercontent.com/iBotPeaches/Apktool/v3.0.3/scripts/windows/apktool.bat` as `C:\Users\rexju\AppData\Local\Whimsywild\REA-tools\apktool\apktool.bat`; record the wrapper hash in `research.md`.
- [X] T004 Configure the REA MCP server's launching user environment with `JAVA_HOME=C:\Program Files\Android\Android Studio\jbr`, `REA_JADX_MCP_JAR=C:\Users\rexju\AppData\Local\Whimsywild\REA-tools\jadx-headless-mcp-0.7.1-all.jar`, and `REA_APKTOOL_COMMAND=C:\Users\rexju\AppData\Local\Whimsywild\REA-tools\apktool\apktool.bat`; restart/reload the REA server, verify `inspect_apktool_client`, and record readiness/errors in `research.md` without exposing unrelated environment values.
- [X] T005 Start the existing `Medium_Phone` API 37 AVD from Android Studio Device Manager, use REA ADB to record serial, Android build, display, and ABI in `research.md`, and confirm whether its ABI supports the supplied ARM64 split; do not download another system image or use a physical device if this AVD is incompatible.

---

## Phase 2: Foundational Evidence Records

**Purpose**: Establish the evidence register and coverage statuses that every research and design document will use.

- [X] T006 Create the evidence register and eight-area coverage matrix in `apk-investigation-report.md` using [data-model.md](data-model.md): explicitly represent `Evidence Record.Evidence ID`, `Evidence Record.Claim`, `Evidence Record.Research area`, `Evidence Record.Evidence class`, `Evidence Record.Source`, `Evidence Record.Observation conditions`, `Evidence Record.Confidence`, `Evidence Record.Limitation/follow-up`, and `Research Area.Area ID/name`, `Research Area.Coverage status`, `Research Area.Evidence references`, `Research Area.Limitations`, and `Research Area.Follow-up`; initialize areas as not started and import the already verified APK hashes without claiming APK contents were analyzed.

**Checkpoint**: Tool readiness and evidence-record structure are documented. No reference-game behavior is claimed until it has evidence.

---

## Phase 3: User Story 1 — Understand the Reference Game (Priority: P1, MVP)

**Execution note**: The live server requires JADX 0.8.0, approved and verified; T002/T004's 0.7.1 pins describe historical setup. The bounded T008-T014 research pass is documented with all eight areas partial. Checked research tasks mean the specified bounded/conditional work and limitation records were completed, not that unavailable gameplay rules were recovered. See `apk-investigation-report.md`.

**Runtime adaptation**: T012 concluded its existing-package/no-overwrite branch;
no install occurred. T013's earlier stop/unknown branch is historical. Continued
E031-E041 research verified some foreground drags and one assisted producer
activation. Further input remains unreliable/policy-blocked. No login, purchase,
wipe, reinstall or shell UI bypass. Follow-up research remains open.

**Goal**: Produce a systematic, evidence-linked report of accessible static and runtime gameplay evidence, clearly identifying limitations and unknowns.

**Independent Test**: Review `apk-investigation-report.md`; all eight requested areas have coverage statuses and limitations, every material claim has evidence class/source/confidence, and blocked runtime findings are not presented as observed.

### Research Tasks for User Story 1

- [X] T007 [US1] Use REA `inspect_android_package` on `C:\rea-targets\gossip-harbor\base.apk`; record the package/build identifiers, SDK declarations, permissions, components, class/resource counts, provider versions, evidence ID, and the provider's signature/split-analysis limitations in `apk-investigation-report.md`.
- [X] T008 [US1] Use REA class search, class/method inspection, and reference tracing to investigate board dimensions, cell placement, drag/drop, merge rules, item chains, generators, cooldown/recharge, storage, and energy costs/regeneration; record each bounded finding and evidence reference in `apk-investigation-report.md` without copying decompiled source.
- [X] T009 [US1] Use targeted REA static searches and method/reference inspection to investigate currencies, resource sources/sinks, sales or conversions, energy purchases, orders, quests, reward triggers, progression, unlock gates, and reward pacing; record observed facts separately from inference in `apk-investigation-report.md`.
- [X] T010 [US1] Use targeted REA static searches and resource references to investigate events, event currencies/boards, competitions, daily/login/streak systems, onboarding, menus, inventory, shop, notifications, settings, and session/retention loops; record evidence, unavailable states, and follow-ups in `apk-investigation-report.md`.
- [X] T011 [US1] Use REA `decode_android_resources` with the configured Apktool provider on `C:\rea-targets\gossip-harbor\base.apk` and, where supported, `C:\rea-targets\gossip-harbor\split_config.arm64_v8a.apk`; record locale/resource/string coverage and decoder limitations in `apk-investigation-report.md`, treating static strings as clues rather than live behavior.
- [X] T012 [US1] After confirming package identity and AVD ABI compatibility, install the complete supplied APK set on the authorized `Medium_Phone` AVD with Android SDK `adb install-multiple` using the resolved `adb.exe` and both source paths; check for an existing package first, never overwrite/uninstall it, and record the full package-manager result in `apk-investigation-report.md`. If incompatible or already installed, stop and document the blocker rather than installing only the base.
- [X] T013 [US1] If installation succeeded, or the existing full APK set is hash-matched and explicitly approved for runtime, launch the package on the AVD, navigate only through the Android Studio emulator's user-facing controls, and use REA ADB for bounded logs, device/package state, and individual screenshots; record conditions, evidence IDs, and observed flows in `apk-investigation-report.md`. Do not bypass login, access a personal account, or intercept network traffic; if an interactive control path or required access is unavailable, stop and mark the affected findings unknown.
- [X] T014 [US1] Complete the dated evidence/progress index and unresolved-research register in `apk-investigation-report.md`; assign each of the eight areas its final investigated/partial/inaccessible/not-present-in-accessible-evidence status and ensure every claim follows the evidence and confidence rules in [data-model.md](data-model.md).

**Checkpoint**: The reference investigation is independently reviewable. Static-only or blocked findings remain explicitly bounded.

---

## Phase 4: User Story 2 — Translate Research into an Original, Player-Friendly Vision (Priority: P1)

**Goal**: Explain system relationships and propose original Whimsywild equivalents without copying protected expression or introducing monetization pressure.

**Independent Test**: Review the systems breakdown, vision, and economy documents; each system decision cites evidence or is labeled an original proposal, the no-microtransaction constraints are explicit, and unvalidated figures are hypotheses rather than asserted facts.

### Design Documentation Tasks for User Story 2

- [X] T015 [P] [US2] Write `gameplay-systems-breakdown.md` for each substantiated system, describing player behavior, purpose, cross-system effects, and evidence limits; define each `System Relationship.Relationship ID`, `System Relationship.From/to systems`, `System Relationship.Relationship`, `System Relationship.Evidence references`, and `System Relationship.Status` using [data-model.md](data-model.md), and include a diagram whose legend distinguishes observed, inferred, and proposed links.
- [X] T016 [P] [US2] Write `original-game-vision.md` with core/secondary loops and the proposed merge, orders, progression, events, energy, rewards, and engagement experience; define each `Design Decision.Decision ID`, `Design Decision.Reference system`, `Design Decision.Disposition`, `Design Decision.Player-value rationale`, `Design Decision.Constitution check`, and `Design Decision.Approval status` using [data-model.md](data-model.md), preserving Whimsywild's original world, cast, art, item chains, and personality.
- [X] T017 [P] [US2] Write `economy-and-balance-specification.md` with gameplay-only currency/resource sources and sinks, energy rules, conversions, reward cadence, progression links, balance methodology, example scenarios, and exploit risks; define each `Economy Resource and Flow.Resource ID/name`, `Economy Resource and Flow.Evidence/design status`, `Economy Resource and Flow.Sources and sinks`, `Economy Resource and Flow.Progression relationship`, `Economy Resource and Flow.Value and unit`, and `Economy Resource and Flow.Risk/guardrail` using [data-model.md](data-model.md), excluding real-money purchases, paid premium currency, paywalls, pay-to-win, and unvalidated reference values.

**Checkpoint**: The original vision and economy are reviewable proposals, not director-approved changes.

---

## Phase 5: User Story 3 — Identify Project Gaps and Future Requirements (Priority: P2)

**Goal**: Compare the proposal with the actual project and provide a prioritized, testable requirement roadmap without changing working gameplay.

**Independent Test**: Review the gap analysis and master requirements; each project capability is evidenced and classified, and each future requirement has acceptance criteria, priority, dependencies, rationale, and approval status.

### Planning Tasks for User Story 3

- [X] T018 [US3] Inspect the current `project.godot`, `scenes/main.tscn`, `scripts/game/`, `scripts/persistence/`, `scripts/ui/`, `data/`, `tests/`, `docs/PRODUCTION_STATUS.md`, `docs/ART_BIBLE.md`, and `docs/ASSET_REGISTER.md`; write `existing-project-gap-analysis.md` describing current board/item rules, milestones, persistence/recovery, UI/input, data model, and art gates versus the proposed vision, defining `Project Capability and Gap.Capability`, `Project Capability and Gap.Status`, `Project Capability and Gap.Evidence`, `Project Capability and Gap.Gap/dependency/risk`, and `Project Capability and Gap.Related requirement` using [data-model.md](data-model.md).
- [X] T019 [US3] Write `master-gameplay-requirements.md` with prioritized, player-facing requirements and observable acceptance scenarios derived from evidence, the project gap, and approved constitution constraints; define each `Master Gameplay Requirement.Requirement ID`, `Master Gameplay Requirement.Player need`, `Master Gameplay Requirement.Priority`, `Master Gameplay Requirement.Acceptance criteria`, `Master Gameplay Requirement.Dependencies`, `Master Gameplay Requirement.Rationale/source`, and `Master Gameplay Requirement.Approval status` using [data-model.md](data-model.md), separating approved principles from proposals requiring director approval.

**Checkpoint**: The future roadmap is traceable to research and the inspected Whimsywild baseline.

---

## Phase 6: Polish and Cross-Cutting Validation

**Purpose**: Verify the full documentation package against its specification and preserve the true state of tool/runtime access.

- [X] T020 Cross-check all six deliverables, evidence links, statuses, design decisions, economy flows, project-gap classifications, and requirement dependencies against `spec.md`, `research.md`, `data-model.md`, and `quickstart.md`; verify no placeholder claims, broken Markdown links, copied source/assets, gameplay/code/scene changes, or unrecorded APK/device mutations, then update the final progress state in `apk-investigation-report.md`.

**Validation outcome**: Six documents present; feature links valid; 30 evidence IDs, 8 partial areas, 10 relationships, 10 decisions, 4 resources, 9 baseline records and 15 acyclic requirements checked. Three local parser synthetic checks passed; H001 arithmetic checked. No Whimsywild tests/export/platform certification performed. No hooks file exists. Archive closed and 75 REA records checkpointed before reset. All checked tasks describe this bounded documentation pass; U001-U006 and director approvals remain open.

---

## Dependencies and Execution Order

### Continued director-requested producer research

The prior checkmarks describe the earlier bounded pass, not complete reverse
engineering. These follow-up tasks resume its runtime/documentation work:

- [X] T021 [US1] Inspect the current board after interrupted actions; investigate
  supported merges, producer movement and activation, recording before/after
  cells/balances and assistance. Stop on unavailable permitted input without
  bypassing guards. Record E031-E041 and remaining unknowns in the report.
- [X] T022 [US2] [US3] Update the six deliverables and planning/status records
  with verified findings and the explicitly requested original producer loop
  D011/ER005/B010/MGR016. Keep exact content/economics unapproved and game
  implementation/assets outside this feature.
- [X] T023 Cross-check updated evidence IDs, links, required fields and acyclic
  requirement dependencies; preserve REA state in a new checkpoint and report
  actual runtime coverage/remaining limitations.

Dependencies: T021 follows the existing verified runtime setup. T022 depends on
T021; T023 depends on T022. Research is still partial even when these bounded
follow-up tasks are checked.

Continued-pass outcome: 41 evidence records, eight partial areas, 14 relationships,
11 decisions, five resources, 10 baseline records and 16 acyclic requirements
checked. Quality checklist remains 16/16. REA saved 75 records / 18665477 bytes to
`gossip-gameplay-observations-006.json` before reset. Runtime assistance and
input-policy limitations are explicit; no full gameplay or Godot certification.

### Public-source follow-up requested by the director

- [X] T024 [US1] Search/read official product/store/editorial documentation,
  unofficial item/generator/story/event guides and player reviews/discussions.
  Record source authority, dates, access limits and sampling caveats; avoid
  bypassing blocked sites, accounts, copied expression or unverified tuning.
- [X] T025 [US2] Update the existing evidence report and related design/planning
  documents with E042-E060 and research implications. Separate published claims,
  player opinions, runtime facts and original proposals; preserve approval gates.
- [X] T026 Validate new evidence/source references, record fields, internal links,
  requirement dependencies and documentation-only scope. Report findings and
  exact limits; no new runtime/REA checkpoint is needed for public web research.

Dependencies: T025 requires T024; T026 requires T025. These tasks extend, rather
than replace, the existing Spec Kit research package.

Public-source validation: 60 evidence records, eight partial areas, 14
relationships, 11 decisions, five resource flows, 10 baseline records and
16 acyclic requirements checked. Internal links, record fields and web URL syntax
passed; access/partial-read limitations remain explicit. Quality checklist
unchanged at 16/16. No gameplay tests claimed. Unrelated untracked
`docs/references/` appeared in final status and was not modified by this pass;
the director subsequently identified it as supplied wiki snapshots.

### Director-supplied HTML follow-up

- [X] T027 [US1] Inventory/hash/read the five supplied HTML articles as inert
  text; inspect relevant complete paragraphs/rows and embedded source metadata.
  Preserve originals and distinguish directories, missing subarticles and
  reported rules from runtime facts.
- [X] T028 [US2] Record E061-E075 with local file/line references, exact hashes
  and caveats; update related research/design notes without importing source
  expression/assets, numeric tuning or new unapproved feature requirements.
- [X] T029 Check snapshot hashes/source lines, evidence fields/IDs, Markdown
  links and requirement dependencies. Remove only owned temporary extraction
  output; report partial coverage and unchanged source files.

Dependencies: T028 requires T027; T029 requires T028. No active HTML execution,
network access, new tooling installation or REA checkpoint is required.

Saved-source validation passed: 75 evidence records, five unchanged snapshot
hashes/sizes, 59 source citations, valid feature links and 16 acyclic requirements.
All eight areas remain partial; the quality checklist remains unchanged.
Owned temporary extraction output removed. User HTML originals preserved;
no runtime/gameplay/artwork changes or gameplay-test claims.

### Original phase dependencies
```text
Setup (T001-T005) → Evidence foundation (T006) → US1 evidence collection (T007-T014)
→ US2 original design (T015-T017) → US3 project gaps and requirements (T018-T019)
→ Cross-document validation (T020)
```

- **Setup**: T001 precedes tool downloads and emulator startup. T002 and T003 can run concurrently after T001. T004 requires both tool artifacts. T005 verifies the existing AVD.
- **Foundational**: T006 requires completed tool/readiness records and blocks all story work.
- **User Story 1 (P1)**: T007-T014 are sequential because each stage narrows the target and updates the same evidence report. Emulator installation/runtime tasks are conditional on successful static identity, ABI compatibility, and a working user-facing interaction path; blocked results are recorded rather than bypassed.
- **User Story 2 (P1)**: Depends on the US1 evidence report. T015, T016, and T017 write separate documents and can run in parallel.
- **User Story 3 (P2)**: Depends on the US2 vision and evidence. T019 follows T018 because the master requirements must map to the documented project gaps.
- **Polish**: T020 follows all desired stories.

### Parallel Opportunities

- After T001: T002 (JADX release) and T003 (Apktool release) can run concurrently because they produce separate tool files and verify separate published digests.
- After T014: T015 (systems breakdown), T016 (original vision), and T017 (economy specification) can run concurrently because they write separate documents and consume the same completed evidence package.
- No APK-report tasks are marked parallel because they update one shared evidence report.

## Implementation Strategy

### MVP First — User Story 1

Complete setup and evidence-register tasks, then produce the APK investigation report. Review the report independently to verify all eight categories have evidence status and honest limitations. If tool setup or runtime prerequisites fail, the MVP report still records blockers and unresolved questions without implying that the APK was fully analyzed.

### Incremental Delivery

1. Complete setup and evidence foundation.
2. Complete US1 evidence investigation and review its independent test.
3. Complete US2 system relationships, original vision, and no-microtransaction economy.
4. Complete US3 project gap analysis and master requirements roadmap.
5. Run T020 and leave any inaccessible systems or unapproved director decisions explicitly open.
