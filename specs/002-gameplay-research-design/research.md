# Research: Gameplay Research and Design Blueprint

**Date**: 2026-12-13

**Feature**: [spec.md](spec.md)

## Current execution status - 2026-12-13

### Director-supplied HTML research

- The director identified the untracked `docs/references/` files as supplied
  fan-wiki articles. Inventoried/hashed all five and read them as inert HTML,
  suppressing script/style/SVG/iframe content without executing/fetching it.
  Originals remain unchanged; source hashes/cache metadata are in the report.
- Player Guide text supplies reported energy recovery/cap/refill, coin/chore
  and XP relationships. Events supplies detailed resource/unlock families,
  variant/overlap caveats, coin carryover and prestige-card handling.
- Items is a category/link directory (153 parsed rows including headers), Game
  Mechanics a 20-topic link directory, Characters an incomplete day/role
  directory. They are not complete item-tier or story databases. Missing
  detailed subarticles remain explicit; do not upgrade indexed E047/E048 to
  full locally read grocery/bread tables.
- Added E061-E075 with exact local source-line citations. All statements about
  game rules are reported secondary documentation, not new runtime verification,
  original-game approval or numeric tuning. No REA/network/installation action
  or Whimsywild code/art/data change. User-supplied fragments are not cleared
  for redistribution or asset reuse.
- Validation passed: 75 evidence records, five unchanged snapshot identities,
  59 source citations, feature links and 16 acyclic requirements. Eight areas
  still partial. Temporary extraction output removed; originals preserved.

### Public-source investigation

- User requested online official/unofficial gameplay, items, story and player
  feedback research. E042-E060 and the report's online section preserve sources.
  Directly read the official App Store listing, Google Play starter editorial,
  selected App Store reviews and the beginning of a third-party item catalog.
- Fandom returned 403; Reddit returned challenge HTML; Microfun's product page
  was a JavaScript shell. Public indexed excerpts are explicitly secondary.
  No access bypass, account/login, message or challenge submission attempted.
- Located grocery producer-component documentation, flour/dough entries,
  coin/chore/story guidance, an early-day walkthrough and event categories.
  These are reported rules/structures, not new emulator or APK verification.
- Reviewed contrasting historical praise/complaints about merging, energy,
  story, event deadlines and paid promotion. Small convenience sample only;
  no representative sentiment/rating calculation or proof of hidden drop
  manipulation. Reviewer personal details are not recorded.
- No complete current developer mechanics manual located within this search;
  official product/support/social channels found. This is a bounded search
  limit, not proof that other help does not exist.
- Recommendations reinforce D011 and existing original/player-respect
  constraints. No new economic/creative approval, imported numeric tuning,
  artwork/dialogue/catalog export, code change or additional REA/runtime action.
  All eight research areas remain partial; the previous REA checkpoint is still
  the latest because this pass only researched public sources.
- Validation passed: 60 evidence records, required fields/internal references,
  internal links, web URL syntax and 16 acyclic requirements; eight areas partial,
  quality checklist unchanged at 16/16. No gameplay tests or source-access
  completeness claimed. Unrelated untracked `docs/references/` appeared in
  final status and was left untouched.

### Continued gameplay investigation

- E031-E041 supersede the earlier overall "no controlled gameplay" conclusion.
  The early visible board is 7x9. Genuine foreground drags verified two pair
  merges into Proofed Dough (Lvl 2) and movement of Overflowing Bag (Lvl 4).
- The producer details declare merge-to-upgrade and tap-to-produce. Automated
  taps reported delivery without output; interruptions were respected.
  One minimal user-assisted tap, explicitly confirmed, generated a flour-like
  item at an empty tile while retaining the producer. Energy displayed 100
  before and 99 after; coins 12/gems 0 unchanged. This is one assisted trial,
  not universal tuning or agent-delivered activation.
- The next successful agent merge combined that output with a matching existing
  flour-chain item. Later energy was 100; no cost/recovery period inferred.
  A further dough merge was interrupted, then no_viable_candidate under the
  permitted activation policy. Final re-observation showed both dough items.
  No forced focus, shell input, deceptive drag-as-tap or blind mutation retry.
- The user's requested mergeable, reusable in-board producer is D011/MGR016.
  Exact original identity/component chains/output tables/limits/economics still
  require specification and approval. No Whimsywild code/art/data changed.
