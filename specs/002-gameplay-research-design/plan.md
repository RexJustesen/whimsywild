# Implementation Plan: Gameplay Research and Design Blueprint

**Branch**: `main` (no feature branch was created) | **Date**: 2026-12-13 | **Spec**: [spec.md](spec.md)

**Input**: Research and design feature specification; user specifically requested a plan for investigating the supplied Gossip Harbor APK with REA MCP.

## Summary

Produce an evidence-traceable research and design package for the supplied Android APK and the existing Whimsywild project. Set up REA's pinned JADX/JDK prerequisites and Apktool resource decoding; use Android Studio's existing API 37 AVD for runtime work after checking its ABI. The user authorizes starting this emulator. REA's ADB interface does not provide Android touch input or split-set installation, so use the Android SDK's `adb install-multiple` only for the complete, compatible base-plus-split set on the isolated AVD. Do not use a physical/personal device, install only the base APK, or claim runtime verification without an observed session. Translate substantiated findings into original, director-reviewable Whimsywild proposals and testable future requirements. This feature changes documentation only; it does not change Whimsywild gameplay, assets, scenes, or player data.

## Technical Context

**Current execution (2026-12-13)**: Approved JADX 0.8.0 and the existing
hash-matched package remain verified; no installation occurred. Software graphics
recovered startup. Continued research verified pair merges, a producer move and
one assisted activation/output with a displayed net energy decrease. Further
input is unreliable/policy-blocked. TextAsset framing is parsed, not contents.
All eight areas remain partial. D011/MGR016 record the director-requested producer
loop; exact original content/economics remain unapproved and implementation is
outside this feature.

**Public-source extension (2026-12-13)**: Research official product/store and
platform guidance, fan item/story/event documentation and selected player
reviews. Record source authority, retrieval date, indexing/access limits and
sample bias in E042-E060. Use reported rules to choose tests, not to claim
runtime verification or import balance/art/story. No new tools/installs needed.

**Saved-source extension**: Read the five director-provided fan-wiki HTML
fragments under `docs/references/` as inert text, preserving originals. Record
hashes and source lines in E061-E075; distinguish detailed descriptions from
link directories and retain missing-subarticle/version/runtime caveats.

**Language/Version**: N/A for this documentation feature. The game baseline is Godot 4.8 stable/GDScript; no game code is changed.

**Primary Dependencies**: Live REA uses the verified JADX 0.8.0 JAR and Android Studio full JDK 25.0.4.1 (`jdk.compiler` present), Apktool 3.0.3 and SDK ADB 37.0.3. Scoped user MCP configuration is recorded in [research.md](research.md). The read-only local Node parser validates selected Unity TextAsset framing; it does not execute scripts or replace REA evidence.

**Storage**: Research artifacts are Markdown files under this feature directory. Source APKs remain at `C:\rea-targets\gossip-harbor\`; do not modify or redistribute them. Evidence references include file identity and SHA-256 where available.

**Testing**: Documentation review against the spec/checklist, evidence IDs, categories, requirement dependencies and links; validate the local parser with original synthetic cases. Reference startup observation is research evidence. No Whimsywild gameplay test, export or platform certification is claimed.

**Target Platform**: Windows workstation and existing isolated API 37 AVD.
Some permitted foreground drags work; taps/further input remain unreliable or
blocked. Use Computer Use for UI and respect its guards; no shell/focus bypass.
Reference execution is not Godot Android validation.

**Project Type**: Research and design documentation for an existing Godot mobile game; no executable or service is added.

**Performance Goals**: N/A. Research completion is judged by evidence coverage, traceability, and honest limitation reporting rather than speed.

**Constraints**:

- The supplied files are `base.apk` (195,918,711 bytes; SHA-256 `F0CA8D9E254D7B427F323F248AEA9188748899F7E43509EEF8BBC16B122CD488`) and `split_config.arm64_v8a.apk` (26,552,260 bytes; SHA-256 `128B116FE4E23D301155234FDEA62B6D8844B61E283DEA2136AA3A01879D799A`). Hashes identify the files inspected; they do not establish package identity, authenticity, completeness, or behavior.
- REA's static Android provider does not execute the APK, combine split APKs, verify signatures, provide complete resource-table semantics, analyze native libraries, or observe runtime behavior. Apktool decoded the base/split with documented page/locale limits.
- REA ADB can inspect device/package state, capture individual screenshots, and read logs. Its install operation accepts one APK and it does not expose Android UI input. Use Android SDK `adb install-multiple` for the supplied package set only after confirming the isolated AVD supports the required ABI.
- Use only high-level functional observations for original design. Do not copy or include proprietary source, expressive content, characters, dialogue, art, or production-ready game screenshots/assets.
- The user authorizes starting the existing Android Studio `Medium_Phone` API 37 AVD. Any APK installation is confined to that isolated emulator, after verifying the package identity and ABI, and must install the complete base-plus-split set. Never install to a physical/personal device, use an account, intercept network traffic, or change the Whimsywild project/player data. If the emulator is incompatible or installation is not safely supported, stop and document the limitation.
- Do not invent reference values or present economy hypotheses as measured facts. Major design/economy recommendations remain proposals until director approval.

**Scale/Scope**: One supplied base APK and one ARM64 configuration split; eight requested gameplay-research areas; one existing Whimsywild project baseline; six requested research/design documents plus the Spec Kit planning artifacts. No source-code implementation or asset production.

## Constitution Check

| Gate | Before research | After design |
| --- | --- | --- |
| Original 2D Whimsywild vision and approved product identity | Pass: research is for high-level functional learning only. | Pass: original world, characters, art, items, and personality remain distinct; recommendations are proposals. |
| Player-respect: no forced ads, pay-to-win, punitive streaks, or artificial-waiting dependency | Pass: these constraints govern translation and economy analysis. | Pass: economy model excludes real-money purchases and pressure mechanics; unsupported balancing values remain hypotheses. |
| Godot 4/GDScript, local-first, modular, data-driven game | Pass: inspect as the existing baseline only. | Pass: no game implementation or architecture change is authorized by this feature. |
| Art provenance and approval | Pass: no art production or integration. | Pass: any APK visuals used as evidence remain research references and are not game assets. |
| Preserve player data; test before implementation claims | Pass: Whimsywild data unchanged; existing-emulator progress use explicitly approved. | Pass: no wipe/reinstall; source evidence and bounded reference startup trial are distinguished from unperformed Whimsywild validation. |
| Creative-director approval of major game/economy decisions | Pass: research may form recommendations but does not approve them. | Pass: proposals carry explicit approval status and are not treated as final design. |

No constitutional exception is requested. The user authorizes starting the existing isolated AVD. Install the complete APK set only after static package identity and AVD ABI compatibility are checked; never use a physical/personal device, overwrite an existing package, or bypass a blocked install or interaction route.

## Project Structure

### Documentation (this feature)

```text
specs/002-gameplay-research-design/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── apk-investigation-report.md
├── gameplay-systems-breakdown.md
├── original-game-vision.md
├── economy-and-balance-specification.md
├── existing-project-gap-analysis.md
├── master-gameplay-requirements.md
└── checklists/
    └── requirements.md
