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

The manually imported `modules/batman/_nvf/default.nix` is the composition
root:

| Path | Responsibility |
|---|---|
| `core.nix` | Runtime paths, aliases, Treesitter, and shared LSP plumbing |
| `modules/default.nix` | Explicit imports for cross-language editor features |
| `modules/git.nix` | Gitsigns, Git conflict, Neogit, Diffview, and their keymaps |
| `modules/formatting.nix` | Cross-language Conform setup and format-on-save policy |
| `modules/diagnostics.nix` | Cross-language nvim-lint setup |
| `modules/neotest.nix` | Test runner, adapters, and test keymaps |
| `modules/trouble.nix`, `modules/snacks.nix` | Diagnostics UI, picker/explorer, and associated keymaps |
| `lsp/default.nix` | Explicit imports for standalone language-server modules |
| `lsp/<server>.nix` | Standalone server activation and required executable(s) |
| `lang/default.nix` | Explicit imports for language-owned configuration |
| `lang/haskell.nix` | HLS, Haskell Tools, ghcid, Fourmolu, HLint, and Haskell keymaps |
| `lazy-lsp.nix` | Loads Lua LSP handlers and activates the standalone server registry |
| `packages.nix` | Shared formatter, linter, and plugin-library dependencies |

The Lua tree at `${ryan-nvim}/nvim/.config/nvim` is prepended to runtimepath.
Its `lsp/*.lua` files remain the per-server Neovim configurations; the Nix
`lsp/*.nix` modules own standalone server activation and Nix-provided
executables. Language-owned modules can also configure their server and
toolchain without spreading those choices across the shared feature modules.

## Language servers and formatting

The standalone native-LSP registry activates 28 servers. HLS is started by
Haskell Tools and is intentionally excluded from `vim.lsp.enable` to avoid a
duplicate client.

- **Haskell:** `lang/haskell.nix` owns HLS, HLint, Fourmolu, ghcid, Haskell
  Tools, Haskell snippets, the Neotest Haskell adapter package, and
  buffer-local Haskell keymaps. It contributes its formatter and linter to
  Conform and nvim-lint while the cross-language format-on-save and lint
  policies remain central. The HLS formatter provider is configured as
  Fourmolu.
- **PureScript:** `purescriptls` is enabled and its module provides the
  Node.js runtime. Nixpkgs does not package `purescript-language-server` or
  `purs-tidy`, so the project dev shell must expose both on `PATH`; Conform
  runs `purs-tidy` for `.purs` files and the LSP config also selects it as
  the formatter. The compiler (`purs`) and Spago also come from the project
  toolchain.
- **TypeScript and Effect:** `ts_ls` is retained for projects using
  `@effect/language-service`, because the tsserver plugin is not loaded by
  tsgo. The Effect plugin is injected only when the project has installed it.
  `tsgo` handles workspaces without the Effect plugin only when the project
  provides `node_modules/.bin/tsgo`; otherwise ordinary JS/TS projects fall
  back to `ts_ls`.
- **Python:** Pyright supplies language intelligence; Ruff supplies linting
  and the `ruff_format` formatter.
- **Other languages:** Elm, OCaml, Gleam, ReScript, Nix, Lua, YAML, and
  Markdown toolchains remain with their existing standalone server or shared
  formatting modules until their language modules are migrated.

## Testing and task execution

Neotest lives in `modules/neotest.nix`. Its packaged adapters cover
Haskell, Elixir, Jest, Vitest, and Playwright. The Haskell adapter package is
owned by `lang/haskell.nix`, while Neotest keeps the shared runner setup and
adapter registration. The upstream `neotest-gleam-unitest` adapter exists,
but it is not packaged in this repository's pinned nixpkgs revision; OCaml
still has no maintained, dedicated Neotest adapter that I could verify. Both
languages therefore continue to use their project test commands through
Overseer for now.

## Behavior and maintenance notes

- Haskell REPL, Hoogle, and evaluation mappings are buffer-local and live in
  `lang/haskell.nix`.
- Fourmolu uses the repository's `fourmolu.yaml` with four-space indentation
  and leading commas for multi-line lists and records.
- OnedarkPro loads eagerly with priority 999 and selects `onedark`.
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
`nix flake check --no-build`. Run Neovim's `:checkhealth` after building
the editor to check plugin and tool availability.

nvf follows the root nixpkgs input. Update nvf with `nix flake update nvf`;
nixpkgs and Home Manager are updated together per the
[operations ritual](../operations.md). The dotfiles Lua moves independently
through the `ryan-nvim` input.
