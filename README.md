# Neovim development configuration

Standalone Neovim uses a VS Code-style dark workspace. VS Code Neovim keeps VS Code's UI, completion, language extensions, and terminal.

## Layout

```text
init.lua                        shared settings, then host selection
lua/core/                       shared options, editing mappings, editing plugins
lua/config/lazy.lua             plugin bootstrap and host conditions
lua/standalone/                  native Neovim navigation, terminal, tasks, LSP
lua/standalone/plugins/          one feature per plugin file
lua/vscode_neovim/               VS Code command mappings only
lua/backup/                     existing inactive backup, not imported
jetbrain/                       untouched
vscode/                         untouched
```

The extension sets `vim.g.vscode`; no manual mode switch is needed. Standalone plugins remain in lazy.nvim's manifest with a false condition in VS Code, so cleaning plugins in that host does not remove the standalone installation. The VS Code colorscheme plugin also exports a module called `vscode`: it is intentionally never loaded in extension mode.

Preserved conventions: Space leader, `jk` to leave Insert mode, four-space expanded indentation, clipboard-preserving deletes/changes/visual paste, existing Telescope shortcuts, nvim-cmp/LuaSnip, surround/autopairs, and C/C++ support. Built-in EditorConfig can override indentation per project.

## Prerequisites and installation

- **Neovim 0.12+**, with stable **0.12.6** selected for this setup.
- Git, Node/npm, and the .NET SDK. The installed .NET 10 SDK supports the selected Roslyn server; a project's `global.json` still controls its SDK.
- **Go SDK** for Go completion, formatting, build, and run. This configuration does not install the SDK.
- **ripgrep** (`rg`) for project-wide text search.
- A C compiler, curl, and tar for Treesitter parser compilation.
- Explorer file/folder icons use nvim-web-devicons. Select a Nerd Font in your terminal (for example CaskaydiaCove Nerd Font) if the icons appear as boxes.

Windows commands, where needed:

```powershell
winget upgrade --id Neovim.Neovim --exact --source winget
winget install --id BurntSushi.ripgrep.MSVC --exact --source winget --scope user
winget install --id GoLang.Go --exact --source winget
```

After installing Go or changing PATH, restart your terminal and VS Code. Check `nvim --version`, `go version`, `node --version`, `dotnet --list-sdks`, and `rg --version` in an ordinary terminal.

1. Open a project with `nvim .`.
2. lazy.nvim installs missing editor plugins.
3. Mason installs missing language tools shortly after standalone startup.
4. If a download fails, inspect `:MasonLog`, then retry `:MasonToolsInstall`.
5. After installing Go, run `:MasonToolsInstall` to install gopls/goimports immediately.
6. `:checkhealth`, `:checkhealth vim.lsp`, `:checkhealth nvim-treesitter`, and `:ConformInfo` help diagnose missing tools.

Mason manages clangd, Lua LS, TypeScript LS, ESLint LS, HTML/CSS/JSON LS, Roslyn, Prettier, StyLua, the native tree-sitter CLI, and (when Go is available) gopls/goimports. The CLI uses Mason's native release binary, not an npm wrapper. Parsers install automatically once the compiler is available; restart or revisit a buffer after the first parser installation.

Roslyn uses the maintainer-recommended `Crashdummyy/mason-registry` package **roslyn**, because the standard registry's server version was below the plugin's required minimum when configured. Do not additionally enable OmniSharp or a second Roslyn client.

Plugin commits are recorded in `lazy-lock.json`. Use `:Lazy restore` to reproduce them and `:Lazy update` when deliberately updating. Mason package versions are independent; inspect `:Mason` before `:MasonToolsUpdate`.

## Workspace and navigation

Explorer opens on the left for a normal single-file/directory launch. File tabs and the editor occupy the right. The terminal opens across the bottom with **Space tt**. Explorer and terminal can be hidden independently.

| Shortcut | Action |
| --- | --- |
| Ctrl-h / Ctrl-l | Focus left / right |
| Ctrl-j / Ctrl-k | Focus down / up |
| Space e / Space fe | Toggle Explorer |
| Space fr | Reveal current file in Explorer |
| Space tt | Toggle the most recent terminal/task pane |
| Space tn | Open/reuse the interactive PowerShell terminal |
| Escape Escape | Leave terminal input mode |
| Shift-h / Shift-l | Previous / next file tab |
| Space bd | Close current file and switch to another file, preserving the editor pane |
| Space w / Space q | Save / quit the current window |
| jk | Leave Insert mode |

Directional shortcuts work in Normal, Insert, and terminal input modes, including the file tree. They navigate visible panes without wrapping or opening hidden panes. Entering a running terminal resumes input. They take precedence over the usual Ctrl-h/j/k/l editing or shell operations; ordinary Backspace is retained when the terminal distinguishes it from Ctrl-h. Telescope popups retain your previous Ctrl-j/k selection controls.

The terminal uses Windows PowerShell, so it does not depend on a private Codex runtime. Ctrl-C stops a running command. Project commands reuse the bottom pane and retain older output buffers; repeated invocation of the same running task focuses it instead of starting a duplicate.

## Search and language tools

| Shortcut | Action |
| --- | --- |
| Space ff | Find files |
| Space fg / Space fw | Search project text |
| Space fb | List buffers |
| Space fh | Search help |
| Space fp | Command palette |
| Space fk | Search keybindings |
| gd / gD | Definition / declaration |
| gr / gi / gt | References / implementation / type definition |
| K / Space ks | Hover / signature help |
| Space rn / Space ca | Rename / code action |
| [d / ]d | Previous / next diagnostic |
| Space de / Space dl | Line diagnostics / diagnostic list |
| Space f / Space cf | Format buffer or visual selection |
| Ctrl-Space | Request completion |
| Enter | Accept completion |
| Tab / Shift-Tab | Completion/snippet navigation; ordinary Tab when no completion/snippet applies |

