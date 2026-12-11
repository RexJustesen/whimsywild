# Godot and VS Code Development Setup

**Last checked:** 2026-12-11  
**Project status:** Engine, editor integration, workspace-scoped Godot MCP server, and a minimal project scaffold are in place; gameplay implementation has not started.

## Recommended toolchain

| Tool | Recommendation | Evidence and role |
| --- | --- | --- |
| Godot Engine | Godot 4.8 stable, standard GDScript build | The official stable Windows download. WinGet verified the published package SHA-256 at install time, and the executable has a valid Windows code signature from Prehensile Tales B.V. |
| Godot Tools for VS Code | `geequlim.godot-tools` 2.7.1 | Official Godot organization plugin, recommended by Godot's external-editor docs. Provides GDScript completion, navigation, diagnostics, formatting and debugger support, plus `.tscn`/`.tres` and shader editing features. At review time, Marketplace showed 788,730 installs and 56 ratings; the GitHub project showed about 2.1k stars. Adoption is a useful signal, not a substitute for QA. |
| AI coding workflow | Existing Copilot agent in VS Code, using the Godot Tools language/debug support and Godot's CLI | Keeps source edits in the requested editor and lets agents run project commands once an actual game project and tests exist. No additional paid service is required. |
| Godot MCP bridge | Workspace-scoped, pinned source build of `Coding-Solo/godot-mcp` | Adds Godot version/project inspection, editor/game launch, debug output, and scene/resource tools to Copilot. The 3D-only tool is excluded. No tool calls are auto-approved. |

Godot itself recommends the official VS Code plugin. Its Marketplace listing exposes a rating count, not a rating average in the data checked here, so no star average is claimed.

## Installed on this Windows machine

- Godot Engine **4.8.stable.official.6b1d9928d**, standard Windows x86_64 build, installed per-user through WinGet from the official Godot GitHub release.
- Published WinGet installer SHA-256 verified by WinGet: `a7e86c1dcbf8a1846f5f26c3d35a2bdd222459b5fc74c52f13f4422941e38001`.
- `Get-AuthenticodeSignature` reported **Valid**, signer **Prehensile Tales B.V.**
- VS Code extension **Godot Tools 2.7.1** installed. The VS Code user setting `godotTools.editorPath.godot4` points to the installed engine executable; this machine-specific setting is intentionally not stored in the repository.
- WinGet added the Godot package directory to the per-user `PATH`. Restart VS Code to refresh the environment of its already-running process and terminals.

## Day-to-day editing

Open the Godot project folder in VS Code and open the same project in Godot when the project is created. The extension's launch/debugger commands and F5 workflow depend on a real Godot project.

For Godot to open scripts in VS Code, use **Editor > Editor Settings > Text Editor > External**:

- Enable **Use External Editor**.
- Set the executable to the VS Code `code.cmd` launcher.
- Use `{project} --goto {file}:{line}:{col}` as the flags if Godot does not auto-detect them.
- Enable **Auto Reload Scripts on External Change** so Godot picks up edits made in VS Code.

Godot's LSP and DAP need an editor instance running for the project. The Godot Tools extension can also launch a headless language-server instance; configure the engine path via `godotTools.editorPath.godot4` if needed.

Typical commands, once a game project exists:

```powershell
godot --editor --path <project-directory>
godot --headless --editor --path <project-directory> --quit
```

The headless editor command is useful for editor/import validation, not a substitute for gameplay tests.

The initialized repository now contains an empty `Node2D` main scene and workspace tasks for opening the editor, validating/importing the project, and running the project. VS Code task commands use the configured `godotTools.editorPath.godot4` setting because the per-user WinGet installation does not provide a `godot.exe` command alias in the current shell. The `Godot: Launch Project` debugger profile uses the Godot Tools extension.

The initial display baseline is a 720×1280 portrait viewport, 450×800 desktop preview window, `canvas_items` stretching, and the compatibility renderer. The pending-approval art directory contains `.gdignore`, preventing Godot from importing unapproved reference assets into its resource database.

## AI-agent integration

Use the installed official extension for editor-aware GDScript work, and let the existing VS Code agent use reviewed project scripts and the Godot CLI for tests. This is the least-surprising setup for code edits and does not add another service or package runtime.

Godot does **not** ship an official MCP server. The community [`Coding-Solo/godot-mcp`](https://github.com/Coding-Solo/godot-mcp) repository is MIT-licensed and showed about 7k GitHub stars when checked. Stars measure popularity, not security or suitability.

The source is installed under `%LOCALAPPDATA%\Programs\Whimsywild\godot-mcp-1209744` at commit `1209744fad78f3998f98c7394fd0f6ef50da5281` (the April 16, 2026 fix for arbitrary GDScript instantiation in `add_node`/`create_scene`). I did **not** use the published npm package: its latest `0.1.1` release predates that source fix. During setup, the dependency lock was updated to `@modelcontextprotocol/sdk` 1.32.2, Axios 1.22.0, and Zod 4.6.7; the source built successfully and `npm audit` reported zero vulnerabilities.

The workspace-root `.mcp.json` exposes 13 relevant tools and intentionally omits the 3D `export_mesh_library` tool. VS Code's workspace-root MCP setting is enabled in the user profile. Reload VS Code and trust the server when prompted before using it. The config contains no auto-approval setting; Copilot's normal tool approval controls remain in effect. The MCP process runs with the current user's permissions, and its project-path inputs are not sandboxed to this workspace. Review each launch, run, or edit call before approving it, especially before opening an untrusted Godot project.

## Verification performed

- `godot --version` equivalent via the installed editor executable reported `4.8.stable.official.6b1d9928d`.
- Godot Tools appears in VS Code's installed extension list as `geequlim.godot-tools@2.7.1`.
- A temporary, empty Godot project opened and exited successfully using the console executable with `--headless --editor --path ... --quit`. The temporary project was removed afterward.
- The MCP server completed a stdio handshake, advertised 14 upstream tools, reported the installed Godot version, and rejected `res://evil.gd` as a scene root class without modifying the workspace. The workspace config exposes 13 tools.
- `npm run build` passed, and the full `npm audit` reported zero vulnerabilities after dependency updates.
- No game, scene, gameplay test, Android export, or production asset was created or tested.

## Sources

- [Official Godot Windows download](https://godotengine.org/download/windows/)
- [Godot 4.8 stable release](https://github.com/godotengine/godot/releases/tag/4.8-stable)
- [Godot's external editor documentation](https://docs.godotengine.org/en/stable/tutorials/editor/external_editor.html)
- [Official Godot VS Code plugin](https://github.com/godotengine/godot-vscode-plugin)
- [Godot Tools Marketplace listing and feature/review counts](https://marketplace.visualstudio.com/items?itemName=geequlim.godot-tools)
- [Community Godot MCP candidate](https://github.com/Coding-Solo/godot-mcp)
- [Godot MCP source fix for arbitrary GDScript instantiation](https://github.com/Coding-Solo/godot-mcp/pull/99)
- [Godot MCP project-path command-injection advisory](https://github.com/Coding-Solo/godot-mcp/security/advisories/GHSA-8jx2-rhfh-q928)
- [VS Code Copilot MCP configuration reference](https://code.visualstudio.com/docs/agents/reference/mcp-configuration)
