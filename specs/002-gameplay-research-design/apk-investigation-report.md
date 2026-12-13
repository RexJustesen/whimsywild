# Gossip Harbor APK Investigation Report

**Date**: 2026-12-13

**Status**: Runtime, online and user-supplied wiki research; all eight areas remain partial. Local HTML now supplies detailed reported energy/event rules without blocked-site access. Published claims remain separate from runtime verification; original economics/content remain proposals.

**Scope**: High-level functional research only. Do not copy proprietary code, artwork, dialogue, characters, or story into Whimsywild. Static declarations do not prove runtime behavior. Related [specification](spec.md), [research history](research.md), and [record definitions](data-model.md).

## Input identity

| File | Size (bytes) | SHA-256 |
| --- | ---: | --- |
| `C:\rea-targets\gossip-harbor\base.apk` | 195918711 | `F0CA8D9E254D7B427F323F248AEA9188748899F7E43509EEF8BBC16B122CD488` |
| `C:\rea-targets\gossip-harbor\split_config.arm64_v8a.apk` | 26552260 | `128B116FE4E23D301155234FDEA62B6D8844B61E283DEA2136AA3A01879D799A` |

Hashes revalidated before content analysis. These identify supplied files, not authenticity, signature validity, package-set completeness, or gameplay.

## Evidence register

Local IDs identify bounded claims; original REA IDs remain in Source. Confidence refers only to each stated claim, never overall completeness.

