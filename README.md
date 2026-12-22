# Neovim configuration

Personal Neovim configuration targeting **Neovim 0.13.x**, built around native LSP APIs, `lazy.nvim`, the rewritten `nvim-treesitter` main branch, Blink completion, Snacks for general UI/discovery, Oil for filesystem editing, and a deliberately small set of focused plugins.

The configuration follows one rule wherever practical: **use Neovim core or an already-installed platform plugin before adding another single-purpose plugin**.

## Requirements

### Required

- **Neovim 0.13.x or newer**.
- `git`, `curl`, `tar`, `gzip`, and `unzip`.
- A C/C++ compiler toolchain.
- `tree-sitter` CLI **0.26.1+**, preferably from the system package manager.
- `ripgrep` (`rg`) and `fd` for Snacks picker.
- A Nerd Font for icons.

### Recommended / feature-specific

- `wl-copy`/`wl-paste` on Wayland or another Neovim clipboard provider.
- `lazygit` for `<leader>L`.
- `zsh` for the configured Snacks terminal.
- `silicon` for code screenshots.
- Language runtimes for the languages you actually use. Mason installs editor tooling; it does not replace a JDK, .NET SDK, Go, Rust, Node.js, Python, etc.

## Installation

Back up an existing configuration first, then clone this repository to Neovim's config directory:

```sh
git clone <repository-url> ~/.config/nvim
nvim
```

After the first plugin bootstrap, run:

```vim
:Lazy install
:Lazy clean
:MasonInstallAll
:TSInstallAll
:checkhealth
```

`nvim-treesitter` installation is asynchronous, so `:TSInstallAll` can return before every parser has finished compiling.

## Tool manifests and bootstrap commands

Tooling stays deliberately simple and explicit:

- `lua/tools/mason.lua` — one plain `M.packages` list of external LSP servers, linters, and formatters managed by Mason.
- `lua/tools/treesitter.lua` — the Tree-sitter parser list used by this config.
- `lua/tools/lsp.lua` — the LSP config-name list plus the small set of server overrides used by `vim.lsp.config()` / `vim.lsp.enable()`.

There is intentionally no Mason profile layer and no `mason-lspconfig.nvim` mapping layer. Mason installs binaries; Neovim enables LSP configs. The two lists remain readable enough to maintain directly. The Go toolchain is kept intact, including `gopls`, `golangci-lint-langserver`, `golangci-lint`, `gofumpt`, `golines`, and `revive`.

### `:MasonInstallAll[!]`

Installs the packages declared in `lua/tools/mason.lua`.

```vim
:MasonInstallAll
```

installs missing configured packages.

```vim
:MasonInstallAll!
```

reinstalls the complete configured package list. This is useful after a registry update or when repairing a broken tool installation.

### `:TSInstallAll[!]`

Installs all parsers declared in `lua/tools/treesitter.lua` through the current `nvim-treesitter` main-branch API.

```vim
:TSInstallAll
```

installs missing parsers.

```vim
:TSInstallAll!
```

forces reinstall of the configured parsers.

Parser installation is capped at four parallel jobs.

### Related maintenance commands

```vim
:Lazy update
:MasonUpdate
:TSUpdate
:checkhealth
```

After a large `nvim-treesitter` update, run `:TSUpdate` so installed parsers and queries stay in sync with the plugin.

## Architecture

```text
init.lua
├── snippets/
│   ├── package.json
│   └── lua.json
└── lua/
    ├── user/
    │   ├── keymaps.lua
    │   ├── options.lua
    │   ├── commands.lua
    │   ├── registers.lua
    │   └── lazy.lua
    ├── lsp/
    │   ├── init.lua
    │   └── opts.lua
    ├── tools/
    │   ├── lsp.lua
    │   ├── mason.lua
    │   └── treesitter.lua
    └── plugins/
        └── *.lua
```

`lazy.nvim` uses `defaults.lazy = true`, so each plugin must either have a real trigger (`keys`, `cmd`, `event`, `ft`), be loaded as a dependency, or explicitly use `lazy = false`.

Intentional eager exceptions include:

- `nvim-treesitter`, because the rewritten main branch does not support plugin-manager lazy-loading.
- `oil.nvim`, because it owns directory buffers and needs to be available before directory editing begins.
- `mini.icons`, because it supplies the shared icon API and its compatibility layer before consumers load.
- Mason, so its registry APIs and bootstrap commands are always available.
- Snacks, because several UI and integration modules are shared across the config.

