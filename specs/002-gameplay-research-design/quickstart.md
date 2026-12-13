# Research Quickstart: Gameplay Research and Design Blueprint

**Date**: 2026-12-13

**Feature**: [spec.md](spec.md)

**Plan**: [plan.md](plan.md)

This guide is for carrying out and validating the documentation research. It does not authorize gameplay implementation or asset integration. The user explicitly authorizes starting the existing Android Studio API 37 AVD; any APK installation is limited to that isolated emulator and the complete compatible base-plus-split set.

## Current execution status

The six deliverables now include continued runtime findings E031-E041: visible
board, pair merges, producer movement and one assisted output/net energy change.
All eight areas remain partial. Approved JADX 0.8.0, Apktool 3.0.3 and SDK ADB
37.0.3 still support the recorded static investigation; no script contents or
general reference tuning were recovered.

Following user-assisted startup, REA observed `emulator-5554`, Android 17/API 37, display 1080x2400 at density 420, and advertised ABIs `x86_64,arm64-v8a`. After a disconnection and restart, the existing-package check found Gossip Harbor already installed. The user approved using it, and its pulled base/split hashes exactly match the supplied inputs. No installation or data reset was performed.

Approved software graphics/cold boot recovered startup. Some genuine foreground
drags now work; automated taps/further drags remain unreliable or policy-blocked.
After interrupted/unverified delivery, re-observe before deciding on recovery;
never simulate taps with deceptive drags or use shell/ADB input/focus bypasses.
Keep the config backup; no wipe/reinstall. Account access, purchases, full rules
and long-session stability remain unverified.

See [research.md](research.md) and [report/follow-ups](apk-investigation-report.md).
The original producer loop is director-requested, not implementation permission.
Use the latest checkpoint named in research to restore REA IDs; Computer Use
images/action IDs stay in the private session record, not that bundle. Use
0.8.0; 0.7.1 below is superseded history.

The report also includes public-source research E042-E060: official descriptions,
Google Play guidance, indexed fan item/story/event pages and selected player
opinions. Read its source-authority/access notes before relying on an external
claim. A published rule or complaint is not a locally verified transaction;
do not bypass blocked sites, copy content/assets or import numerical tuning.

The director supplied five HTML snapshots under `docs/references/`.
Use the report's E061-E075 source lines/hashes and read these as inert text,
not active web pages. Player Guide/Events have usable rule descriptions; Items/
Game Mechanics are directories whose linked detail pages are not included.
Preserve source files, avoid loading remote scripts/images, and do not assume
redistribution/art rights. Reported numeric values still need runtime validation.

## Planning baseline prerequisites (superseded where noted above)