- A new unfiltered count-80 crash query returned zero lines; its content ID is
  identical to the earlier empty record. This is not stability certification.
  All eight areas remain partial; full chains, generator assembly, repeated
  outputs/cooldowns, full-board behavior, orders, economy, progression and events
  remain open. The earlier completed tasks do not terminate this resumed work.
- Imported the 75-record REA checkpoint `gossip-research-pass-005.json`.
  Computer Use images and action identifiers are preserved in this private
  session, separately from REA evidence. See report for the bounded ledger.
- Continued-pass checks passed: 41 evidence records, 14 relationships,
  11 decisions, five resource flows, 10 baseline records, 16 acyclic requirements,
  valid links/fields/source citations and unchanged 16/16 quality checklist.
  No hooks file or tracked gameplay/art/data changes; no Godot tests claimed.
  Latest checkpoint:
  `C:\Users\rexju\AppData\Local\Whimsywild\REA-tools\gossip-gameplay-observations-006.json`
  (75 records, 18665477 bytes). REA reset; user-owned emulator left running.

### Earlier bounded documentation pass (superseded where noted above)

- Bounded research pass documented: the six requested deliverables exist. All eight reference areas remain partial; no substantive gameplay rules or reference economy values were recovered. Original vision/economy/requirements are proposals, not a reconstruction. T012 concluded its existing-package/no-overwrite branch; T013 concluded its stop-and-record-unknown branch after both UI routes failed. See U001-U006 in the report.
- New read-only parser recovered version-22 TextAsset framing for Lua_Core, Lua_Config and Lua_Activity. Script fields are 4019776, 2128255 and 5938870 bytes respectively; no contents decoded/executed. E027-E029 record exact offsets/hashes/extraction IDs. Three original synthetic parser checks passed and fixtures were removed.
- The user popped Running Devices into a separate window. Clicks were reported delivered without advancing the introduction; the supported gesture was cancelled by intervening input. E030 records the limitation. No shell input/focus bypass, account access, purchase or data reset was used.
- Software-rendering startup trial succeeded: the user performed the minimum cold boot and launch, reported reaching the playable screen, and Computer Use independently observed the rendered in-game introduction. SDK adb pidof returned Game-process PID 2687; graphics mode remained software. REA crash buffer `ev_4f1eca37659d7646905678da56e000ee5de13dd5d981c39fb01131c751b465b5` returned no lines after this boot. This verifies startup recovery in one trial, not long-session stability or board rules. An intro-skip action was interrupted by active user input and did not execute.
- Startup-loop diagnosis: removing the splash PID filter recovered three crash records for com.mergegames.gossipharbor:Game. Each has SIGSEGV on UnityMain at fault address 0x50, with leading frames in the emulator's vulkan.ranchu.so ResourceTracker::on_vkUpdateDescriptorSets and the ARM64-to-x86_64 Vulkan proxy. Evidence `ev_e7a46077e95f2f681094aa3b3ebc6e2dc9c435f85b7337e4b53bb112e967232a`, crash buffer count 500, complete returned buffer. The user's white-screen/X/reload loop is consistent with the separate game process crashing while SplashActivity survives. Exact underlying defect remains unknown.
- The user approved software graphics and a cold restart. Backed up the existing AVD config to `C:\Users\rexju\AppData\Local\Whimsywild\REA-tools\Medium_Phone-config-before-software.ini` with matching SHA-256, then changed only hw.gpu.mode=auto to hw.gpu.mode=software. A line comparison verified this is the sole config change. No APK or data modification occurred. Official guidance: https://developer.android.com/studio/run/emulator-acceleration.
- The user performed the cold restart after delivered Computer Use menu/Device Manager clicks did not activate their targets. Native window restoration worked. No shell launch/focus/input workaround was used, and no wipe/reinstall occurred. Startup recovery is verified as above; retain the original configuration backup.
- The user approved using the existing emulator copy and updating its game progress instead of reinstalling. `pull_adb_package` returned the full reported base-plus-ARM64 set with no failures and exact hash/size matches to the supplied files; evidence `ev_71bb737f71dcaecd5aa3693eb68310623ad5a425c9fa848452e7af130f1e1609`. No reinstall, uninstall, or data clear occurred.
- The user opened the game after the available icon-click route did not launch it. Computer Use observed loading (51.0%, then 99.5%) and a V4.14.1 screen label, distinct from package version 4.14.0; the cause is unknown. A REA single-frame capture and PID-scoped main/crash logs are recorded in the report. No board or gameplay rule was verified.
- Runtime coverage remains partial: startup recovered, but no agent-controlled board/gameplay action was verified. Task completion refers to bounded/conditional work, not complete reverse engineering.
- Final pass checkpoint: `C:\Users\rexju\AppData\Local\Whimsywild\REA-tools\gossip-research-pass-005.json`. Import it before using retained IDs after reset. No Whimsywild gameplay tests were run: repository changes are documentation-only. The reference startup trial and local parser checks are the execution evidence actually obtained.
- Final checks passed: relative links, unique/cross-linked evidence/decision/requirement IDs, source citation ranges, required fields, acyclic requirement dependencies and illustrative arithmetic. Checklist remains 16/16 without edits. No before/after hook file exists. Archive closed; REA checkpointed 75 records (18665477 bytes) and reset retained state. User-owned emulator/game left running.