Warp is key/command-triggered, Differ is command-triggered, and Celeste Comment loads when editing a file (or on `VeryLazy` for a new empty session). Lazy-loading remains the responsibility of `lazy.nvim`.

## LSP

LSP setup uses Neovim's native API:

```lua
vim.lsp.config(...)
vim.lsp.enable(...)
```

The legacy `require("lspconfig").SERVER.setup(...)` path is intentionally not used.

Configured servers live in `lua/tools/lsp.lua`. That file keeps a plain server-name list and only two explicit overrides: Rust uses Clippy for checks, and EmmyLua receives Neovim runtime/plugin libraries when the workspace is this Neovim config. TypeScript uses the normal `ts_ls` configuration from `nvim-lspconfig`; there is no additional TypeScript wrapper plugin.

The project `.emmyrc.json` no longer contains machine-specific `/home/...` library paths and now declares `LuaJIT`. Neovim-specific library paths are derived at runtime from `vim.env.VIMRUNTIME` and `stdpath("data")`, so the config is portable between machines. Blink v1 already augments the wildcard LSP capabilities on modern Neovim, so the LSP setup does not duplicate completion-capability plumbing.

## Tree-sitter

The config follows the rewritten `nvim-treesitter` main-branch model:

- plugin-manager lazy-loading is disabled;
- parsers are installed with `require("nvim-treesitter").install(...)`;
- highlighting is enabled with `vim.treesitter.start()`;
- `:TSUpdate` is the plugin update build step.

Do not copy legacy `nvim-treesitter.configs.setup({ ensure_installed = ... })` examples from the old branch into this configuration.

## Completion and snippets

Completion is provided by **Blink v1.x**. The config intentionally stays on the stable v1 line instead of following Blink v2 development.

The completion stack is now:

- Blink built-in LSP source;
- Blink built-in path source;
- Blink built-in buffer source;
- Blink built-in snippet source;
- `friendly-snippets` as the shared snippet collection;
- Neovim's native `vim.snippet` engine.

LuaSnip and `lspkind.nvim` are not required.

Blink automatically reads VSCode-style personal snippets from `~/.config/nvim/snippets/`. The old custom `Plugin` LuaSnip snippet has been converted to `snippets/lua.json`. If `vim.g.vscode_snippets_path` points to another VSCode-style snippet directory, that directory is also searched.

Current Blink-specific choices include:

- Enter-style completion mappings;
- `<Tab>` / `<S-Tab>` for native snippet jumps and completion navigation;
- ghost text;
- automatic documentation with a small delay rather than opening it on every selection immediately;
- LSP signature help;
- `label_description` in the completion menu, useful for module/import context;
- file icons for path completion through the native `mini.icons` API. A single compatibility layer lets other consumers use the devicons API without installing a second icon provider.

## File discovery and filesystem editing

The normal fuzzy-discovery workflow is **Snacks picker**:

- `<leader>f` — files;
- `<leader>s` — live grep;
- `<leader>S` — resume the previous picker;
- `<leader>xx` — diagnostics;
- `<leader>xX` — current-buffer diagnostics;
- `<leader>u` — undo history.

The standalone Telescope config has been removed.

`Arduino-Nvim` is a local optional plugin and still declares Telescope as one of its own dependencies. Therefore Telescope may still be installed/loaded when that local Arduino integration is present, but it is no longer part of the normal editor workflow.

**Oil** remains the filesystem editor. It is intentionally not replaced by Snacks explorer because Oil's editable-buffer model is a distinct workflow rather than another fuzzy picker.

Useful Oil mappings include:

- `l` — open/select entry;
- `h` — parent directory;
- `<C-s>` — vertical split;
- `<C-h>` — horizontal split;
- `<C-t>` — tab;
- `g.` — toggle hidden files;
- `g\\` — toggle trash view.

`oil-lsp-diagnostics.nvim` remains as an Oil dependency. `oil-git.nvim` was removed because its uncached Git-status refresh runs whenever Oil opens a directory and can make directory transitions visibly stall in repositories. Gitsigns and Differ still provide the normal Git workflow, while Oil navigation no longer waits on directory-level Git decoration. Snacks receives Oil rename/move events so attached LSP clients can be notified about file renames.

## Working-set navigation: Warp

`warp.nvim` provides persistent project-local file bookmarks and is loaded only when its keys or commands are used.