- Supplied source directory: `C:\rea-targets\gossip-harbor\`.
- Supplied files: `base.apk` and `split_config.arm64_v8a.apk`; expected SHA-256 values are recorded in [research.md](research.md).
- REA MCP Android static package/class inspection requires a full JDK 17+ with `jdk.compiler`, a compatible Windows x64 REA package, and the `jadx-headless-mcp` 0.7.1 JAR configured for the REA server as `REA_JADX_MCP_JAR`. The official release publishes the all-in-one JAR and SHA-256 digest; use those in setup.
- The Android Studio JDK is present locally, but the REA server's selected Java and JADX JAR are unconfirmed.
- Apktool is not currently available to REA. Install the official pinned Apktool 3.0.3 JAR and Windows wrapper in the user-local REA tools directory, then configure `REA_APKTOOL_COMMAND`.
- ADB is available; the last REA device query returned no connected devices. Start the configured `Medium_Phone` API 37 AVD in Android Studio and record its ABI before runtime work.
- REA ADB does not provide touch/typing input or split-set installation. If the AVD is compatible, install both APKs together using Android SDK `adb install-multiple`; never install only the base or install on a physical/personal device.

## Safe investigation sequence

1. **Revalidate the inputs**. Record filenames, byte sizes, and SHA-256 values. If an input differs from [research.md](research.md), use a new source identity and do not mix findings across builds.
2. **Check REA readiness**. Use `inspect_android_package` only after confirming the REA server has the required JADX JAR and JDK. Use `inspect_apktool_client` to determine whether resource decoding is available. Retain all capability errors and report inaccessible analyses; do not install dependencies as an unplanned workaround.
3. **Establish package identity**. If static package inspection is available, record package name, version/build declarations, minimum/target SDK, permissions, component declarations, package/provider identity, and tool limitations. The provider does not verify signatures; do not make signature/authenticity claims.
4. **Gather bounded static evidence**. Use `search_android_classes`, `inspect_android_class`, `inspect_android_method`, and `trace_android_references` only to answer specific gameplay questions. Record each REA evidence ID, relevant class/method, result boundary, and whether the conclusion is direct or inferred. Do not copy decompiled source into the reports.
5. **Decode resources only if available**. Use `decode_android_resources` when the selected Apktool client is ready. Classify localized strings and resource declarations as static clues, not proof that a control or reward is reachable in a live session.
6. **Start and characterize the authorized AVD**. Use Android Studio Device Manager to start the existing `Medium_Phone` API 37 AVD. Use `list_adb_devices` and the relevant REA read tools to record its serial, ABI, build, and display. If the ABI is not compatible with the supplied ARM64 split, do not install; mark runtime-dependent findings blocked unless an already-installed compatible AVD is available.
7. **Use only the isolated AVD**. The existing full APK set is verified and approved; do not reinstall. For any future absent-package installation, confirm identity/ABI and use both APKs together, never REA's single-APK installer. Navigate through supported user-facing controls and use REA for read-only evidence. If input is unavailable, stop actions and retain runtime-only questions as unknown.
8. **Record each requested category** in the status table and evidence register defined in [data-model.md](data-model.md). Explicitly note which mechanics need progression, network, event timing, or account state that is unavailable.
9. **Compare the existing project** by reading current project scripts, scenes, data, tests, and `docs/PRODUCTION_STATUS.md`. Resolve discrepancies in favor of current source/test evidence; distinguish implemented, partial, unverified, and missing capabilities.
10. **Translate, then validate**. Draft original system decisions and the player-friendly economy; mark unsupported values as hypotheses and major direction as awaiting approval. Cross-check all six deliverables against [spec.md](spec.md), the quality checklist, evidence IDs, no-copy boundaries, and documentation-only scope.

## REA operations in scope

Read-only/static operations, when configured:

- `inspect_android_package(path=...)`
- `search_android_classes(path=..., query=...)`
- `inspect_android_class(path=..., class_name=...)`
- `inspect_android_method(path=..., class_name=..., method_name=...)`
- `trace_android_references(path=..., class_name=...)`
- `decode_android_resources(path=...)` (verified Apktool launcher; coverage limits still apply)

Read-only ADB operations, when a device is already connected:

- `inspect_adb_client()`, `list_adb_devices()`
- Device/display/package/process/window inspection and bounded `read_adb_logcat(...)`
- `capture_adb_screen(serial=..., output_directory=...)` for a single image capture

Use Android Studio to start the existing AVD as authorized. Install the app only on that isolated AVD, only with the full compatible split set, and only after checking whether the package is already present. Do not install on or modify a physical device. REA's one-APK install operation is not a split-set installer, and REA ADB deliberately does not expose Android `input`, `am`, or `monkey` interaction.

## Completion checks

- All eight research areas have a status and limitation/follow-up.
- Each material conclusion is evidence-linked and labeled directly verified, inferred, or unknown with a confidence reason.
- Static findings are never described as runtime observations; absent evidence is never treated as proof of absence.
- The six deliverables named in [spec.md](spec.md) exist and cross-reference evidence, design decisions, project gaps, and master requirements.
- Economy observations, approved design constraints, and unvalidated hypotheses are distinct; no real-money or paywall dependency appears.
- No Whimsywild gameplay code, scenes, assets or player data, or source APK bytes were modified. Existing-emulator progress use was approved; no wipe/reinstall occurred.