### Earlier execution states (superseded by the current pass above)

- The user subsequently restarted Android Studio and the AVD. REA sees emulator-5554 (transport 4), evidence `ev_40e3b6a927f324a1491225f6be5f0555bee8ddf3efd23e3858910de289d1c5eb`. The repeated existing-package check found `com.mergegames.gossipharbor`, evidence `ev_1612faa1370037bbd8d5d2923e40feeeea71fe90477c613c6e38983a23987cb1`.
- Installed-package inspection reports version 4.14.0/code 321, install/update time 2026-12-13 10:20:33, and installer com.android.vending; evidence `ev_69c3fc802378cd5c2f453c890d33185c52eb7d8ccb25b18d7ea63f2aaf37348d`. The installed bytes and user state are not yet verified. T012 stops under its no-overwrite rule; no reinstall, uninstall, or data clear will be performed. Approval is needed to use the existing isolated-emulator copy for runtime research instead.
- The user approved JADX 0.8.0 execution and restarted REA. T007 now succeeds: package `com.mergegames.gossipharbor`, version `4.14.0`/code `321`, SDK 24/36, 26604 classes and 2308 resources; parent evidence `ev_a6f02f05de561154633f796391de0823e4aca820b5b02d8f1e90027ca7ed9ead`. This supersedes the reload/approval blocker below.
- Static exploration found Unity IL2CPP metadata and Lua-named UnityFS bundles, not game-system Java classes. Selected files were safely extracted outside the repository; version-31 metadata parsed successfully. No executable/native library was run. Detailed bounds and original evidence IDs are in [apk-investigation-report.md](apk-investigation-report.md); T008-T010 remain in progress, not declared gameplay research complete.
- T011 completed: Apktool 3.0.3 decoded both base and split, preserving partial default-string and unselected-locale coverage. Split package/code and ARM64 library inventory agree with the base declarations; declared signer fingerprints also agree, but no cryptographic signature or authenticity verification is claimed.
- The emulator disconnected before the existing-package safety check. REA returned `device 'emulator-5554' not found`, then an empty device list. No APK install was attempted. Runtime remains blocked on reconnect, successful existing-package check, and explicit approval to install newly acquired software.

### Superseded engine-mismatch attempt

