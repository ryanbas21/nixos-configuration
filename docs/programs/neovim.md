# Neovim (nvf)

[← program notes](index.md) · modules: `modules/batman/nvf.nix`, `modules/batman/_nvf/default.nix`

## What and why

Neovim is built by **nvf** (github:NotAShelf/nvf, pinned `v26.07`), a
Nix-native Neovim distribution. It builds the wrapped editor, plugins, LSP
servers, Treesitter grammars, and Lua runtime from the Nix store. The existing
Lua configuration is sourced from the `ryan-nvim` flake input; Mason and
lazy.nvim are retired.

The editor runs under `NVIM_APPNAME=nvf`, separate from any hand-managed
Neovim configuration.

## Wiring

`modules/batman/nvf.nix` enables nvf for Linux Home Manager and imports
`./_nvf/default.nix` as the settings module. The settings module receives
`ryan-nvim` through `programs.nvf.settings._module.args`.

The manually imported `modules/batman/_nvf/default.nix` is only the
composition root:

| Path | Responsibility |
|---|---|
| `core.nix` | Runtime paths, aliases, Treesitter, and shared LSP plumbing |
| `modules/default.nix` | Explicitly imports each `modules/*.nix` feature |
| `modules/git.nix` | Gitsigns, Git conflict, Neogit, Diffview, and their keymaps |
| `modules/statusline.nix` | Lualine statusline and tabline |
| `modules/formatting.nix` | Conform formatter selection and format-on-save |
| `modules/diagnostics.nix` | nvim-lint rules that complement LSP diagnostics |
| `modules/neotest.nix` | Test runner, language adapters, and test keymaps |
| `modules/ufo.nix` | Folding configuration and fold keymaps |
| `modules/hover.nix` | Hover providers and hover keymaps |
| `modules/haskell-tools.nix` | Haskell Tools, snippets integration, and Haskell-only keymaps |
| `modules/blink.nix` | Blink completion, sources, and insert-mode keymaps |
| `modules/overseer.nix` | Task runner configuration and keymaps |
| `modules/package-info.nix`, `markview.nix` | Package metadata and Markdown preview |
| `modules/trouble.nix`, `snacks.nix` | Diagnostics UI, picker/explorer, and associated keymaps |
| `modules/terminal.nix`, `notifications.nix`, `which-key.nix` | Terminal, notifications, and key discovery |
| Other `modules/*.nix` | One focused plugin/feature per file, including Canola, inc-rename, MCPHub, and theme |
| `lsp/default.nix` | Explicitly imports each `lsp/*.nix` server module |
| `lsp/<server>.nix` | One server activation and its required executable(s) per file |
| `lazy-lsp.nix` | Loads the Lua LSP handlers and activates the discovered server registry |
| `packages.nix` | Shared formatter, linter, and plugin-library dependencies |
| `keymaps.nix` | Removed: plugin mappings now live with their plugin |
| `haskell-tools.nix` | Removed: Haskell mappings now live with Haskell Tools |

Both registries use explicit import lists. Adding a feature or server requires
adding its file to the corresponding `default.nix` import list, so Git-tracked
source contents and module registration cannot silently drift apart. Each
feature module owns its plugin setup and keybindings, so there is no central
keymap inventory.

The Lua tree at `${ryan-nvim}/nvim/.config/nvim` is prepended to runtimepath.
Its `lsp/*.lua` files remain the per-server Neovim configurations; the Nix
`lsp/*.nix` modules own server activation and Nix-provided executables.

## Language servers and formatting

The explicit native-LSP registry activates 28 servers. HLS is started separately by Haskell Tools to avoid a duplicate client. The setup includes
PureScript, ReScript, Elm, Python, Haskell Language Server, OCaml, Gleam,
TypeScript, and the existing web, shell, JVM, Rust, Go, Nix, and data-format
servers.

- **PureScript:** `purescriptls` is enabled and its executables are scoped to
  `lsp/purescriptls.nix` enables the server and provides the Node.js runtime.
  Nixpkgs does not package `purescript-language-server` or `purs-tidy`, so the
  project dev shell must expose both on `PATH`; Conform runs `purs-tidy` for
  `.purs` files and the LSP config also selects it as the formatter. The
  compiler (`purs`) and Spago also come from the project toolchain.
- **TypeScript and Effect:** `ts_ls` is retained for projects using
  `@effect/language-service`, because the tsserver plugin is not loaded by
  tsgo. The Effect plugin is injected only when the project has installed
  it. `tsgo` handles workspaces without the Effect plugin only when the project provides `@typescript/native-preview`; otherwise plain JavaScript and TypeScript projects fall back to `ts_ls`.
- **Python:** Pyright supplies language intelligence; Ruff supplies linting and the `ruff_format` formatter.
- **Elm, OCaml, Gleam, and Haskell:** `elmls` and the Elm compiler are
  provided by `lsp/elmls.nix`; formatters are `elm_format`, `ocamlformat`,
  `gleam`, and `ormolu`, respectively. HLS is registered in `lsp/hls.nix`.
- **ReScript:** the existing ReScript LSP remains enabled; Conform uses its
  built-in `rescript-format` formatter, which invokes the project's `rescript`
  CLI from the workspace.
- **No duplicate lint diagnostics:** ESLint and Stylelint are handled by
  their LSP servers. Their duplicate `nvim-lint` entries are removed.
- **Diagnostic server:** `diagnosticls` was removed because its Lua config
  declares no filetypes.


Haskell buffers are formatted with Fourmolu through Conform. The repository's
`fourmolu.yaml` selects four-space indentation and leading commas for
multi-line lists and records (including diff-friendly import/export lists).

Format-on-save skips `package.json` because LSP formatting can restore
deleted dependencies from stale document state. Other filetypes use their
configured Conform formatter, with LSP formatting as fallback.

## Testing and task execution

Neotest lives in `modules/neotest.nix`. Its packaged adapters cover
Haskell, Elixir, Jest, Vitest, and Playwright. The upstream
`neotest-gleam-unitest` adapter now exists, but it is not packaged in this
repository's pinned nixpkgs revision; OCaml still has no maintained,
dedicated Neotest adapter that I could verify. Both languages therefore
continue to use their project test commands through Overseer for now.
Overseer has its own module and keeps its task keymaps beside its
configuration.

## Behavior and maintenance notes

- Haskell REPL, Hoogle, and evaluation mappings are buffer-local and live in
  `haskell.nix`.
- OnedarkPro loads eagerly with priority 999 and selects `onedark`.
  Unused theme palettes and highlights for uninstalled plugins were removed.
- `schemastore-nvim`, `vim-rescript`, and `ts-error-translator-nvim` are
  built from pinned commits and hashes.
- Some nixpkgs vimPlugins declare dependencies that force-load plugins into
  `/start`, duplicating nvf's lazy `/opt` registrations. The targeted
  `overrideAttrs` dependency removals and `doCheck = false` settings in
  `packages.nix` are intentional.
- The manual ESLint-fix mapping in the sourced Lua config still uses
  `eslint_d`, so that executable remains installed.

## Checks and updates

Run `just check` before committing; it is the repository's CI-equivalent
`nix flake check --no-build`. The VM tests are for host changes and are not
needed for this editor-only refactor.

nvf follows the root nixpkgs input. Update nvf with `nix flake update nvf`;
nixpkgs and Home Manager are updated together per the
[operations ritual](../operations.md). The dotfiles Lua moves independently
through the `ryan-nvim` input.