| Evidence ID | Claim | Research area | Evidence class | Source | Observation conditions | Confidence | Limitation/follow-up |
| --- | --- | --- | --- | --- | --- | --- | --- |
| E001 | The supplied base APK matches the recorded SHA-256. | All eight; input identity only | directly verified | `Get-FileHash -Algorithm SHA256`; base path/hash above | Windows read-only file hashing, 2026-12-13 | high: exact digest comparison | Does not establish package identity or authenticity; inspect package. |
| E002 | The supplied ARM64 split matches the recorded SHA-256. | All eight; input identity only | directly verified | `Get-FileHash -Algorithm SHA256`; split path/hash above | Same hashing pass as E001 | high: exact digest comparison | Does not establish compatible split metadata; inspect package set. |
| E003 | Live REA resolves Apktool 3.0.3 from the configured wrapper. | All eight; tooling only | directly verified | `inspect_apktool_client`, `ev_e978adfc005b8b059f717ff6722d5233ba5ac6bda19d193debefbed900e33434` | Restarted MCP server; user-local wrapper | high: version and path returned | No resources decoded yet. |
| E004 | Live REA resolves SDK ADB 37.0.3. | All eight; runtime prerequisites only | directly verified | `inspect_adb_client`, `ev_df44822d46e08773d734e5990bc02e587296fc00914ef9bacec3a87f11188fe7` | Restarted MCP; environment-selected SDK path | high: path and version returned | Does not establish device or app access. |
| E005 | A connected emulator reports Android 17/API 37 and ABIs x86_64,arm64-v8a. | All eight; runtime prerequisites only | directly verified | `list_adb_devices`, `ev_c775925a9cca291cb18a7ad4362aeb4bd935edc9c034d9ac2b46c0222213516e`; `inspect_adb_device`, `ev_b84962d8fb0d4a5fd28d32f6cc83658e1b232cf2d726ea6d21ca78c1d8853d08` | User started existing AVD; serial emulator-5554; build CE2A.260420.051.A2; qemu=1 | high: explicit device properties | ARM translation/game compatibility untested; no physical device selected. |
| E006 | The emulator reports physical display 1080x2400 at density 420 without overrides. | UI/interactions; prerequisites only | directly verified | `inspect_adb_display`, `ev_1986cd32a247b2ecde3ad33b6ae7fe24a7fc3fac31ac2afb277e5987852f7044` | emulator-5554; complete numeric coverage | high: explicit wm declarations | No reference-game screen observed. |
| E007 | The base declares package com.mergegames.gossipharbor, version 4.14.0/code 321, minimum SDK 24 and target SDK 36. | All eight; package identity only | directly verified | JADX 0.8.0 `inspect_android_package`, parent `ev_a6f02f05de561154633f796391de0823e4aca820b5b02d8f1e90027ca7ed9ead` | Base SHA-256 E001; static manifest parse | high: decoded declarations | No signature verification, split combination, native analysis, or runtime observation in this operation. |
| E008 | The base inventory contains Unity IL2CPP metadata and six Lua-named UnityFS bundles. | All eight; packaging only | directly verified | `inspect_artifact` parent `ev_0e0a55dc09db9168b6bb0ac87ccd3cdcaf165c1842accc43641609d5d9c5f54d`; selected recursive inventory page `ev_8c1f85b0187a4fbb9d2cdda03f4ddde4894a39e44f6c17bfe3ddd6fbcc468b88` | Base E001; complete central-directory inventory; recursive path filters | high: file occurrences | Names do not establish which system each bundle implements. Serialized objects are not decoded. |
| E009 | Game-package Android class-name search returns only R and SplashActivity. | All eight; static search boundary | directly verified | `search_android_classes`, `ev_08d32b45f4b95b42769b27a67094510ee1fa8fb60a8601ab5ebc8c74b5817478` | Case-sensitive substring com.mergegames; complete top-level inventory of 26604 classes | high: bounded search exhausted | Not all game code is Android/DEX code; this is not evidence of missing gameplay. |
| E010 | The launcher declares MAIN/LAUNCHER and its openMain method starts a Main-class activity. | UI/interactions; startup only | directly verified | Component page `ev_932dea0833db6903313ff9e847b56366c524f37a366cd9f6afb2a631c1f95006`; method parent `ev_8fc509078378b503f93930f4d8dc04e980f89df64aa5ec862075f91f13695651`; reference parent `ev_d21e3162868f1ef6e0bfad604752f64a3b91f4e4944d3321530df6558bbd7ae1` | SplashActivity.openMain, overload 0, descriptor ()V; one static using node/site | high: complete selected declaration/body | Static launch path only; no menu, board, runtime invocation, or screen established. |
| E011 | Selected gameplay-oriented Android class searches did not identify game-system implementations. | Merge gameplay; energy; currency/economy; orders/objectives; progression/unlocks; events/engagement; retention | directly verified | Search IDs in bounded-search table below | Case-sensitive top-level class-name substrings, base E001 | high for returned names only | Reflection, native code, Lua, hidden names, and runtime remain outside the search. |
| E012 | Extracted IL2CPP metadata is version 31 and contains Assembly-CSharp plus a LuaLoader type with six named methods. | All eight; architecture only | directly verified | Extraction parent `ev_84d32641e1bf338877b9fcb51ced91a16e0c5d20ef690a02423c3ac631ca1410`; metadata parent `ev_695dcd65b99146c43d6ec26fba2fb7fdddf9493bb25b8d1dd76567ca032b2f95`; method page `ev_fa0846d93fd146b6e3b7282a1f4b602d6a673a13df3ff7ea673d4a9020fccc8f` | global-metadata.dat SHA-256 6bc2e3cddc5055d6903025d036c5bfa21f703bc0f438edcf15e71db9c7d609a0; type index 183 | high: parsed records | Method names are not bodies; native addresses/types and live behavior remain unknown. |
| E013 | The extracted Lua-core bundle declares UnityFS version 8 and engine 2022.3.62f2; it contains one CAB payload. | All eight; packaged-data boundary | directly verified | Bundle parent `ev_18dbfcea25dc43cb0738e06f39bd5e05cd3a1ba09ef7388f2ee1370527b45a9c`; extraction `ev_5c6745663a25508be66b08d52092a313fb8b5bac47b042ad35f84f623cae1962` | Bundle SHA-256 57b4127dd1f18285ed6b39b17cbe93d061d514dc9c172dac90e1b7bbcd5b6f2f; CAB SHA-256 ab139580e057c1465ed3c6f46e93344ab32c2768d35d66de5471b30bfb3460c3 | high: header and extraction | CAB serialized objects/scripts not decoded; do not infer encryption or gameplay from opaque bytes. |
| E014 | Apktool decodes the base into 2619 files and reports a default table with 651 valid strings; only 200 were retained in this pass. | UI/interactions; resource coverage | directly verified | Apktool 3.0.3 parent `ev_27419c8cbe6b1e9594bb3aaa9119c4fe3145d95a6f2411cc62f2e8ad1b1dda43`; selected page `ev_a4f9977fb4bc9874538e2054eabe5b5a9735cd2173fd2ae2662ca1c419ad46ee` | Base E001; no source decoding; default locale; offset 0/limit 200 | high for counts/selected values | Many locale tables are listed, not inspected; values-v30 unselected. Filtered retained-page exhaustion is not exhaustion of all 651 source strings. |
| E015 | The split declares the same package/code 321, split config.arm64_v8a, hasCode=false, and contains 21 ARM64 shared-library entries. | All eight; install prerequisites | directly verified | Split decode parent `ev_dc2917f65afd7245f0a3053e67455a99d9e0986ad666e77952228b40ffd8523c`; manifest page `ev_63ced615b791a815d38b213757c5dc274fe65d562627979c82951c60e6114040`; library page `ev_3b89fba6421cd6ce28184134bab1b11b56dc4e1962a92e0b9b0d45e67adccd8b` | Split E002; complete selected library page | high: decoded manifest/inventory | Includes libil2cpp.so, libunity.so and libxlua.so; libraries were not executed. No default string table; 28 decoded files. |
| E016 | Both APKs declare matching v2/v3 signer certificate fingerprints and internally matching content digests. | All eight; package-set identity only | directly verified | Signature parents `ev_2896a4362aa0dc1b4de7f5ad77fcb173aea418110b4818f8c456f9f614f6c301` and `ev_49fbf807f90f3fd06c2233870302042a9020d2062aad4c1ca1442dea4873e659` | E001/E002; declared certificate SHA-256 5310c28d3ae465ef8b46badc3759dd70df8da4ae9cb5f9cdf7bebd1e8453298a | high for structural agreement only | Signatures, certificate trust/revocation, and authenticity not verified. Four uninterpreted signing bytes in each file; not proof of malformed signing. |
| E017 | The emulator is no longer connected at the pre-install package check. | All eight; runtime blocker | directly verified | resolve_adb_packages error: exit 1, device emulator-5554 not found; subsequent list ID `ev_dd9f54b5ec35ac9fef43f0ae3d1a29c69d847ae28ef2716329f69f8b9f57e514` | After static analysis; no installation attempted | high: explicit error and empty device list | Existing-package presence is unknown; reconnect and repeat that safety check before installation. |
| E018 | After user-assisted restart, the emulator is connected and already has Gossip Harbor 4.14.0/code 321 installed. | All eight; runtime prerequisite | directly verified | Device list `ev_40e3b6a927f324a1491225f6be5f0555bee8ddf3efd23e3858910de289d1c5eb`; package resolution `ev_1612faa1370037bbd8d5d2923e40feeeea71fe90477c613c6e38983a23987cb1`; package inspection `ev_69c3fc802378cd5c2f453c890d33185c52eb7d8ccb25b18d7ea63f2aaf37348d` | emulator-5554, transport 4; install/update time 2026-12-13 10:20:33; declared installer com.android.vending | high: exact package match and version projection | Installation predates this pass. Byte identity, split completeness and player/account state unverified. Never overwrite, uninstall or clear data; obtain approval before using existing state. |
| E019 | The installed base and sole reported ARM64 split exactly match both supplied APK hashes and byte sizes. | All eight; build linkage | directly verified | `pull_adb_package`, `ev_71bb737f71dcaecd5aa3693eb68310623ad5a425c9fa848452e7af130f1e1609` | emulator-5554; complete pm-path APK set copied outside repository; no failures | high: SHA-256/size agreement with E001/E002 | Does not establish downloaded data, server configuration, saved progress or authenticity. E018's byte-identity uncertainty is resolved. |
| E020 | The runtime loading screen displays V4.14.1, whereas package metadata declares 4.14.0. | UI/interactions; build-label discrepancy | directly verified | Computer Use observations of Android Studio's embedded emulator, 2026-12-13; single-frame REA capture `ev_ccea6d55f08505d43c4d54c368530b5999c00f53b469461b5742b734b8da5736` preserves adjacent runtime evidence | Existing matched APKs; user launched game; loading observed at 51.0% and later 99.5% in UI snapshots | high for visible label only | Label cause unknown; do not infer hotfix/version mismatch in APK bytes. No board reached in agent-controlled playthrough. |
| E021 | The game-process log records a close-button action followed by SplashActivity.openMain. | UI/interactions; startup | directly verified | `read_adb_logcat`, `ev_0bf92cd933d4435243a135a40868fac1e66ca2af77a0f7c8319cec00da9db697` | PID 3966 from read-only SDK adb pidof; main buffer, newest 30 lines; event 11:25:18 | high for logged event | Actor attribution and downstream gameplay unknown. Log is partial and includes a FirebaseMessaging connection error; its gameplay impact is unknown. |
| E022 | The selected crash-log query returned no lines for PID 3966. | All eight; runtime diagnostics only | directly verified | `read_adb_logcat`, `ev_2b41620e0e8a27dd27aee7fd49280063dc02a9fbdfb0b144b501a00fec0a8d94` | crash buffer, PID 3966, count 20 | high for bounded output | Not proof that the app never crashed; other PIDs/times/native processes were not covered. |
| E023 | Three separate com.mergegames.gossipharbor:Game processes crashed on UnityMain with SIGSEGV, fault address 0x50, and leading frames in vulkan.ranchu.so. | All eight; runtime blocker | directly verified | REA crash buffer `ev_e7a46077e95f2f681094aa3b3ebc6e2dc9c435f85b7337e4b53bb112e967232a` | count 500, no PID filter, complete returned buffer; PIDs 4074, 4897, 5395 at 11:24:16, 11:25:04, 11:25:59; x86_64 emulator; ARM64 libunity.so | high: repeated package-specific crash records | Driver function ResourceTracker::on_vkUpdateDescriptorSets; ARM64-to-x86_64 Vulkan proxy also appears. Exact underlying defect and software-rendering remedy unverified. E022 missed the separate Game process. |
| E024 | The user reports closing the white screen's X reloads the game and returns to the white screen. | UI/interactions; startup loop | inferred | User runtime report, 2026-12-13; E021/E023 corroborate startup attempts and crashes | Existing isolated AVD; close-button action by user | high for reported symptom; moderate for explanation | Crash followed by return to surviving SplashActivity explains the symptom; not an observed ad, purchase gate or established gameplay screen. |
| E025 | Only the existing AVD graphics mode changed from auto to software after explicit user approval; its original configuration was backed up and compared. | All eight; runtime workaround | directly verified | AVD config and backup comparison, 2026-12-13; paths and original SHA-256 below | Medium_Phone AVD; manual file edit followed by exact line comparison | high for configuration change | Does not alone prove live renderer selection or successful startup; retain backup, do not wipe data. |
| E026 | After user-assisted cold boot, the user reported reaching the playable screen; Computer Use independently observed the rendered in-game introduction, and the separate Game process was alive. | UI/interactions; runtime access | directly verified | User restart/result report; Computer Use Android Studio screenshot; SDK adb pidof returned 2687; REA crash buffer `ev_4f1eca37659d7646905678da56e000ee5de13dd5d981c39fb01131c751b465b5` | Software graphics persisted in config; new game launch; crash buffer count 80 returned zero lines | high for startup/intro; user-reported playable-screen access | Resolves the startup loop in this trial, not long-session stability, board rules or actual agent-controlled gameplay. Old crashes were from the previous boot. Intro skip attempt was interrupted by active user input and did not execute. |
| E027 | The core CAB contains two serialized objects: TextAsset Lua_Core and AssetBundle. The script field is 4019776 bytes. | All eight; packaged-data boundary | directly verified | Local read-only `inspect-unity-textassets.cjs`; CAB identity E013 | Version 22, little-endian; object offset 2608, object size 4019792; script SHA-256 fe248659ed48c2e470ca80462889e419ee8bf90288e905466e106ab1ff5db6ef | high for validated framing | Script contents not decoded or executed; no gameplay rules recovered. This supersedes E013's unparsed-object limitation only for this framing. |
| E028 | The config bundle's CAB contains TextAsset Lua_Config with a 2128255-byte script field. | All eight; packaged-data boundary | directly verified | REA extraction parent `ev_ad556a4e2bfdffefc78b9123810a0e5d5b5053a897ae1af9f5bfd6be87b35a43`; local parser | Bundle SHA-256 472a5178485f8b6c694023214e000e147187d0c12578000e74016cc19c97d1c4; CAB SHA-256 b8398b81631a13b642466a649e1e821640e6811d3d6acb4c05d1c8d3944461ea; object offset 2824, size 2128276; script SHA-256 4b1a9cf5e3f48039548799ad24f31ad058c22989537900db14ebe46cdfe87de0 | high for extracted bytes/framing | Named configuration is not evidence of particular values. No balancing data, plaintext schema, compression or encryption established. |
| E029 | The activity bundle's CAB contains TextAsset Lua_Activity with a 5938870-byte script field. | Events/engagement; packaging only | directly verified | REA extraction parent `ev_09f14fdc4eedba582b6cc2455bd94d6a5e2395e0d42ba22dc5fb9c25f4bf4fb9`; local parser | Bundle SHA-256 81fcb96696f90b2ede0e488e2ecb342cc2e48f0fb4382f052dce60c1a2a4841d; CAB SHA-256 0d92bf18279e22393535af3a07150d3bca9040bf0a44c1ee6ba60ea5b437aa1b; object offset 2824, size 5938892; script SHA-256 96b834c6f2cde51273e286eb5a9adef59dc4ca5ac997ba89140ef43af47629ce | high for extracted bytes/framing | Name does not establish events or their rules. Script contents remain undecoded. |
| E030 | The earlier introduction-only pass did not produce a verified game action. | UI/interactions; historical runtime limitation | directly verified | Computer Use action results/screenshots, 2026-12-13 approximately 11:44-11:50 local | User popped out Running Devices; window 1378796; intro skip click reported done but screen unchanged; supported gesture cancelled by intervening input | high for that bounded pass | Superseded as an overall access claim by E032/E033/E038. Input delivery still does not prove gameplay success. |
| E031 | The displayed early board has seven columns and nine rows, with empty, occupied, webbed and sandy/locked-looking cells. | Merge gameplay; UI/interactions | directly verified | Computer Use detached-window screenshots; session 1da52a25-127d-4f2c-bab2-ae1a91ac2eb3, call_c98xPZXaA467YFSvfH1bJDQV, 18:10:31 UTC | 2026-12-13; matched installed package; window 1378796; 561x1335 window image | high: visible grid | This state only, not every board/level. Displayed lock numbers do not prove unlock costs. |
| E032 | Dragging a matching pair produced Proofed Dough (Lvl 2) at the target and emptied the source. | Merge gameplay; UI/interactions | directly verified | Computer Use call_HhopvuOFkVtQigdDWMfDn2S6 and post-image call_2EYvfLG8cXzRpRc81UgiNMZq | 18:08 UTC; image coordinates (60,840) to (60,768); genuine permitted foreground drag | high: changed cells and item-detail label | One pair merge; no complete chain, invalid-drop rule or merge energy cost established. |
| E033 | A sparkling producer moved from column 4/row 5 to empty column 2/row 4; details identify Overflowing Bag (Lvl 4). | Merge gameplay; UI/interactions | directly verified | Computer Use call_bKK55eeOgnqG4w5bUbSQjyuT and post-image call_4LROI9Eku5mLR9gDtRk6YH9o | Drag 18:11:22 UTC; later image 18:54:31 UTC; (280,840) to (133,768) | high: old cell empty, new location and visible label | Details declare merge-to-upgrade and tap-to-produce. Producer creation/upgrade was not performed; timing gap prevents cost attribution to movement. |
| E034 | Automated producer taps were reported delivered with no visible output; other attempts were interrupted by the input guard. | UI/interactions | directly verified | Computer Use call_aVg9hHGVF9TT6uUlHcIa9g1l, call_PyBUrUlodZR6x5UbfbBWXiET, call_bEX0nrWdGpWD0JBua4o0GNr6; session action results | Taps at the observed old/new producer positions; fresh screenshots and explicit interruption recovery | high: returned outcomes and unchanged board | Not evidence that the game rejects user taps, nor a proven underlying automation defect. No shell/ADB touch or deceptive drag-as-tap workaround. |
| E035 | The director wants merging into a reusable, tappable producer that fills empty tiles with chain items in Whimsywild. | Merge gameplay; original design direction | directly verified | User: "you can combine items to make like a grocery bag ... click the sparkling grocery bag to populate empty tiles ... a core mechanic I would like in our game" | Current gameplay-research request | high: explicit user direction | Reference producer assembly is user-reported, not agent-verified. Approval covers the functional loop, not copied grocery artwork, exact chains, economics or implementation under this feature. |
| E036 | One user-assisted tap produced a flour-like item at previously empty column 4/row 5 while the level-4 producer remained at column 2/row 4. | Merge gameplay; UI/interactions | directly verified | Before image call_iOkWhYYEm0NpdBmPDztBMWxi; after image call_pljtENja44McEgloPxj2q6MT; user confirmed tapping once through the structured form | 2026-12-13 around 20:34-20:35 UTC; before: empty destination and producer present; after: new item, same producer and otherwise unchanged board | high for observed state difference; user-assisted action attribution | Not an agent-delivered tap. Only one output/destination sampled; distribution, repeatability, cooldown and full-board behavior unknown. E038 corroborates the output's chain membership. |
| E037 | Displayed energy decreased from 100 to 99 across the assisted single tap; coins stayed 12 and gems 0. | Energy; currency/economy | directly verified | Same before/after observations and user confirmation as E036 | After image also showed a 1:50 energy countdown | high for displayed net change | Supports a one-energy net decrease in this trial, not a universal cost, cap or regeneration period. No paid interaction. |
| E038 | An existing Sack of Flour-like item merged with the new producer output into Proofed Dough (Lvl 2), leaving the dragged source empty. | Merge gameplay | directly verified | Computer Use call_Ng8qPR2GfysoUdqIwKDCP6JT, 20:35:37 UTC; post-image call_ADAxhKaDhqCP82bqzl8DhHmR, 20:53:57 UTC | (206,693) to (280,840); source column 3/row 3, target column 4/row 5; delayed post-image | high for changed cells/label; medium for attribution across the timing gap | Corroborates compatibility with the known flour chain, not instantaneous frame timing. Energy had returned to 100 by the later image; no merge cost or recovery rate inferred. |
| E039 | The attempted next dough merge did not complete through the permitted route. | UI/interactions; merge research limitation | directly verified | Computer Use call_CkMMGP2ijiQxseczfTN1Bn96 interruption; call_kPr6KiMBRUdnAy3uXzxS29TD no_viable_candidate; final image call_OcQ5IDJAfw3Q8uHa6cSFAY25 at 20:55 UTC | (60,768) to (280,840); fresh image before permitted retry; last image still shows both dough items | high for outcome | Earlier flour drag was dispatched_unverified and re-inspected before different work. No tier-3 outcome claimed, blind retry, forced focus or policy bypass. |
| E040 | A later unfiltered crash-buffer query returned no lines. | All eight; runtime diagnostics | directly verified | REA read_adb_logcat, ev_4f1eca37659d7646905678da56e000ee5de13dd5d981c39fb01131c751b465b5 | Continued pass around 20:55 UTC; emulator-5554; crash buffer, count 80, no PID filter | high for bounded output | Same content-addressed ID as the earlier empty result. Not a long-session stability certification or proof of no possible crashes. |
| E041 | The early board UI displays energy/coin/gem balances, a level-1 indicator and a toast-like request with a +12 coin label. | Energy; currency/economy; orders/objectives; progression/unlocks; UI/interactions | directly verified | E031/E033/E036 screenshots | Visible balances include 89/12/0, later 100/12/0 and 99/12/0 | high for visible declarations | Request fulfillment and reward receipt not performed. Earlier user-play balance changes are not attributed to agent actions. No unlock threshold or price inferred. |
| E042 | Microfun's store description presents merging customer dishes, restaurant restoration and an unfolding relationship/mystery story as its core experience. | Merge gameplay; orders/objectives; progression/unlocks | directly verified | [Official App Store listing](https://apps.apple.com/us/app/gossip-harbor-merge-story/id1623318294) | Public page read 2026-12-13; publisher description, iOS listing | high for what the publisher describes | Marketing description, not observed transactions or an Android rules/configuration dump. |
| E043 | The listing advertises Friday episode updates and a current holiday exploration event. | Events/engagement; retention; progression/unlocks | directly verified | [Official listing/version notes](https://apps.apple.com/us/app/gossip-harbor-merge-story/id1623318294) | Retrieved listing shows version 4.14.0 and a holiday-event announcement | high for published announcement | Availability, event mechanics and cadence in the local Android state untested. Publication does not resolve E020's screen-label discrepancy. |
| E044 | Google Play's starter guide recommends prioritizing current quest items and leaving board space rather than merging every spawn. | Merge gameplay; orders/objectives; UI/interactions | directly verified | [Google Play starter tips](https://play.google.com/store/apps/editorial?id=mc_games_editorial_evergreen_postinstall_starter_tips_gossip_harbor_now_fcp&hl=en) | Public platform editorial read 2026-12-13 | high for published advice | Platform editorial, not a detailed developer mechanics manual or verified optimal strategy. |
| E045 | That editorial describes automatic producers and advises leaving an adjacent empty tile for orange-tree fruit. | Merge gameplay; UI/interactions | directly verified | [Google Play starter tips](https://play.google.com/store/apps/editorial?id=mc_games_editorial_evergreen_postinstall_starter_tips_gossip_harbor_now_fcp&hl=en) | Auto-spawn subsection | high for documented example | Not tested locally. Do not apply an automatic/adjacency rule to the manually tapped bag in E036. |
| E046 | The editorial describes timed energy recovery, mergeable energy bottles, optional ads and event/minigame rewards as energy sources. | Energy; currency/economy; events/engagement; retention | directly verified | [Google Play starter tips](https://play.google.com/store/apps/editorial?id=mc_games_editorial_evergreen_postinstall_starter_tips_gossip_harbor_now_fcp&hl=en) | Energy/reward/resource subsections | high for published guidance | Exact cap, recovery rate, eligibility and refill pricing unverified. Its example gem conversion is not Whimsywild tuning. |
| E047 | The fan wiki lists grocery component/producer tiers from Empty Brown Bag through Heavy Basket and describes level-4 Overflowing Bag as producing flour. | Merge gameplay | directly verified | [Fandom Grocery Generators](https://gossip-harbor.fandom.com/wiki/Grocery_Generators), indexed search excerpts | Search-index text read 2026-12-13; index crawl 2026-12-08; direct wiki access unavailable | medium: explicit indexed rows, consistent with E033/E036 | Secondary documentation, not a tested complete chain. Higher-tier outputs, probabilities, cooldowns and column meanings are not recovered runtime facts. |
| E048 | The fan Bread page identifies Sack of Flour and Proofed Dough and reports restrictions on early items being ordered/sold. | Merge gameplay; orders/objectives; currency/economy | directly verified | [Fandom Bread](https://gossip-harbor.fandom.com/wiki/Bread), indexed excerpts | Index crawl 2026-12-11; first two tiers only selected | medium for reported entries; E032/E038 corroborate the pair outcome | Full chain and restrictions untested. An "Energy Needed" column must not be interpreted as energy charged per merge. |
| E049 | The fan Player Guide describes spending coins through a chore book to advance story scenes and receiving some chore/day rewards. | Currency/economy; progression/unlocks | directly verified | [Fandom Player Guide](https://gossip-harbor.fandom.com/wiki/Player_Guide), indexed excerpts | Index crawl 2026-12-13 | medium for published explanation | No local coin-spend/story transaction observed; exact costs, grants and universal reward rules unverified. |
| E050 | The fan Day 1-5 page documents early chores with coin cost, XP, item/reward and player-level fields. | Progression/unlocks; currency/economy; orders/objectives | directly verified | [Fandom Day 1-5](https://gossip-harbor.fandom.com/wiki/Day_1-5), indexed excerpts | Index crawl 2026-12-04; introductory progression only | medium for documentation structure | Early walkthrough, not complete story coverage or authoritative current tuning. No dialogue or detailed scene text reproduced. |
| E051 | The fan Events index describes card collections, point competitions and exploration/merge-board events with differing unlock structures. | Events/engagement; retention | directly verified | [Fandom Events](https://gossip-harbor.fandom.com/wiki/Events); [wiki home](https://gossip-harbor.fandom.com/wiki/Gossip_Harbor_Wiki), indexed excerpts | Index crawls 2026-12-13; home also describes schedule and test variants | medium for reported event families | Schedules, names and availability can vary by date/progress/test group. No event entered or expiry tested locally. |
| E052 | Game Kitchen publishes an item catalog reporting 506 entries with chain/tier, generator, output, recharge and price fields. | Merge gameplay; energy; currency/economy | directly verified | [Game Kitchen item catalog](https://game-kitchen.com/gossip-harbor/items/) | Public header/initial rows fetched; selected search excerpts, 2026-12-13 | high for existence/schema, low for unverified numbers | Third-party provenance/methodology not established. Not all rows read; percentages/prices/timers not adopted. No images or table export copied. |
| E053 | Selected App Store reviews praise the merge play, characters, setting and ability to progress without spending at a patient pace. | Merge gameplay; events/engagement; retention | directly verified | [App Store reviews](https://apps.apple.com/us/app/gossip-harbor-merge-story/id1623318294?see-all=reviews) | Selected reviews displayed 07/08/2025 and 11/12/2024 | high for expressed opinions | Small, self-selected historical sample; not representative satisfaction or evidence of all resource rules. |
| E054 | Other selected reviews describe short energy-limited sessions, long waits/high-order work and perceived pressure to buy refills. | Energy; currency/economy; retention | directly verified | [App Store reviews](https://apps.apple.com/us/app/gossip-harbor-merge-story/id1623318294?see-all=reviews) | Fully dated example 11/14/2025; another displayed Apr 18 without a year | high for complaints as expressed | Spending/effort figures are self-reports, not measured balance or proof that payment is required. Claims of intentional output suppression are unverified. |
| E055 | Selected reviews disagree about narrative quality: some enjoy the story; another finds it slow/convoluted and wants more merging/restoration. | Progression/unlocks; UI/interactions; retention | directly verified | [App Store reviews](https://apps.apple.com/us/app/gossip-harbor-merge-story/id1623318294?see-all=reviews) | Contrasting examples displayed 07/08/2025, 11/12/2024 and 09/13/2024 | high for contrasting opinions | No population-wide consensus or complete story critique established. Detailed spoilers/character dialogue not reproduced. |
| E056 | Selected reviews object to paid-option promotion and a mismatch between advertisements and the actual game. | UI/interactions; currency/economy; retention | directly verified | [App Store reviews](https://apps.apple.com/us/app/gossip-harbor-merge-story/id1623318294?see-all=reviews) | Examples displayed 09/13/2024, 10/17/2024 and 11/12/2024 | high for expressed objections | Opinions, not a legal finding or measured prompt frequency. "No ads" in a review does not override store advertising declarations or prove no optional ads. |
| E057 | Sample reviews enjoy separate event boards but also complain about event deadlines and card-collection/reward experiences. | Events/engagement; retention | directly verified | [App Store reviews](https://apps.apple.com/us/app/gossip-harbor-merge-story/id1623318294?see-all=reviews) | Examples displayed 09/13/2024, 10/17/2024 and 10/09/2024 | high for expressed experiences | Event difficulty and alleged card-exchange bugs were not reproduced. No claim about completion rates. |
| E058 | Older indexed Reddit discussions praise generator boosts and describe a satisfying special-order completion alongside energy/preparation concerns. | Merge gameplay; energy; orders/objectives | directly verified | [Generator booster discussion](https://www.reddit.com/r/GossipHarbor/comments/13mcw0j/loving_the_generator_booster/); [special-order discussion](https://www.reddit.com/r/GossipHarbor/comments/1b3wp90/i_just_finished_olivias_spaceship_using_the/) | Search excerpts only; indexing metadata includes 2024, not a verified publication date for every post | medium: historical indexed anecdotes | Direct page reads returned a challenge, not comments. No workaround, login or challenge submission; not current-build cost evidence. |
| E059 | Retrieval was incomplete for some public sources: Fandom returned 403, Reddit returned challenge HTML, and Microfun's page was a JavaScript shell. | All eight; source-access boundary | directly verified | Direct fetches of the cited wiki/Reddit pages and [Microfun game page](https://www.microfun.com/game_gossipHarborEN.html) | Public read-only search/fetch, 2026-12-13; one Google Play listing fetch exposed only data-safety content | high for returned access/coverage limits | Indexed excerpts are explicitly secondary; no access bypass or claim that dynamic page content was fully read. |
| E060 | A comprehensive current developer mechanics manual was not located in this bounded search. | All eight; documentation gap | unknown | Official listing/support-channel references; targeted official-documentation searches, 2026-12-13 | Official product/store descriptions and platform editorial located; detailed available tables were third-party | not assessed: absence of a located manual is not proof of absence | In-game support, unpublished help or other pages may exist. Exact rules still require runtime/configuration evidence. |
| E061 | The supplied Player Guide contains readable onboarding, energy, currency, chore/profile and refill explanations. | Energy; currency/economy; progression/unlocks; UI/interactions | directly verified | `docs/references/gossip-harbor-player-guide-wiki.html:284`; snapshot identity below | User-provided local HTML; inert parsing, 2026-12-13 | high for local text | Fan documentation, not authenticated current-build rules; image/active resources not loaded. |
| E062 | The supplied Items page is a categorized directory with 153 parsed table rows including headers, not a complete item-tier database. | Merge gameplay; currency/economy | directly verified | `docs/references/gossip-harbor-items-wiki.html:190`; snapshot identity below | Local article tables; categories include products, resources, generator parts and side-quest generators | high for document structure | Rows are not 153 unique items. Many entries link to missing detailed articles; no full grocery/bread chain recovered from this file. |
| E063 | The supplied Game Mechanics page is a directory of 20 mechanic-topic links. | All eight; documentation navigation | directly verified | `docs/references/gossip-harbor-game-mechanics-wiki.html:5` | Small local fragment; two additional introductory links point to Items/Events | high for link directory | Linked Board, Orders, Energy, Timers, Inventory and other articles are not included as bodies in this file. |
| E064 | The supplied Events article explains event families, resource inputs, unlock structures and variant/obsolete cases. | Events/engagement; retention | directly verified | `docs/references/gossip-harbor-events-wiki.html:138`; snapshot identity below | Local article text; targeted complete paragraphs read without scripts/images | high for reported descriptions | No event performed locally; categories overlap and some prose inconsistently refers to four versus five families. |
| E065 | The supplied Characters article groups main characters by appearance day and separately lists side, nameless and event-only characters. | Progression/unlocks; story context | directly verified | `docs/references/gossip-harbor-character-wiki.html:92`; `docs/references/gossip-harbor-character-wiki.html:110` | Local article; 39 parsed table rows including headers; some biography cells empty | high for structure | A partly populated character directory, not a complete story transcript. No reference characters/biographies imported into original design. |
| E066 | The saved guide states energy recovers one point per two minutes, natural recovery stops at 100, and rewards/purchases can exceed that level. | Energy | directly verified | `docs/references/gossip-harbor-player-guide-wiki.html:293` | Complete selected fan-guide paragraph read locally | high for what the guide states | Reported rate/cap, not a controlled timer measurement. E037 is only a single net-change trial; generator cost/exceptions still need build-specific testing. |
| E067 | The saved guide describes a 100-energy refill, first refill free, subsequent gem cost starting at 10 and doubling, with a midnight-GMT price reset. | Energy; currency/economy; retention | directly verified | `docs/references/gossip-harbor-player-guide-wiki.html:334` | Complete refill paragraph; no refill action performed | high for published claim | Version/test-group sensitive and unverified locally. No purchase/paid-energy rule adopted for Whimsywild. |
| E068 | The saved guide links coins to chore/story advancement and describes XP-based level progression with visible level rewards. | Currency/economy; progression/unlocks | directly verified | `docs/references/gossip-harbor-player-guide-wiki.html:296`; `docs/references/gossip-harbor-player-guide-wiki.html:302`; `docs/references/gossip-harbor-player-guide-wiki.html:310` | Complete selected local paragraphs | high for reported relationships | Costs, XP awards and grants untested; supplements E049's indexed explanation without converting it to observed gameplay. |
| E069 | The saved Events article describes Farmer events with ordered cloud/key unlocks and order-earned sickles harvesting all unlocked plots. | Events/engagement; orders/objectives | directly verified | `docs/references/gossip-harbor-events-wiki.html:202`; `docs/references/gossip-harbor-events-wiki.html:204` | Local Farmer description | high for reported design | Plot/yield limits, timing and exact behavior unverified. Original event candidate only; no approval of this theme or resource model. |
| E070 | The saved article describes Navigator events using order-earned pink energy for map obstacles, which supply items to a separate merge board. | Events/engagement; orders/objectives; energy | directly verified | `docs/references/gossip-harbor-events-wiki.html:215`; `docs/references/gossip-harbor-events-wiki.html:216` | Local Navigator description explicitly notes variants without a board | high for reported design/variant | No map interaction, energy cost or reward tested. Do not assume all players share a single version. |
| E071 | The saved article distinguishes Traveler key/door levels, Seeker scrolling/tool collection, and Adventurer merging preplaced items with order-supplied items. | Events/engagement; orders/objectives | directly verified | `docs/references/gossip-harbor-events-wiki.html:227`; `docs/references/gossip-harbor-events-wiki.html:237`; `docs/references/gossip-harbor-events-wiki.html:247` | Selected local family descriptions | high for reported distinctions | Completion/scroll/unlock rules are not executed or universal schedules; inconsistent family-count prose remains a limitation. |
| E072 | The saved article says excess coin-event progress carries to the next stage in some events but not others. | Events/engagement; currency/economy | directly verified | `docs/references/gossip-harbor-events-wiki.html:147` | Local coin-event paragraph also notes energy/coin variants | high for reported caveat | No rollover tested. Exact accounting must be explicit in any future original event, not silently assumed. |
| E073 | The saved article describes card albums and says entering a prestige album removes excess regular-album cards. | Events/engagement; retention | directly verified | `docs/references/gossip-harbor-events-wiki.html:139`; `docs/references/gossip-harbor-events-wiki.html:140` | Local card-event description | high for published claim | Not performed; no claim of loss of permanent estate progress. No automatic card removal or prestige system proposed for Whimsywild. |
| E074 | The saved item directory describes hourglass cooldown relief, a one-tier Rainbow Gem upgrade and scissors producing two predecessor-tier items. | Merge gameplay; energy; currency/economy | directly verified | `docs/references/gossip-harbor-items-wiki.html:1366`; `docs/references/gossip-harbor-items-wiki.html:1402`; `docs/references/gossip-harbor-items-wiki.html:1411` | Local utility-item rows | high for row descriptions | Eligibility, consumption, duration and pricing untested; these utilities are not approved original-game features. |
| E075 | The five supplied files do not contain the detailed Grocery Generators, Bread, Board, Orders, Energy, Timers or Inventory article bodies. | Merge gameplay; energy; UI/interactions; documentation gap | directly verified | Five-file inventory; Items/Game Mechanics link directories E062-E063 | Only these five local HTML files supplied and inspected | high for this local set | The Player Guide has some energy rules, but E047/E048 remain indexed chain evidence. Missing linked articles may exist online or elsewhere; no completeness claim. |

## Online research - 2026-12-13

### Source authority and access

For E042-E060, **directly verified means the publication or opinion was read in
the stated source form**, not that its gameplay claim ran on our emulator.
Publisher descriptions are authoritative about what is advertised; platform
editorial is guidance; fan tables are community reports; reviews are opinions.
None becomes a recovered APK rule or an approved Whimsywild balance value.

| Source | Useful coverage | Access / limitation |
| --- | --- | --- |
| [Microfun product page](https://www.microfun.com/game_gossipHarborEN.html) | Official product entry | Fetch returned a JavaScript shell; indexed description only. |
| [Official App Store listing](https://apps.apple.com/us/app/gossip-harbor-merge-story/id1623318294) | Core premise, dishes/restoration, episode/event announcements, support/social channels | Read directly; iOS/marketing, not Android rule/config parity. |
| [Google Play starter tips](https://play.google.com/store/apps/editorial?id=mc_games_editorial_evergreen_postinstall_starter_tips_gossip_harbor_now_fcp&hl=en) | Quest-focused merging, board space, automatic producers, energy/rewards | Read directly; platform editorial, not a complete developer manual. |
| [Wiki item directory](https://gossip-harbor.fandom.com/wiki/Items), [grocery producers](https://gossip-harbor.fandom.com/wiki/Grocery_Generators), [bread](https://gossip-harbor.fandom.com/wiki/Bread) | Component/producer chains and product categories | Search-index excerpts; direct site returned 403. |
| [Player Guide](https://gossip-harbor.fandom.com/wiki/Player_Guide), [early story days](https://gossip-harbor.fandom.com/wiki/Day_1-5) | Chore-book currency/story relationship; walkthrough/reward fields | Indexed secondary reports; avoid importing dialogue or exact costs. |
| [Wiki events](https://gossip-harbor.fandom.com/wiki/Events), [wiki home](https://gossip-harbor.fandom.com/wiki/Gossip_Harbor_Wiki) | Event families, reported schedules and variants | Indexed; current availability/clock/test-group differences unresolved. |
| [Game Kitchen items](https://game-kitchen.com/gossip-harbor/items/) | Large searchable item/producer data table | Header/initial rows and selected index results only; numeric provenance unverified. |
| [App Store reviews](https://apps.apple.com/us/app/gossip-harbor-merge-story/id1623318294?see-all=reviews) | Directly readable player praise/complaints and developer responses | Selected visible reviews, not a random sample or current sentiment survey. |
| [Generator boost](https://www.reddit.com/r/GossipHarbor/comments/13mcw0j/loving_the_generator_booster/), [special order](https://www.reddit.com/r/GossipHarbor/comments/1b3wp90/i_just_finished_olivias_spaceship_using_the/), [energy/orders](https://www.reddit.com/r/GossipHarbor/comments/1cahr62/energy_and_orders/) | Historical anecdotes and follow-up leads | Search excerpts only; direct reads challenged. The last link is a lead, not an added verified rule. |

The official listing identifies Facebook/Instagram and a support contact.
No message was sent, account used, notification subscribed to, or paid service
accepted. Search-found guide sites with unsourced numerical recommendations
were not used as balance evidence. No source artwork, screenshots, full catalog,
dialogue or detailed story text was downloaded into the project.

### Items and gameplay: what the documentation adds

- **Two linked chains, not one**: the indexed grocery page lists Empty Brown Bag
  (1), Little Brown Bag (2), Shopping Bag (3), Overflowing Bag (4), Light Basket
  (5) and Heavy Basket (6). This is a reported component/producer progression,
  not six steps verified through play (E047).
- **Outputs then form product chains**: the separate bread page identifies
  Sack of Flour -> Proofed Dough. Our two pair merges independently corroborate
  that first product upgrade (E032/E038/E048). Later bread tiers remain
  unverified in this pass; do not fill missing rows from weak search results.
- The wiki describes the level-4 bag as flour-only and higher grocery tiers
  with broader outputs. One flour output is consistent with that description,
  but cannot prove an exclusive output table or its probabilities (E036/E047).
- The Google editorial distinguishes automatic producers needing spawn space
  from the manual producer we tested. Production mode, placement rules and
  output chain should be separate design concerns, not one universal mechanic
  (E045; original realization still needs a feature specification).
- Goal-directed merging and stopping at the requested tier are useful
  board-management questions (E044). Exact order selection/consumption,
  selling/discard eligibility and full-board behavior still need local tests.

### Story, progression and events

The official premise combines a restaurant owner's personal/business setbacks,
relationships and a mystery with serving dishes and restoration (E042).
Only that high-level premise is summarized here, not protected scenes/dialogue.
The fan guide reports coins paying for chores/story scenes; its early-day page
tracks costs, XP and rewards (E049-E050). This supplies a documented
orders -> coins -> story/restoration hypothesis to test, not a measured local
transaction or a story template for Whimsywild.

Official episode/event announcements and fan event categories provide concrete
follow-up targets: separate themed merge/exploration spaces, point competitions
and card collections (E043/E051). Fan schedule descriptions mention variants;
do not hard-code them as universal or assume every event is accessible at level 1.
Keep Whimsywild's original estate/realms and nonpunitive expiry principles.

### What the sampled players say

This is a small convenience sample, not a survey. Dates below are reproduced as
displayed; month/day-only labels without a year were not assigned a year.
Reviewer identities and personal financial circumstances are not recorded.

| Theme | Sample evidence | Interpretation / Whimsywild lesson |
| --- | --- | --- |
| Enjoyable merging, setting and progression | Reviews "It's really fun" (07/08/2025) and "Updated" (11/12/2024); E053 | Keep satisfying producer/merge feedback and visible progress. Free play can be enjoyable for some; do not generalize. |
| Energy/session frustration | "Too much in app purchases to continue playing! Be careful!" (11/14/2025) and a year-unspecified energy review; E054 | Measure meaningful actions per session and high-tier work. Avoid mandatory waiting/paid relief; self-reported figures are not tuning. |
| Story divides players | Positive examples above versus "Gameplay is Fine but the Story Brings it Down" (09/13/2024); E055 | Prefer concise, skippable original scenes tied to restoration; test pacing rather than assuming more dialogue is better. |
| Paid promotion / ad mismatch | "Pure Honesty" (10/17/2024), "Updated" and the gameplay/story review; E056 | Keep actual merge play honestly represented and avoid disruptive purchase funnels. No legal or population-wide claim. |
| Events are both engaging and stressful | Separate-board praise (09/13/2024), deadline complaint (10/17/2024), card/reward complaint (10/09/2024); E057 | Distinct event goals can motivate play; transparent rewards and respectful expiry matter. Alleged bugs unverified. |
| Faster producer progress can feel rewarding | Historical Reddit excerpts, E058 | Optional acceleration is a design hypothesis, not justification for making the normal loop frustrating. |

Claims that the game deliberately suppresses wanted drops to force purchases,
that specific refill amounts are universal, or that everyone must pay were not
verified. Conflicting opinions are preserved rather than turned into consensus.

### Updated research implications

1. Specify the requested original producer assembly -> activation -> output
   merge loop (D011/MGR016), preserving the current slice.
2. Evaluate readable chain/producer information, goal-directed merging and
   predictable upgrade value; do not add an automatic producer just because
   one is documented in the reference.
3. Test long-order effort, board clutter and narrative interruption in both
   short and long sessions without paid energy or forced waiting.
4. Build original events with transparent progress/reward conditions and no
   penalty to permanent progress on absence.
5. Use third-party tables to choose experiments, not as imported content or
   validated balance. All eight areas remain partial; U001-U006 persist.

### Public-source pass validation

The package now has 60 evidence records, 14 relationships, 11 decisions,
five resource flows, 10 baseline records and 16 requirements. Record fields,
evidence references, internal links, URL syntax and acyclic requirement
dependencies passed checks; all eight coverage rows remain partial. URL syntax
validation does not assert that blocked/partial pages were fully accessible.
The requirements-quality checklist remains 16/16 and unmodified.

This online pass changed only existing feature documentation. No emulator/REA mutation,
gameplay test, code/artwork change, asset download, purchase, account access or
message submission occurred. The director subsequently identified `docs/references/`
as supplied wiki snapshots; they were preserved and analyzed in the supplement
below. The prior REA checkpoint remains
current; web sources are documented by URLs, retrieval dates and access limits.

## Director-supplied wiki HTML supplement - 2026-12-13

### Snapshot identity and handling

The director supplied these five files. They were read as inert HTML text:
scripts, iframes and image links were not executed or fetched. Original files
were not edited. They are community-source research references, not game assets
or authenticated developer documentation. Embedded parser-cache metadata is
reported verbatim; it is **not** the capture date or proof of authenticity.
The fragments lack canonical-page metadata, so article provenance follows the
director's identification and the article text, not a verified saved URL.

| Evidence | Supplied file | Bytes | SHA-256 | Embedded cache time / revision |
| --- | --- | ---: | --- | --- |
| Snapshot E061 | [Player Guide](../../docs/references/gossip-harbor-player-guide-wiki.html) | 146964 | `94670b9a654c00836b900e41c1a8895a220ed24ffbcf6dd5c571ec697fea1278` | `20261211105841` / `8226` |
| Snapshot E062 | [Items](../../docs/references/gossip-harbor-items-wiki.html) | 169285 | `69a52608fc8cc74aa93b26f63750f402aeeea2fc89aeff649b5b921b1b6b268c` | `20261208124154` / `7807` |
| Snapshot E063 | [Game Mechanics](../../docs/references/gossip-harbor-game-mechanics-wiki.html) | 2857 | `93f20376c5a02424982c18d471239068516d008111ddf9948ab147b203113412` | `20261210011632` / `1748` |
| Snapshot E064 | [Events](../../docs/references/gossip-harbor-events-wiki.html) | 153300 | `35565932550536e565dde7289b8aa0129a80253222ce1b22143e8a546b0cf2a7` | `20261213044447` / `9406` |
| Snapshot E065 | [Characters](../../docs/references/gossip-harbor-character-wiki.html) | 24199 | `8fc1732d8c98754a1d8a7eb6db951a642a3daac6fa88f959245eb9cbf22a474c` | `20261211085658` / `9263` |

Hashes identify the exact supplied bytes, not ownership or redistribution rights.
Do not publish/commit third-party HTML or reuse linked artwork without separately
checking rights. Markdown citations point to local source lines; embedded
`/wiki/` links and remote images are not self-contained local references.

### Newly readable rules and source limits

| Topic | What the saved text reports | Evidence / implication |
| --- | --- | --- |
| Energy | One point per two minutes; natural recovery stops at 100; external grants/refills may exceed it. | E066. This explains a documented model, not a timer test. Preserve E037's narrower runtime claim. |
| Refill economy | A 100-energy refill with a free first use, escalating gem prices and daily reset. | E067. Study as a frustration/monetization boundary; do not adopt or test purchases. |
| Story progression | Coins fund chores/scenes; XP advances levels with visible rewards. | E068. A reported connection to test, not approved estate costs. |
| Farmer event | Main orders supply sickles; additional plots increase harvest output; cloud/key unlocks are ordered. | E069. Candidate for meaningful event progression, not an approved theme/rule set. |
| Navigator event | Main orders supply a separate map resource; clearing obstacles supplies merge-board items. | E070. Distinct resource/map/merge loop, with documented variants. |
| Traveler / Seeker / Adventurer | Key-gated levels; tool-fed scrolling exploration; preplaced merges fed by orders. | E071. Different event interaction shapes, not cosmetic reskins. |
| Event accounting | Coin rollover differs by event; prestige card handling has a reported reset. | E072-E073. Any original event needs clear accounting and explicit state transitions; no new removal behavior approved. |
| Utility items | Cooldown relief, tier upgrade and splitting appear in the item directory. | E074. Linked eligibility/details remain unknown; no feature or price approved. |
| Character/story coverage | Main/side/event roles and appearance days, some blank biographies. | E065. Useful context, not a full story transcript or a source for original character designs. |

The Items page distinguishes products, generator parts, resource containers and
side-quest generators; for example, it describes Box of Fries as generating
other fry/potato items (`docs/references/gossip-harbor-items-wiki.html:203`).
This suggests testing more than a single producer/product category, but does not
prove its assembly chain or justify expanding Whimsywild immediately.

**Remaining source gaps**: the supplied Items and Game Mechanics articles are
directories. Full grocery/bread tiers, generator output tables/cooldowns,
board/merge restrictions, order fulfillment, inventory, bubble and timer details
still need their linked articles or runtime evidence (E075). No source wording
such as "always" is promoted to a universal tested rule. The Events page's
overlapping categories and inconsistent family count are preserved as caveats.

All eight areas remain partial. Saved text removes the need to access a blocked
website for these five articles; it does not remove version, correctness or
runtime-verification limits. No network workaround or new REA/runtime action.

### Saved-source validation

Checks passed for 75 evidence records, five snapshot hashes/sizes unchanged from
the initial inventory, 59 source citations, feature Markdown links and 16
acyclic requirements. All eight areas remain partial and the quality checklist
was not edited. Embedded source-page links/resources were not downloaded or
certified; only feature-document links and cited source lines were checked.
The owned temporary text extraction was removed. User-provided HTML files
remain unchanged; no game code, artwork, player data or REA state changed.

## Eight-area coverage matrix

Prerequisite evidence does not count as investigating gameplay. E042-E060 add
published-source coverage, not new runtime certification.

| Area ID/name | Coverage status | Evidence references | Limitations | Follow-up |
| --- | --- | --- | --- | --- |
| A1 Merge gameplay | partially investigated | E031-E039, E044-E048, E052 | Runtime pair/output observations plus reported producer chains/auto-spawn guidance. Full rules/tables untested. | Supported activation, upgrade, restriction and full-board tests informed by published leads. |
| A2 Energy | partially investigated | E037-E038, E046, E054, E061, E066-E067 | Single net decrease measured; saved guide's explicit rate/cap/refill model remains secondary, not tested tuning. | Controlled costs, cap/recovery, output-work and session measurements. |
| A3 Currency/economy | partially investigated | E037, E041, E046, E049-E050, E054 | Balances/reward label observed; coin/story relationship reported, not executed. | Actual no-purchase reward/spend transactions and source/sink validation. |
| A4 Orders/objectives | partially investigated | E041-E044, E048, E058 | Request visible; official serving description and secondary restrictions/strategy, no fulfillment. | Fulfill a reachable request and compare items/balances. |
| A5 Progression/unlocks | partially investigated | E031, E041-E043, E049-E050, E055, E065, E068 | Visible level/locks and locally readable reported chore/XP/character structure; gates/costs untested. | Observe story spend/reward/access change; keep narrative originality. |
| A6 Events/engagement | partially investigated | E043, E051, E057, E064, E069-E073 | Saved event descriptions add resource/unlock/accounting distinctions; no event entered locally. | Accessible event objective, rewards and expiry with dated state. |
| A7 UI/interactions | partially investigated | E031-E039, E044-E045, E055-E056 | Runtime input remains unreliable; guidance/opinions are not measured interface performance. | Permitted input, chain/goal clarity, menu/storage and interruption checks. |
| A8 Retention | partially investigated | E043, E046, E051, E053-E058 | Published cadence and sampled reasons to return/leave; no longitudinal or streak-rule verification. | Timed observations and respectful short/long-session playtests; no notification subscription. |

## Earlier investigation progress (historical)

- T001-T007 complete. The user approved JADX 0.8.0 and restarted REA; package inspection now succeeds. The earlier 0.7.1 error remains in the research history.
- T008-T010's bounded static investigation is documented, including the newly parsed TextAsset framing. No substantive board/economy/event rules were recovered. T011 resource decoding completed with explicit page/locale limitations.
- After the user restarted Android Studio/AVD, the existing-package safety check found an installed copy with matching declared version. T012 installation was not performed under the explicit no-overwrite rule. The user approved using the existing emulator copy and updating its game progress; E019 verifies its complete reported APK set against the supplied files. No installation or data reset occurred.
- The user opened Gossip Harbor after the agent's icon click was reported delivered without launching it. Loading and a blank white startup overlay with a close control were observed, but attempts to close the overlay were interrupted twice by active user input. Computer Use subsequently found Android Studio minimized; a restore attempt was also interrupted. No shell input, forced focus, login, purchase, reinstall, or data clear was used. T013 remains partial; gameplay actions were not verified.
- Subsequent diagnostics resolve an important runtime limitation: the initial PID filter selected the surviving splash process, not the separate Game process. E023 establishes three native Vulkan-path crashes; the user's close/reload loop is consistent with these records. The blocker is not merely slow loading or unresponsive emulator controls.
- The user explicitly approved software graphics and a cold restart. The AVD config was backed up to `C:\Users\rexju\AppData\Local\Whimsywild\REA-tools\Medium_Phone-config-before-software.ini`; source/backup SHA-256 matched `d2b7365562b6ce3c4e80e4118cbc2a6b561bf1dcf8491236842f773350898f61`. Only hw.gpu.mode changed from auto to software, verified by a line comparison. Official Android guidance recommends software rendering for auto/host graphics issues: https://developer.android.com/studio/run/emulator-acceleration.
- Android Studio menu and Device Manager clicks were reported delivered but did not activate their targets, so the user performed the minimum stop/Cold Boot Now/launch step. E026 now verifies the rendered introduction, a live Game process, and no lines in the newly queried crash buffer. The startup workaround succeeded in this one trial. Do not extrapolate long-session stability or gameplay rules. A subsequent intro-skip attempt was interrupted by active user input; it did not execute, and no shell UI workaround was used.
- No APK was installed by the agent; the user executed the existing hash-matched package set. Signature authenticity, gameplay, account requirements, and event availability remain unknown.
- The user approved existing-copy runtime instead of installation. Any future installation still requires the complete set and no overwrite; no installation is needed for the renderer experiment.
- No Whimsywild gameplay code, scenes, assets, or player data changed. Source APKs were not modified. Existing-emulator use was approved; no data wipe, uninstall, or reinstall was performed.

### Continued gameplay pass

The director reopened runtime research after the earlier bounded pass. E031-E041
supersede its overall "no controlled gameplay" conclusion. The supported route
verified two pair merges and a producer move; one minimal user-assisted tap
established producer output and a displayed net energy decrease. The requested
producer loop is now explicit original design direction (D011/MGR016).

The last next-tier merge was policy-blocked. Stop rather than force activation.
Producer assembly, repeated outputs/cooldowns, full-board rejection, order
fulfillment, spending, progression and events still need investigation. No
additional account, purchase, installation, data reset or game-art action occurred.

### Earlier bounded pass outcome and deliverables

The research tasks conclude their bounded/conditional branches; they do not certify complete reverse engineering. **0 of 8 areas are fully investigated; 8 are partially investigated.** T012 concluded its already-installed/no-overwrite branch, not an installation. T013 concluded its stop-and-record-unknown branch after E030. New research is still needed before making reference-game claims.

- [Systems breakdown](gameplay-systems-breakdown.md): substantiated startup facts and explicitly proposed Whimsywild system links.
- [Original vision](original-game-vision.md): director-reviewable, original decisions, not inferred reference mechanics.
- [Economy and balance](economy-and-balance-specification.md): gameplay-only proposal with labeled illustrative assumptions.
- [Project gap analysis](existing-project-gap-analysis.md): inspected source/test/status baseline.
- [Master requirements](master-gameplay-requirements.md): testable future requirements and approval gates.

### Unresolved research register

Published sources now supply hypotheses for these questions. "Unknown" here
means unverified in the selected local build/state, not that no documentation
has been found.

| ID | Question / boundary | Required next evidence |
| --- | --- | --- |
| U001 | Producer assembly/upgrades, complete chains, storage, generation distribution/cooldown/full-board behavior and general energy rules remain unknown. | Extend E031-E038 with supported controlled actions; A1/A2 follow-ups above. |
| U002 | Currency, order rewards, progression costs and unlock pacing remain unknown. | Actual transactions and access changes; A3-A5 follow-ups. |
| U003 | Events, competitions, return rewards and streaks remain unknown. | Documented accessible states and timed observations; A6/A8 follow-ups. |
| U004 | TextAsset contents remain undecoded; no encryption/compression claim is justified. | A validated format/loader interpretation, not filename or entropy inference. |
| U005 | V4.14.1 screen label differs from package 4.14.0. | Build-label source or authoritative runtime explanation; keep APK hash identity unchanged. |
| U006 | Some foreground drags work, but automated taps/further drags are unreliable or blocked; long-session stability remains uncertified. | Reliable permitted input and sustained documented play. E040 is a bounded empty crash query only. |

## Package declarations (T007)

JADX 0.8.0 reports 26604 classes and 2308 resources. Manifest: 125 components (80 activities, 17 services, 18 receivers, 10 providers); all component declaration coverage complete, but four nonliteral enabled values are unknown. Exported declarations: 15 true, 63 false, 47 unknown; SDK-derived defaults are separate (18 true, 107 false).

The 19 requested permissions are INTERNET, VIBRATE, ACCESS_WIFI_STATE, ACCESS_NETWORK_STATE, BIND_GET_INSTALL_REFERRER_SERVICE, POST_NOTIFICATIONS, AD_ID, ACCESS_ADSERVICES_AD_ID, ACCESS_ADSERVICES_ATTRIBUTION, ACCESS_ADSERVICES_TOPICS, WAKE_LOCK, FOREGROUND_SERVICE, RECEIVE (Google C2DM), BILLING, ATTEST (Amazon), CHECK_LICENSE, READ_APP_INFO (Samsung), GET_COMMON_DATA (Huawei), and the package-specific DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION. Exact qualified names remain in E007's retained evidence. Billing/notification declarations do not prove a reachable shop, purchase, notification, or retention rule.

## Bounded static-search findings (T008-T010)

| Query | Returned boundary | REA evidence ID |
| --- | --- | --- |
| Merge | Two AndroidX input-merger classes; not gameplay implementations | ev_ec8f398b503666904b105b0bfabd546b835ee3d6941bf53236faa3d9e4be0b62 |
| Energy | No top-level class-name matches | ev_f4f59b67d01947317f38f2ec829e6c6d8077d3b94ed1b2a190ba754f92935f99 |
| Order | Four SDK/support names (MBridge, MQTT, AIHelp); no game-order attribution | ev_da35da1c802285c06e069aaa4cb1665f853ebebec2b2c9ba25c3a608e36599ac |
| Quest | No top-level class-name matches | ev_b57af30c5f95c37a23c5541b6cc24427d9f8dbc1246415e33a44a52bd1613813 |
| Daily | No top-level class-name matches | ev_0b83856a9be6be9c6f09e29646948eb54019fbe8b29dcb5844cce34a6527b3a5 |
| Coin | No top-level class-name matches | ev_c47619f7bb122f59d328d95a68501e209fe9628130b6883339a0410f8580c97a |
| Inventory | No top-level class-name matches | ev_bcbd5acbcfb804751718f5ed5ca448f198d2b6d7406512ef39d1d85db706f3e1 |
| unity3d.player | First 10 Unity player class names; partial page, not all matches | ev_26b5eef3b3a10045fc64022eefe29e1e795192fe0f0ee25ce26d394de31ad0d8 |

Complete here means only the case-sensitive top-level name query exhausted the provider inventory, never that a gameplay system is absent. The launcher method and reference were inspected rather than copied into this report.

IL2CPP metadata contains 64 images, 10459 types and 81405 methods. Assembly-CSharp has 1163 types. LuaLoader's named methods are PrepareLuaFiles, LoadMainLayersAsync, LoadTestLayerAsync, UpdateLuaFiles, LoadLuaBytes and constructor; their bodies and runtime dispatch are unknown. A local search of the exported type inventory found mostly loader/framework/SDK candidates, not evidence of merge rules. MatchGame.MatchBoard is only a named candidate and cannot be attributed to the main merge board.

A read-only Latin-1 identifier scan of the 4022612-byte CAB payload found no matching identifiers for the tested Merge/Board/Generator, Energy/Recharge/Cooldown, Currency/Coin/Gem/Purchase, Order/Quest/Reward/Unlock, or Event/Daily/Streak/Login patterns. It found neither Lua nor LuaJIT magic. This is a raw-byte search, not a TextAsset/script parse and not proof of absence or encryption.

**Remaining gameplay questions**: full merge/producer chains, cell restrictions, invalid drops, generator output distribution/cooldowns/full-board handling, storage; general energy costs/cap/regeneration; currency sources/sinks/conversions; order fulfillment/rewards; actual progression/unlock gates; events; menus/settings; return loops. E031-E041 answer only the explicitly recorded early-state observations. Do not assign arbitrary numeric values.

## Evidence preservation and mutations

Selected metadata and three Lua bundles were extracted under the user-local REA tools directory, outside the repository. One Lua-core CAB payload was separately extracted for the bounded scan. Original APKs were read-only and unmodified. No extracted content is a production asset.

The initial canonical evidence bundle was exported to `C:\Users\rexju\AppData\Local\Whimsywild\REA-tools\gossip-static-evidence-001.json` (48 records, 18515282 bytes). A later checkpoint must preserve subsequent records before ending the REA investigation. These local bundles can contain decompiled evidence and must not be committed or redistributed.

A second intermediate bundle, `gossip-static-evidence-002.json`, preserved 64 records (18582999 bytes). `gossip-research-pause-003.json` preserved 70 records (18649577 bytes); `gossip-runtime-recovery-004.json` preserved 71 records (18650739 bytes). The final pass checkpoint is `C:\Users\rexju\AppData\Local\Whimsywild\REA-tools\gossip-research-pass-005.json`; import it before using retained IDs after reset. Runtime screenshot evidence stays under `gossip-runtime-001`, never in production assets.

The local parser is `C:\Users\rexju\AppData\Local\Whimsywild\REA-tools\inspect-unity-textassets.cjs`. It accepts an extracted version-22 little-endian CAB, validates ranges and reports object framing/hashes without executing or printing scripts. It parsed all three selected CABs. Three original synthetic checks passed: valid TextAsset, rejected unsupported endianness, and rejected script length extending outside the object. Synthetic fixtures were removed. Proprietary extracted files, scripts and evidence bundles remain outside the repository and must not be redistributed.

## Earlier bounded-pass validation

- Six requested deliverables exist. Relative feature links resolve.
- Cross-document checks passed: 30 unique evidence IDs, eight partial areas, 10 relationships, 10 decisions with valid approval labels, four resources, nine baseline records, and 15 requirements with existing acyclic dependencies and source citation ranges.
- H001's illustrative arithmetic and three synthetic parser cases passed. No reference economy simulation, Whimsywild test rerun, Android export, rendered-text measurement or audible-output test was performed.
- Source, confidence, unknowns, approval gates and no-copy constraints reviewed. Reference observations stay separate from original proposed loops. The diagram's observed source relationship is Whimsywild's current slice, not an invented reference-game rule.
- Repository status shows only this feature directory changed; no tracked gameplay, scenes, assets or player data changed. Analysis tools/extractions remain user-local. Checklist markers were not modified. Before/after hooks file is absent.
- Active archive closed. `reset_investigation` checkpointed **75 records, 18665477 bytes** at `gossip-research-pass-005.json`, then cleared retained state. Import that checkpoint to resume. The user-owned emulator/game was left running.

That completed the earlier bounded documentation pass, not complete gameplay
reverse engineering. The continued pass adds E031-E041 and D011/MGR016;
U001-U006 and exact content/economy approvals remain open. Computer Use images
and action identifiers remain in the private session record, not production
assets or the REA bundle.

## Continued-pass validation and checkpoint

- Cross-document checks passed: 41 evidence records, eight partial areas,
  14 relationships, 11 decisions, five resource flows, 10 baseline records and
  16 requirements with acyclic dependencies. Relative links, record fields,
  source citation paths/lines and H001 arithmetic checked.
- Requirements-quality checklist remains 16/16, unmodified. No extension-hooks
  file exists. Repository status still contains only this feature directory;
  no tracked gameplay, scenes, artwork or Whimsywild player data changed.
- Actually exercised: two pair merges, producer movement and one assisted
  activation/output. Further tier merge blocked; no full chain, order grant,
  spending, event, reference balance simulation or Godot test/export claimed.
- REA checkpointed 75 records / 18665477 bytes to
  `C:\Users\rexju\AppData\Local\Whimsywild\REA-tools\gossip-gameplay-observations-006.json`
  and reset. The repeated empty crash result deduplicated to its earlier ID;
  new Computer Use images remain separately in the private session record.
  Import this latest bundle for REA references. User-owned emulator/game left
  running. All eight areas remain partial.