Formatting is **manual**, never on save. The shorter Space f mapping shares a prefix with search mappings; Space cf is the unambiguous alternative.

- React/TypeScript/JavaScript use TypeScript LS; HTML/CSS/JSON have their own servers.
- ESLint diagnostics/code actions follow the project's ESLint installation and configuration.
- Prettier uses a project-local executable/configuration when present, falling back to Mason's executable.
- C# uses Roslyn's formatter and project/editorconfig rules; C/C++ uses clangd.
- Go uses goimports followed by gofmt; Lua uses StyLua.
- Markdown renders headings, code blocks, tables, and checkboxes in normal viewing. **Space mp** toggles rendering; source remains editable. Links use Neovim's normal `gx` behavior. Browser previews are not included.

## Build and run

**Space pb** / **Space pr**, or `:ProjectBuild` / `:ProjectRun`, save the current modified file and execute in the bottom terminal:

| Current file/project | Build | Run |
| --- | --- | --- |
| C# in a .csproj | dotnet build for the nearest project | dotnet run --project for the nearest project |
| Go module | go build ./... from module root | go run . from the current package directory |
| Frontend package.json | build script, or script chooser | dev/start script, or script chooser |

Frontend commands respect `packageManager` or npm/pnpm/yarn/bun lockfiles. Install the project's dependencies with its own package manager before running. A Go run target must be a main package. If a C# directory contains multiple projects, open a source file within the intended project's directory or use the terminal to specify a project explicitly.

Open a file inside a member module before invoking Go tasks from a multi-module workspace; a go.work directory alone is not a buildable module.

This phase covers ASP.NET Core backend/API projects. Razor/Blazor authoring, an integrated debugger, and a test-runner UI are not configured.

## VS Code Neovim

Use the installed Neovim executable at `C:\Program Files\Neovim\bin\nvim.exe` and this existing configuration directory. No files in the repository's `vscode/` or `jetbrain/` directories are changed.

VS Code supplies language support through its own extensions. The Lua extension module supplies modal editing and host command mappings:

- Space w/q: save/close editor.
- Space f/ff: Quick Open (your existing extension convention).
- Space fg/fw: Find in Files.
- Space fp: command palette.
- Space fe: Explorer.
- Space tt: toggle terminal.
- Space cf: format document.

### Optional host bindings for complete directional navigation

**This configuration has not applied these VS Code settings.** Lua can act on keys delivered from the editor, but it cannot capture input while Explorer or the integrated terminal has focus. Default VS Code Neovim passthrough also excludes some Insert-mode keys.

To complete navigation, open VS Code's **Preferences: Open Keyboard Shortcuts (JSON)** and merge the following entries into its existing array. They operate in editors, the file tree, and the terminal while leaving unrelated text inputs alone:

```jsonc
[
    {
        "key": "ctrl+h",
        "command": "workbench.action.navigateLeft",
        "when": "editorTextFocus || terminalFocus || (sideBarFocus && activeViewlet == 'workbench.view.explorer' && !inputFocus)"
    },
    {
        "key": "ctrl+l",
        "command": "workbench.action.navigateRight",
        "when": "editorTextFocus || terminalFocus || (sideBarFocus && activeViewlet == 'workbench.view.explorer' && !inputFocus)"
    },
    {
        "key": "ctrl+j",
        "command": "workbench.action.navigateDown",
        "when": "editorTextFocus || terminalFocus || (sideBarFocus && activeViewlet == 'workbench.view.explorer' && !inputFocus)"
    },
    {
        "key": "ctrl+k",
        "command": "workbench.action.navigateUp",
        "when": "editorTextFocus || terminalFocus || (sideBarFocus && activeViewlet == 'workbench.view.explorer' && !inputFocus)"
    }
]
```

These direct VS Code bindings work in Insert mode as well and reserve these four keys for navigation. Keep Explorer visible on the left and the terminal panel below; the commands focus visible neighboring groups/views rather than opening a specific hidden view. VS Code's terminal normally already skips the shell for these commands. If custom `terminal.integrated.sendKeybindingsToShell` or `commandsToSkipShell` settings override that behavior, review those settings.

## Configuration checks

From this configuration directory, run:

```powershell
nvim --headless -i NONE -c "lua dofile('scripts/check-config.lua')"
nvim --headless -i NONE --cmd 'let g:vscode=1' -c "lua dofile('scripts/check-config.lua')"
nvim -i NONE -c "lua dofile('scripts/check-languages.lua')"
```

The first two check startup isolation, editing conventions, file tabs, Explorer navigation, terminal reuse, and syntax parsers. The language check creates temporary sample projects to verify actual server connections, TypeScript diagnostics, project-specific formatting, and frontend/C# builds. Run the last command in a terminal: Windows headless jobs can bypass terminal-buffer output. It requires the .NET 10 SDK and installed Mason tools; it reports Go integration as skipped when its SDK is absent.

## References

- [Neovim stable release](https://github.com/neovim/neovim/releases/latest)
- [VS Code Neovim keybinding passthrough](https://github.com/vscode-neovim/vscode-neovim#keybinding-passthroughs)
- [Roslyn plugin and installation requirements](https://github.com/seblyng/roslyn.nvim)
- [Treesitter requirements and API](https://github.com/nvim-treesitter/nvim-treesitter)
- [Go installation](https://go.dev/doc/install)
