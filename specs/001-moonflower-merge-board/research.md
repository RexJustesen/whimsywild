# Research: Moonflower Merge Board

**Date:** 2026-12-11. Official Godot documentation was reviewed for the design decisions below. These are planning decisions, not claims that the slice or its platform gates have been tested.

## Local Storage and Recovery

**Decision:** Use data-only, versioned snapshots in `user://`, with integrity checks, two rotating snapshot slots, and independently validated commit metadata. Preserve all relevant artifacts before a recovery that could overwrite them. Inject I/O failures through a narrow storage boundary and test interruption at each write/commit boundary.

**Rationale:** Godot documents `user://` as suitable for persistent, writable application data, including exported projects. Its `FileAccess` write mode truncates an existing file, so writing directly over the sole good save risks data loss. Godot documents opening, writing, flushing, and `DirAccess` file operations, but does not document atomic rename, fsync semantics, or a transactional/power-loss guarantee for the target platforms. Flush/close and byte verification are necessary checks, not proof of durable atomicity. A failed operation at an uncertain commit boundary must be treated conservatively; the implementation must demonstrate the contract with fault tests rather than silently assume it.

**Alternatives considered:** Direct overwrite is simpler but violates preservation requirements. A database or platform-specific native extension adds dependencies and complexity not justified for this small local board. Write-then-rename alone lacks a documented cross-platform atomicity guarantee.

**Validation limits:** Godot describes `user://` as writable, but implementations must still surface open/write/space/access errors. Android install/uninstall and backup behavior has not been established. If the required failure semantics cannot be demonstrated with the available APIs, preserve evidence and treat this as a feature-completion blocker rather than claim success.

**Director-reviewed recovery policy:** Identical on-disk artifacts may follow a reported success or failure, so valid bytes alone cannot identify the last confirmed state. On reopening, when the two active slots contain distinct valid player states, offer both candidates even after an apparently normal save; describe relative age only when supported by evidence. Preserve originals before resuming board changes or any overwriting recovery write. This deliberately permits a selected older state and may prompt on normal restarts. It does not establish platform durability; validate preservation and recovery before feature completion.

Sources: [Data paths](https://docs.godotengine.org/en/stable/tutorials/io/data_paths.html), [FileAccess](https://docs.godotengine.org/en/stable/classes/class_fileaccess.html), [DirAccess](https://docs.godotengine.org/en/stable/classes/class_diraccess.html).

## UI Input and Layout

**Decision:** Use Godot `Control`-based 2D UI with one normalized action path for mouse and touch; retain the existing 720 × 1280 `canvas_items` portrait baseline unless measurement demonstrates that a change is needed. Use temporary shapes and text only. Verify event handling, 360 × 640 rendered dimensions, contrast, safe areas, and representative Android aspect ratios.

**Rationale:** Godot documents GUI input routing and touch-to-mouse emulation, but handling both native touch and emulated mouse indiscriminately can double-trigger actions. Godot also documents canvas-item stretch; reference-size screenshots and measured controls are needed to prove readability rather than assuming viewport coordinates equal device-independent pixels.

**Alternatives considered:** Separate touch and mouse game-rule paths risk divergent behavior. Hard-coded pixel-only layouts risk clipping on different screens. Production sprites or the existing unapproved concept would violate the artwork gate.

Sources: [InputEvent flow](https://docs.godotengine.org/en/stable/tutorials/inputs/inputevent.html), [Input settings](https://docs.godotengine.org/en/stable/classes/class_projectsettings.html), [Multiple resolutions](https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html).

## Tests and Feedback

**Decision:** Use a small GDScript `SceneTree` runner, invoked by the installed editor's console executable, with nonzero exit on failed assertions. Use focused rule tests and storage fault injection; perform actual visual, audio, Windows, and Android checks separately. Use a simple locally produced placeholder sound rather than downloading a sound with unverified rights.

**Rationale:** Godot documents headless script execution and explicit `SceneTree.quit(exit_code)` without requiring a new dependency. Headless mode uses a dummy audio driver, so it cannot establish that the player actually hears feedback. An editor import check is not a gameplay test.

**Alternatives considered:** A third-party test framework would add a dependency for a small first slice; add one only if the project later demonstrates a need. External sounds would require provenance and licensing checks. Silent merges contradict the constitution.

Sources: [Command-line tutorial](https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html), [SceneTree](https://docs.godotengine.org/en/stable/classes/class_scenetree.html).

## Android Verification

**Decision:** Keep the implementation offline and mobile-compatible, and require a separately recorded Android export and device/emulator test before declaring target-platform completion.

**Rationale:** Windows testing and Godot's mobile-compatible APIs do not prove Android SDK/export setup, touch behavior, filesystem recovery, safe-area handling, or device readability. The current project has not verified Android tooling.

**Alternatives considered:** Claiming Android support from architecture or desktop emulation alone would misstate the evidence. Installing tools or changing deployment scope is outside this planning phase.