```

`contracts/` is omitted: this documentation feature exposes no new external interface or executable contract. `tasks.md` is produced by `/speckit-tasks`, not by this plan.

### Existing project and external research source (read-only for this feature)

```text
project.godot
scenes/main.tscn
scripts/game/                 # board, catalog, progression, and session
scripts/persistence/          # local save snapshot and recovery
scripts/ui/                   # board, input, feedback, and recovery UI
data/                          # current Moonflower item definitions
tests/                         # existing gameplay and persistence tests
docs/PRODUCTION_STATUS.md
docs/ART_BIBLE.md
docs/ASSET_REGISTER.md
C:\rea-targets\gossip-harbor\base.apk
C:\rea-targets\gossip-harbor\split_config.arm64_v8a.apk
```

**Structure Decision**: Keep every new feature deliverable in its Spec Kit feature directory. Treat game source, current design documents, and APKs as read-only inputs. Record REA evidence identifiers, source file hashes, timestamps, tool/provider identity, and coverage limits in the research report.

## Investigation and Documentation Sequence

1. **Confirm source and tool readiness**: Recheck both APK hashes. Verify the existing Android Studio JDK, install the REA-required JADX artifact and Apktool from their official releases with published digest checks, configure the REA process environment, and verify both provider clients. Start the existing API 37 AVD as authorized and record its ABI before deciding whether runtime installation is possible.
2. **Inventory static evidence**: Where the provider is ready, inspect package/manifest declarations, permissions, components, class and resource counts, and targeted class/method/reference evidence related to the eight requested gameplay areas. Treat static code/string/manifest evidence as clues, not proof of live player-facing behavior. Do not copy decompiled source into the report.
3. **Gate runtime evidence**: Use only the authorized isolated AVD and record its ABI/display/build characteristics. If compatible, install the complete supplied set with Android SDK `adb install-multiple`; do not use REA's single-APK install operation or install only the base. Use emulator-window interaction for player actions and REA for screenshots/device/log evidence. If compatibility or interaction is unavailable, mark runtime-only questions unknown and specify the follow-up; do not substitute guesses.
4. **Build the evidence register**: For each research area, record status, claim, source/evidence ID, observed conditions, evidence class (directly verified, inferred, unknown), confidence, dependencies, and follow-up. Distinguish missing evidence from evidence that a system is absent.
5. **Map system relationships and current project**: Describe observed dependencies among board production, energy, resources, orders, progression, events, UI, and engagement. Inspect the existing project source and status documents to classify capabilities as implemented, partial/unverified, or missing; do not modify them.
6. **Translate into an original proposal**: For each substantiated system, recommend adopt/modify/simplify/exclude/invent with player-value rationale and constitution check. Draft the no-microtransaction economy with explicit source/sink flows; include numerical values only when measured or clearly labeled as unvalidated test hypotheses. Mark major direction and economy decisions as awaiting director approval.
7. **Create and cross-check deliverables**: Write the six documents named in the spec. Verify evidence traceability, all eight area statuses, requirement priorities/acceptance criteria/dependencies, links, approval labels, and documentation-only scope. Record unanswered items rather than silently closing them.

## Complexity Tracking

No constitution violations or exceptions. No code, external services, paid tools, or assets are added. Research remains bounded to high-level gameplay behavior and the supplied APK evidence; unavailable static/runtime prerequisites are explicit gates.