| Mapping | Action |
| --- | --- |
| `<A-d>` | Toggle Warp list |
| `<A-e>` | Add current file |
| `<A-1>` … `<A-4>` | Jump to slot 1 … 4 |
| `l` / `<CR>` (list) | Open selected item |
| `<C-v>` / `<C-w>v` (list) | Open in vertical split |
| `<C-x>` / `<C-w>s` (list) | Open in horizontal split |
| `<C-t>` (list) | Open in new tab (small local adapter using Warp's public API) |
| `<C-k>` / `<C-j>` (list) | Reorder |
| `dd` (list) | Remove selected item |
| `g?` (list) | List help |

Warp uses its own persistence format. Existing Harpoon bookmarks are not automatically imported; add files to Warp once for each working set.

## Terminal

`toggleterm.nvim` has been removed in favor of **Snacks terminal**.

The migration preserves the behavior that mattered in the old config:

- shell is still `zsh`;
- `<leader>t` toggles the terminal;
- the same terminal process is kept alive while its window is hidden;
- one terminal object is reused for the whole Neovim session even if Neovim's cwd later changes;
- `<Esc>` leaves terminal-input mode with a single press, matching the old mapping.

This last point is deliberate: raw `Snacks.terminal.toggle()` identifies terminals by command, cwd, environment, and count. The config instead holds a reference to the main terminal object so changing cwd does not silently create a second shell.

Neither ToggleTerm nor this Snacks setup persists the shell process across Neovim restarts. If the workflow later grows to multiple numbered terminals, named terminals, `TermExec`, send-to-terminal operations, or mixed layouts, ToggleTerm would again provide meaningful functionality rather than being redundant.

## Comments

`celeste3z/celeste_comment.nvim` supplies linewise and blockwise operators, Tree-sitter-aware comment resolution, cursor tracking and native multicursor support. It replaces the former two-plugin commenting stack.

- `<A-/>` toggles line comments in Normal, Visual and Insert modes.
- `gc{motion}`, `gcc`, Visual `gc` — line comments.
- `gb{motion}`, `gbc`, Visual `gb` — block comments.
- `gco`, `gcO`, `gcA` — insert a comment below, above, or at end of line.

Neovim's filetype comment settings are left intact for other consumers. Test mixed-language buffers such as JSX/TSX and the 0.13 multicursor workflow on first use.

## Symbols, diagnostics, and code actions

Snacks picker now owns the searchable diagnostics, symbol, LSP-location and quickfix interfaces. Dropbar still provides contextual navigation in the winbar.

- `<leader>a` — document symbols in a right-hand picker.
- `<leader>xs` — document symbols (same picker).
- `<leader>xl` — combined LSP locations (definitions, references, implementations, type definitions and declarations).
- `<leader>xx` — workspace diagnostics.
- `<leader>xX` — current-buffer diagnostics.
- `<leader>xL` — location list.
- `<leader>xQ` — quickfix list.
- `<leader>xt` — TODO comments.

These are searchable pickers, not persistent diagnostic panels. Native `:copen` and `:lopen` remain available for persistent lists.

`actions-preview.nvim` remains for the dedicated code-action preview workflow. Native `vim.lsp.buf.code_action()` is also available through `<F4>` / `gra`. Native `grr` is the references mapping; the old shorter `gr` override has been removed so the `gr*` family can work without a competing short mapping.

## Utility plugins

The utility layer is intentionally evaluated by **capability**, not by raw plugin count.

### Removed or absorbed by core / existing plugins

- `fidget.nvim` was removed. Lualine now combines Neovim generic progress via `vim.ui.progress_status()` with LSP work-done progress via `vim.lsp.status()`, and refreshes on both `Progress` and `LspProgress`. This keeps progress visible without a separate progress UI plugin.
- `cyberdream.nvim` is intentionally kept. Ayu remains the active editor colorscheme, while Lualine uses its Cyberdream theme; Cyberdream is also available for quick manual colorscheme switching.
- `which-key.nvim` no longer owns ordinary mappings. Each mapping now lives with the plugin or core module that implements it. Which-key remains only as a discoverability UI and for group metadata. Removing Which-key later will therefore not remove editor functionality.
- Floating-window border style is now centralized with Neovim `winborder = "rounded"`. Mason and Oil inherit it instead of carrying duplicate border settings.

### Kept intentionally

- `nvim-autopairs` stays because Neovim/Blink snippet support does not provide general delimiter pairing while typing. Its config is now just `opts = {}` because the old explicit exclusions match current upstream defaults.
- `guess-indent.nvim` stays because built-in EditorConfig only helps when a project has an EditorConfig file. Guess-indent handles arbitrary existing files. It now loads on `BufReadPre` / `BufNewFile`, rather than `VeryLazy`, so a file passed directly to `nvim file` is not missed. The previous option table was removed because it duplicated upstream defaults exactly.
- `Snacks.words` owns LSP document-reference highlighting and navigation. `]]` / `[[` jump between highlighted references when supported and otherwise use native section motions. Buffer-local filetype mappings take precedence; the previous Tree-sitter/regex fallback is intentionally not reimplemented.
- `gx.nvim` stays because it provides more than Neovim's native `gx`: GitHub issue resolution, package/dependency handlers, Go-package handling, and web-search fallback. The obsolete `vim.g.netrw_nogx` setting was removed because modern Neovim owns native `gx` rather than netrw.
- `dropbar.nvim` stays because Neovim has a winbar primitive but no native breadcrumb/symbol-context UI comparable to Dropbar.
- `oil.nvim` stays, but its setup now contains only real deviations from upstream defaults; copied defaults for columns, cursor constraints, standard keymaps, natural sorting, and popup borders were removed. `oil-git.nvim` was removed after tracing a directory-navigation delay to its uncached Git-status refresh.
- `todo-comments.nvim` stays because it adds syntax highlighting and structured TODO discovery rather than just grep. It is now connected to the existing UI stack with `]t` / `[t`, `<leader>xt` via Snacks picker. Its Plenary dependency remains intentional.
- `lualine.nvim` stays because replacing branch/diff/diagnostic components with a hand-written statusline would trade one maintained plugin for more custom statusline code. `globalstatus = true` gives Lualine sole ownership of the global statusline; the palette remains Cyberdream while the editor uses Ayu.
- `which-key.nvim` stays for key discovery, but is no longer a dependency of the keymap architecture.

`bg.nvim` is also kept, but its spec now points at the canonical `typicode/bg.nvim` repository rather than the older repository path.

## Git

- `gitsigns.nvim` stays for inline hunks and lightweight buffer-local Git operations.
- `undont/differ.nvim` provides repository-scale diff, history and merge tools. It is lazy-loaded by `:Differ` and uses a stacked, wrapped diff with an eight-line file panel at the bottom, plus a bottom history panel.
- Snacks provides `<leader>L` for Lazygit.

| Command / key | Action |
| --- | --- |
| `:Differ` | HEAD versus working tree |
| `:Differ log` | File history |
| `:Differ mergetool [path]` | Resolve conflicts |
| `dl` | Toggle stacked/split diff |
| `dd` | Toggle file panel |
| `]x` / `[x` | Next/previous conflict in merge tool |
| `]f` / `[f` | Next/previous file |
| `g?` | Local keymap help |

The merge tool has its own layout, independent of the stacked diff setting. The optional GitHub PR sidecar is not built or configured by this setup. Test conflict resolution in a throwaway repository before relying on it in a real merge.

## Selected keymaps

Mappings are defined next to the feature that owns them (plugin spec or `lua/user/keymaps.lua`). Which-key only displays them; it is not responsible for creating the editor workflow.

| Mapping | Action |
| --- | --- |
| `<leader>e` | Oil explorer |
| `<leader>f` | Snacks files |
| `<leader>s` | Snacks live grep |
| `<leader>S` | Resume Snacks picker |
| `<leader>xx` | Workspace diagnostics picker |
| `<leader>xX` | Buffer diagnostics picker |
| `<leader>xt` | TODO comments in Snacks picker |
| `]t` / `[t` | Next / previous TODO comment |
| `]]` / `[[` | Next / previous LSP reference (native section motion without LSP support) |
| `<leader>c` | Save and run current file |
| `<leader>C` | Close Code Runner terminal |
| `<leader>l` | Code actions preview |
| `<leader>a` / `<leader>xs` | Snacks document symbols |
| `<leader>xl` | Combined LSP locations |
| `<leader>xL` / `<leader>xQ` | Location / quickfix list picker |
| `grr` | Native LSP references |
| `<A-/>` | Toggle line comments |
| `<leader>t` | Persistent Snacks zsh terminal |
| `<leader>L` | Lazygit |
| `<leader>9s` | Sudo-write current buffer |
| `<A-d>` | Warp quick menu |
| `<A-e>` | Add current file to Warp |
| `<A-1>` … `<A-4>` | Warp direct slots |

The config also defines `langmap` so normal-mode commands continue to work while a Russian keyboard layout is active.

## Sudo write

`:Suw` writes the current buffer through `sudo dd`.

The sudo password is sent to the child process through stdin and is not embedded in `sh -c` or command-line arguments. The temporary file is cleaned up on success and on an empty-password abort.

## AI

There is deliberately **no in-Neovim AI plugin stack** in this configuration.

The previous Avante/Minuet-related specs and their optional UI/provider dependencies were removed. AI tooling can be used externally without making it part of Neovim's startup, dependency graph, completion path, or maintenance surface.

## Local / optional plugins

Some specs exist only when a local dependency is available:

- `Arduino-Nvim` — loaded from `~/Personal/arduino/Arduino-Nvim` for the `arduino` filetype. It currently declares Telescope as a dependency.
- `cdw-relay.nvim` — loaded from `~/Projects/mine/cdw/cdw-relay.nvim` when that directory exists.
- `esp32.nvim` — enabled only when `NVIM_ESP32=1`.

They are not required for the rest of the configuration to start.

## Compatibility and maintenance notes

The 0.13 revision preserves the native LSP and Tree-sitter architecture, the Mason/Tree-sitter installation commands, Blink v1, user snippets, the two themes, Code Runner, custom `:Suw`, local plugins, Which-key, scrolling animation, statuscolumn and Oil diagnostics.

Notable changes:

- `vim.hl.hl_op()` for yank highlighting; `buf` for buffer-local keymaps; buffer `channel` for terminal job IDs.
- Neovim 0.13's built-in directory browser is disabled in favor of Oil.
- Redundant default options and global `smartindent` removed; filetype indentation and Guess-indent are retained.
- Persistent undo uses Neovim's default XDG state directory. To retain old undo history, copy the files from `~/.vim/undodir/` into `stdpath("state") .. "/undo"` on your own machine before deleting the old directory.
- Save mappings report write errors instead of suppressing them.
- Diagnostic/list keys are grouped under `<leader>x`; the direct grep and Code Runner mappings remain unchanged. The native `gr*` LSP prefix is no longer shadowed by `gr`. Former `<leader>sd`, `sD`, `st`, `cs`, and `cl` actions are now under `<leader>xx`, `xX`, `xt`, `xs`, and `xl`, respectively; use `grr` for references.
- `timeoutlen = 500` gives the remaining intentional short/long prefix combinations (such as the outline and optional Arduino mappings) more time.
- Both Ayu and Cyberdream stay installed; `globalstatus = true` is owned by Lualine.
- The active Snacks modules, including `scroll` and `statuscolumn`, stay enabled. The Oil diagnostic integration is retained as well.
- `mini.icons` is the only installed icon provider, with a compatibility mock for plugins using the devicons module.
- `lazy.nvim` remains in charge of loading and locking plugins; `vim.pack` is not used.

The existing commits of retained plugins are preserved in `lazy-lock.json`. The four new dependencies are not assigned fabricated commit hashes: Lazy installs them and records their resolved commits during the first install. No global update of retained dependencies is part of this migration. Use `:Lazy update` separately if you want to update all pinned plugins.

This revision was statically checked against the 0.13 help and upstream plugin docs, but not launched in Neovim 0.13. Local plugins are conditional and their source is not included in this archive.

## `:checkhealth` notes

Not every warning is a configuration bug:

- Mason may report missing language runtimes needed only for languages you actually use.
- Differ's optional PR sidecar is not needed for local diff and merge workflows.
- Snacks image health can report missing Kitty/WezTerm/Ghostty graphics support even when the image module is disabled.
- Which-key can report prefix overlaps for operators, Celeste Comment mappings, or the optional Arduino mappings as informational warnings.

After changing the plugin graph, run:

```vim
:Lazy sync
:checkhealth
:checkhealth vim.deprecated
:ConformInfo
```

For tool bootstrap failures, run `:MasonInstallAll` and `:TSInstallAll`, restart Neovim, then run `:checkhealth` again.

### First-run smoke test

1. Run `:Lazy install`, then `:Lazy clean`, and restart; check the four newly installed plugins and commit entries.
2. Open a file with an LSP server attached and try `]]`, `[[`, `<leader>xs`, `<leader>xl`, `<leader>xx`, and `<leader>xt`.
3. Try `<A-/>` in all three modes and `gbc` in a language with block comments; check native multicursor separately.
4. Add two files with `<A-e>`, open the list with `<A-d>`, reorder them, and try slots, splits and the tab mapping. Restart and check persistence.
5. In a disposable Git repository, open `:Differ`, test `:Differ mergetool`, verify the result and Git index, and ensure the bottom panel fits your terminal.
6. Check Blink path icons, Oil diagnostic decorations, Lualine in multiple splits, and Snacks terminal reuse. Run `:checkhealth vim.deprecated` after using lazy-loaded features, not only after startup.
