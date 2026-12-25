# Neovim (nvf)

[← program notes](index.md) · modules: `modules/batman/nvf.nix`, `modules/batman/_nvf/default.nix`

## What and why

Neovim is built by **nvf** (github:NotAShelf/nvf, pinned `v26.07`), a
Nix-native Neovim distribution. It builds the wrapped editor, plugins, LSP
servers, Treesitter grammars, and Lua runtime from the Nix store. The existing
Neovim options, mappings, autocmds, native LSP configs, and shared LSP Lua
modules are owned by this repository and packaged with NVF. Mason and
lazy.nvim are retired.

The editor runs under `NVIM_APPNAME=nvf`, separate from any hand-managed
Neovim configuration.

## Wiring

`modules/batman/nvf.nix` enables nvf for Linux Home Manager and imports
`./_nvf/default.nix` as the settings module. No external dotfiles runtime
input is injected into NVF.

The manually imported `modules/batman/_nvf/default.nix` is the composition
root:

| Path | Responsibility |
|---|---|
| `core.nix` | Treesitter and shared NVF LSP UI |
| `ui/default.nix` | Explicit imports for theme, statusline, icons, and notifications |
| `editor/default.nix` | Explicit imports for completion, snippets, folds, Snacks, and editing |
| `editor/snacks.nix` | Snacks dashboard, picker, explorer, indent guides, scrolling, and statuscolumn |
| `git.nix` | Git signs, conflict resolution, Neogit, Diffview, and keymaps |
| `modules/*.nix` | Shared editor features and plugin integrations |
| `lang/default.nix` | Explicit imports for language-owned configuration |
| `lang/<language>.nix` | Language server, packages, formatter, linter, plugins, and keymaps |
| `lang/simple.nix` | Servers without additional language-specific configuration |
| `lang/web.nix` | CSS, HTML, JSON, SchemaStore, and web formatters |
| `lang/config-files.nix` | TOML, Docker, Terraform, XML, SQL, LaTeX, Helm, and Just servers |
| `lang/systems.nix` | C/C++, CMake, Zig, Typst, and Swift servers |
| `lang/frontend.nix` | Astro, Vue, and GraphQL servers |
| `lang/application.nix` | PHP, Ruby, Kotlin, C#, and PowerShell servers |
| `lang/dprint.nix` | Multi-language dprint server and formatter executable |
| `lsp.nix` | Native LSP runtime path, shared handlers, server registry, and activation |
| `packages.nix` | Shared plugin libraries and cross-language tools |

The NVF module tree itself is prepended to runtimepath. Its `lsp/*.lua`
files define native per-server configurations, while `lua/configs/lsp/`
contains the shared LSP handlers and PureScript-specific behavior. Language
modules own server activation and toolchains. The LSP registry is explicit:
add each server to its language module's `ryan.nvim.lspServers` list.

## Language servers and formatting

HLS is started by Haskell Tools and is intentionally excluded from
`vim.lsp.enable` to avoid a duplicate client.

- **Haskell:** `lang/haskell.nix` owns HLS, HLint, Fourmolu, ghcid, Haskell
  Tools, snippets, the Neotest Haskell adapter package, and buffer-local
  mappings. It contributes its formatter and linter while the shared
  format-on-save and lint policies remain central.
- **TypeScript and Effect:** `lang/typescript.nix` owns `ts_ls`, `tsgo`, and
  the TypeScript/JavaScript formatter chain. `lang/dprint.nix` owns the
  multi-language dprint server and executable. The Effect language
  service is injected only in workspaces that install it; those workspaces
  use `ts_ls`, while projects with the `tsgo` binary use `tsgo`.
- **Nix, Lua, Python, Elm, OCaml, Gleam, PureScript, ReScript, Markdown, and
  YAML:** each language module owns its server and associated toolchain,
  formatter, and linter where applicable.
- **Web tooling:** `lang/web.nix` owns CSS, HTML, and JSON servers, the
  SchemaStore plugin, and their formatter configuration.
- **Frontend projects:** Svelte and SvelteKit use the existing `svelte`
  language server together with `ts_ls`, ESLint, and Tailwind CSS. The
  optional frontend module adds Astro, Vue, and GraphQL servers.
- **Configuration files:** TOML uses Taplo; Dockerfiles use Docker LS;
  Terraform uses terraform-ls; XML uses LemMinX; SQL uses sqls; Helm charts
  use helm_ls; and Justfiles use the Just LSP. YAML/JSON support continues
  to cover Compose files and common workflow/configuration documents.
- **Additional ecosystems:** focused modules cover C/C++, CMake, Zig, Typst,
  Swift, PHP, Ruby, Kotlin, C#, and PowerShell when their corresponding
  nixpkgs packages are available. Intelephense is only enabled when
  unfree packages are allowed.
- **Other servers:** `lang/simple.nix` groups servers that need no dedicated
  language-specific configuration.

Cross-language format-on-save behavior remains in
`modules/formatting.nix`; language modules contribute their own formatter
and linter entries. The shared lint module contains only filetypes without
language-owned rules.

## Testing and task execution

Neotest's shared runner and adapter registration live in
`modules/neotest.nix`. The Haskell adapter package is owned by
`lang/haskell.nix`. The upstream `neotest-gleam-unitest` adapter exists,
but it is not packaged in this repository's pinned nixpkgs revision; OCaml
still has no maintained, dedicated Neotest adapter that I could verify.
Both languages therefore continue to use their project test commands
through Overseer for now.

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
  `overrideAttrs` dependency removals and `doCheck = false` settings are
  intentional.
- The manual ESLint-fix mapping in the sourced Lua config still uses
  `eslint_d`, so that executable remains installed.

## Checks and updates

Run `just check` before committing; it is the repository's CI-equivalent
`nix flake check --no-build`. Run Neovim's `:checkhealth` after building
the editor to check plugin and tool availability.

nvf follows the root nixpkgs input. Update nvf with `nix flake update nvf`;
nixpkgs and Home Manager are updated together per the
[operations ritual](../operations.md). Neovim configuration changes are made directly in this repository.