- T007 is blocked by the live server's explicit engine requirement: `inspect_android_package` returned `capability_unavailable`, `Expected engine 0.8.0; JAR reported 0.7.1.` Its partial observation confirmed the base APK hash but contained only JVM status, not package analysis. The earlier CLI readiness check is therefore insufficient for this live provider.
- Following the returned remediation, downloaded the [official JADX 0.8.0 JAR](https://github.com/1013503897/jadx-headless-mcp/releases/download/v0.8.0/jadx-headless-mcp-0.8.0-all.jar), 42,644,877 bytes, to `C:\Users\rexju\AppData\Local\Whimsywild\REA-tools\jadx-headless-mcp-0.8.0-all.jar`. SHA-256 `4b9a01c23845c123c217840182d2b5f2c26a7ca20dec3d08810b310fc80a2372` matches both the remediation and the [official release metadata](https://api.github.com/repos/1013503897/jadx-headless-mcp/releases/tags/v0.8.0).
- Backed up current user MCP configuration to `C:\Users\rexju\AppData\Local\Whimsywild\REA-tools\vscode-mcp-before-jadx-080.json`, then changed only `REA_JADX_MCP_JAR` to the verified 0.8.0 path. The 0.7.1 file is preserved. Execution approval and another live-server reload are required before retrying T007; no identical analysis retry was made.
- Current implementation requirement is JADX 0.8.0. Planning-era 0.7.1 pins below remain historical setup evidence, not instructions to revert the correction.
- T005 subsequently completed with user assistance: the user started the existing AVD and reported the Android home screen. REA observed `emulator-5554`, product/model `sdk_gphone64_x86_64`, state `device`; evidence ID `ev_c775925a9cca291cb18a7ad4362aeb4bd935edc9c034d9ac2b46c0222213516e`.
- Device inspection observed Android `17`, SDK `37`, build `CE2A.260420.051.A2`, security patch `2026-08-05`, `ro.kernel.qemu=1`, and ABI list `x86_64,arm64-v8a`; evidence ID `ev_b84962d8fb0d4a5fd28d32f6cc83658e1b232cf2d726ea6d21ca78c1d8853d08`. ARM64 support is advertised, not proof that this game will install or run through translation.
- Display inspection observed physical size `1080x2400`, density `420`, no overrides, and complete numeric coverage; evidence ID `ev_1986cd32a247b2ecde3ad33b6ae7fe24a7fc3fac31ac2afb277e5987852f7044`. No system image was downloaded or physical device used.
- T006 established the evidence register and initial eight-area matrix in [apk-investigation-report.md](apk-investigation-report.md). Both supplied APK hashes were revalidated before content analysis.

### Restart verification and earlier emulator-startup attempt

- T001-T004 complete. After the user restarted REA, the live MCP `inspect_apktool_client` resolved the configured wrapper and Apktool `3.0.3`, with no limitations; evidence ID `ev_e978adfc005b8b059f717ff6722d5233ba5ac6bda19d193debefbed900e33434`.
- Live MCP `inspect_adb_client` resolved the configured SDK ADB `37.0.3-16887417` through the environment, without contacting devices; evidence ID `ev_df44822d46e08773d734e5990bc02e587296fc00914ef9bacec3a87f11188fe7`. This supersedes the earlier live-server reload blocker and WinGet ADB selection.
- T005 is blocked at emulator startup. Computer Use's discovered Android Studio identifier could not be launched as a literal executable path; the supported explicit installed path `C:\Program Files\Android\Android Studio\bin\studio64.exe` successfully launched the application. Its main window is titled `My Application`; no project edits were performed.
- Android Studio exposed only native window/system-menu nodes, not its device controls. Screenshot-guided Device Manager, running-device selector, main menu, and Find Action attempts produced no visible navigation. A user-input interruption was respected by re-observing the window before continuing. No shell UI workaround was used.
- REA `list_adb_devices` returned an empty device list through SDK ADB; evidence ID `ev_dd9f54b5ec35ac9fef43f0ae3d1a29c69d847ae28ef2716329f69f8b9f57e514`. AVD build, display, and ABI remain unknown. T005 remains unchecked and dependent investigation tasks have not started.
- No APK analysis or installation has occurred, and no gameplay code, scenes, assets, or player saves were changed.

## Earlier implementation evidence - 2026-12-13

- T001 verified Android Studio's full JDK: OpenJDK/javac `25.0.4.1`; `java --list-modules` includes `jdk.compiler@25.0.4.1`. Java home is `C:\Program Files\Android\Android Studio\jbr`.
- SDK ADB at `C:\Users\rexju\AppData\Local\Android\Sdk\platform-tools\adb.exe` runs and reports `37.0.3-16887417`. This is distinct from the WinGet ADB previously selected by REA.
- Created the user-local tools directory `C:\Users\rexju\AppData\Local\Whimsywild\REA-tools`.
- The requirements checklist gate passed with 16 checked items and no unchecked items; its markers were not modified.
- Existing Godot ignore rules cover generated caches, Android build outputs, exports, and OS/temp files. No new build tooling is added inside the repository, so no ignore changes are required.
- T002 downloaded the official JADX 0.7.1 all-in-one JAR (42,619,858 bytes); SHA-256 matches the pinned release digest.
- T003 downloaded Apktool 3.0.3 (15,478,013 bytes); SHA-256 matches the pinned release digest, and direct `java -jar apktool.jar --version` returns `3.0.3`. The tagged Windows wrapper is 2,386 bytes with SHA-256 `D81A91BD694459A61A88E4A1A8184EFC21130390FF7CB5C172F631551AD9842A`.
- The actual REA registration is in the VS Code user MCP configuration, not the workspace `.mcp.json`. Its existing cached package reports REA `7.1.0`; no REA upgrade was performed.
- T004 configuration is persisted but not complete. Backed up `C:\Users\rexju\AppData\Roaming\Code\User\mcp.json` to `C:\Users\rexju\AppData\Local\Whimsywild\REA-tools\vscode-mcp-before-rea-env-20261213.json`, then added the scoped `JAVA_HOME`, `REA_JADX_MCP_JAR`, `REA_APKTOOL_COMMAND`, and SDK `REA_ADB_PATH` values to the existing REA registration. JSON parsing and all four configured paths passed validation; the original command and arguments were preserved. No workspace registration or global environment was changed.
- The registered REA 7.1.0 CLI's provider check accepted the verified JADX 0.7.1 JAR as healthy. Although the newer skill guide names 0.8.0, the installed provider's actual check supports keeping the planned version; no speculative upgrade was made.
- With the scoped environment supplied to the existing REA CLI, `inspect_apktool_client` succeeded with Apktool `3.0.3`, `command_source: environment`, no limitations, and evidence ID `ev_e978adfc005b8b059f717ff6722d5233ba5ac6bda19d193debefbed900e33434`. This proves CLI resolution, not that the already-running MCP server inherited the configuration.
- Live MCP reload is blocked: Computer Use twice reported user input detected in VS Code, including after re-reading its accessibility state. UI automation was stopped rather than bypassing the interruption. Resume T004 by restarting the existing REA server through VS Code's MCP controls, then verify the active server's Apktool and SDK ADB resolution. T004 remains unchecked; dependent tasks have not started.
- At this pause, no APK content analysis, emulator startup, or package installation has occurred. Only T001-T003 are complete. No gameplay code, scenes, assets, or player saves were changed. The post-implementation extension-hooks file is absent, so no hooks were dispatched.

## Decision: Use REA evidence with explicit static/runtime boundaries

**Decision**: Use REA's Android package and JADX-backed class/reference analysis for static evidence when its prerequisites are configured. Keep static discoveries separate from runtime observations. Use the REA ADB read operations only for device state, package state, logs, and individual screenshots; require a compatible, isolated device and an approved interaction/install route before any dynamic playthrough.

**Rationale**: The connected REA tool catalog exposes `inspect_android_package`, `search_android_classes`, `inspect_android_class`, `inspect_android_method`, `trace_android_references`, `decode_android_resources`, and ADB device inspection. Static Android analysis does not execute the package. REA's ADB documentation explicitly states that touch/typing commands (`input`, `am`, `monkey`) are not exposed. A static method or resource string cannot by itself prove a live gameplay rule.

**Alternatives considered**:

- Treating manifest/code strings as verified gameplay: rejected because static declarations and decompiled logic do not establish runtime state, timing, server responses, or player-visible outcomes.
- Attempting interactive gameplay through REA ADB: rejected because the available interface intentionally does not expose touch/typing input.
- Claiming all categories can be answered from the APK: rejected because runtime, account, network, event timing, and hidden progression may be unavailable.

## Decision: Treat the supplied APK files as identified inputs, not verified content

**Decision**: Identify the input set by path, size, and SHA-256. Inspect the base APK and split as separate supplied artifacts; do not claim REA has combined or interpreted them as a complete installable package.

**Rationale**: The folder contains:

| File | Size (bytes) | SHA-256 |
| --- | ---: | --- |
| `base.apk` | 195918711 | `F0CA8D9E254D7B427F323F248AEA9188748899F7E43509EEF8BBC16B122CD488` |
| `split_config.arm64_v8a.apk` | 26552260 | `128B116FE4E23D301155234FDEA62B6D8844B61E283DEA2136AA3A01879D799A` |

These are reproducible file identifiers only. No package metadata, signature, authenticity, version, or gameplay contents have yet been established from the APK itself.

**Alternatives considered**:

- Analyze only `base.apk` and assume it represents the full app: rejected because the directory contains an architecture split and REA's static provider documents no split-APK set handling.
- Install `base.apk` alone: rejected because it may not be a complete runtime package and would mutate a device without a compatible split-install operation.

## Decision: Use only the authorized Android Studio AVD for runtime work

**Decision**: The user has authorized starting the existing Android Studio API 37 AVD. For later runtime research, use that isolated emulator only; first verify its ABI and the package identity, then install the complete base-plus-split set with Android SDK `adb install-multiple` if compatible. Do not use a physical/personal device or install only the base APK.

**Rationale**: REA's `install_adb_package` installs one local APK, and current REA ADB exposes no split-set install operation or screen-touch/typing API. Android SDK platform-tools includes the supported `adb install-multiple` package-set operation. `list_adb_devices` returned no connected devices; the project status notes an API 37 AVD is configured but not running. REA does not start or manage emulators.

**Alternatives considered**:

- Use REA's one-file install operation for the base APK: rejected because it does not install the supplied package set.
- Assume the AVD is available merely because it is configured: rejected because the REA device query returned an empty list.
- Infer interactions from a static screen capture: rejected because one screenshot cannot establish action rules or transitions.

Starting the AVD is explicitly authorized. Installing the complete package set is limited to that AVD and must stop if ABI/package compatibility or a safe install path cannot be established.

## Decision: Record current REA prerequisite gaps as blockers, not as research conclusions

**Decision**: Before static code inspection, run the REA preflight and configure the required analysis prerequisites if available. If unavailable, mark code-backed analysis as blocked and continue only with evidence actually accessible; do not claim the APK investigation is complete.

**Rationale and observed readiness**:

- The official [REA static Android analysis guide](https://github.com/naytewilson/rea/blob/main/docs/android-analysis.md) specifies a full JDK 17+ including `jdk.compiler` and `jadx-headless-mcp` 0.7.1 configured as `REA_JADX_MCP_JAR`. It also notes the Windows x64 package must contain matching native controls.
- The project status reports Android Studio's bundled OpenJDK 25.0.4.1. Its `java.exe` and `javac.exe` are present at `C:\Program Files\Android\Android Studio\jbr\bin`; however, REA's exact Java selection and compatibility have not been tested.
- `REA_JADX_MCP_JAR` was not set in the current PowerShell process. The REA server's independent process environment and JAR location are unknown.
- REA's `inspect_apktool_client` returned `capability_unavailable`: the selected `apktool` command is not found on Windows PATH/PATHEXT. The tool recommends configuring `REA_APKTOOL_COMMAND` or exposing an installed launcher; no installation was performed.
- `rea-inspect_adb_client` succeeded with ADB `37.0.4-17106620` at the WinGet platform-tools path.
- `rea-list_adb_devices` returned no connected devices. Its evidence ID is `ev_e573bb42daf4942b0d3870aa19b8189b192313127f6fd97cf55c774452fe96cf`.
- The ADB client evidence ID is `ev_e4c5bcc75f0beda89f2a3a14346353f8b62da1eb4fe09f106882906b41c0471f`.

**Alternatives considered**:

- Install Java/JADX/Apktool dependencies during plan generation: rejected because the task is planning and does not require changing tools or dependencies.
- Treat host JDK presence as proof of REA readiness: rejected because provider configuration and JAR readiness remain unverified.

## Decision: Keep research outputs high-level and protect original expression

**Decision**: Summarize functional behavior and relationships; do not copy source code, dialogue, characters, artwork, story, distinctive expressive presentation, or game assets into Whimsywild. Record screenshot use only as evidence for functional observations; never propose screenshot reuse in the game.

**Rationale**: This preserves the user's explicit non-cloning intent and Whimsywild's original identity and artwork approval requirements.

**Alternatives considered**:

- Export decompiled source or extract artistic assets as design references: rejected because the purpose is high-level system research, not source or asset reuse.
- Present all attractive reference mechanics as approved: rejected because major gameplay and economy decisions require the creative director's approval.

## Decision: Mark economy numbers by evidence status

**Decision**: Separate observed reference values, Whimsywild design choices, and unvalidated balancing hypotheses. Do not fill missing measurements with fabricated reference figures or imply a proposed number is validated.

**Rationale**: Energy rates, resource sources/sinks, reward cadence, and progression pacing are interdependent. The brief explicitly prohibits arbitrary numbers before system understanding.

**Alternatives considered**:

- Choose conventional values from other games before evidence collection: rejected because it would not answer the user's research goal and could import inappropriate pacing assumptions.
- Omit the economy entirely if exact values cannot be observed: rejected because the deliverable still needs a player-friendly model and balancing method; unresolved values can remain explicit test hypotheses.

## REA capability boundaries relevant to the investigation

The official [REA ADB device analysis guide](https://github.com/naytewilson/rea/blob/main/docs/adb-device-analysis.md) describes read operations for device/display/package/process/window state, logs, and a single screenshot. It identifies install, uninstall, app launch/stop, and file push as device-mutating operations. The guide says the tool family does not expose shell commands or Android UI input. Consequently:

- `inspect_android_package` can establish static manifest, permission, component, and class/resource-count evidence, but does not execute the game or verify signatures.
- JADX class/method/reference operations can support targeted static questions; inferred code paths remain distinct from runtime behavior.
- `decode_android_resources` is separately dependent on Apktool and is currently unavailable.
- ADB screenshots are individual frames, not recordings; ADB logs and package/device inspection are not gameplay interaction.
- Current tools do not establish a safe/compatible split installation or an interactive game session.

## Approved tool setup inputs

These are setup dependencies for the investigation, not additions to the Whimsywild game project. Store them in the user-local tools directory `C:\Users\rexju\AppData\Local\Whimsywild\REA-tools\`; do not commit binaries to the repository.

| Tool | Pinned source | Expected file | Published SHA-256 |
| --- | --- | --- | --- |
| JADX-backed REA provider engine | [jadx-headless-mcp v0.7.1 release](https://github.com/1013503897/jadx-headless-mcp/releases/tag/v0.7.1) | `jadx-headless-mcp-0.7.1-all.jar` | `6e5eacf500b64292bfb73c49797c1958f6ee44646e43e868039ae7feb573ff75` |
| Apktool resource decoder | [Apktool v3.0.3 release](https://github.com/iBotPeaches/Apktool/releases/tag/v3.0.3) | `apktool.jar` (official `apktool_3.0.3.jar`, renamed per the [official Windows install guide](https://apktool.org/docs/install/)) | `dbf930b076c6b9be08d57c449cacefc3bdd6b71ebd59b3066fc0e1f5b14f9423` |
| Apktool Windows wrapper | [v3.0.3 tagged wrapper](https://raw.githubusercontent.com/iBotPeaches/Apktool/v3.0.3/scripts/windows/apktool.bat) | `apktool.bat` | Record the downloaded hash; the release JAR digest does not cover the wrapper. |

Use the existing Android Studio JDK at `C:\Program Files\Android\Android Studio\jbr` after verifying that it is a full JDK with `jdk.compiler` and JDK 17+. Configure the REA server environment with `JAVA_HOME`, `REA_JADX_MCP_JAR`, and `REA_APKTOOL_COMMAND` pointing at the exact user-local paths, then restart/reload the server and verify each provider. Do not edit the workspace `.mcp.json`, which currently registers the Godot server only.

For the complete base-plus-split install on the isolated AVD, use the Android SDK's `adb install-multiple` operation documented in [Android Debug Bridge](https://developer.android.com/tools/adb). REA's single-file install tool cannot install this set. Record the AVD serial, ABI, install result, and any package-manager error; never retry by installing only `base.apk`.

## Remaining investigation unknowns

These are not unresolved planning decisions; they are questions the future investigation must either answer with evidence or retain as limitations:

1. The APK package name, version/build identity, signature state, and compatibility have not been inspected.
2. The REA server's JADX JAR and JDK configuration has not been confirmed.
3. Resource strings and layouts have not been decoded because Apktool is unavailable.
4. No connected Android device is currently available; starting and validating the configured AVD remains a setup task. Runtime access depends on its ABI and the complete split-set installation result.
5. The available REA interface cannot perform the taps/swipes/typing needed to traverse gameplay. Use the Android Studio emulator window's user-facing controls; if no interactive window-control method is available, retain runtime-dependent questions as unknown.
6. The actual mechanics, currencies, orders, events, retention systems, numerical economy, and player-visible UI remain uninvestigated.
