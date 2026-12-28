# Neovim

[← program notes](index.md)

NVF is enabled in the shared Home Manager base profile. The configuration
lives in `modules/batman/nvf.nix` and `modules/batman/_nvf/`.

## Layout

`_nvf/default.nix` is the explicit import root:

| Path | Owns |
|---|---|
| `core.nix`, `options.nix`, `mappings.nix`, `autocmds.nix` | Editor defaults and global behavior |
| `editor/` | Completion, snippets, folds, terminal, Snacks, and editing |
| `ui/` | Theme, statusline, icons, notifications, and context cues (sticky scope, TODO comments, color previews, rainbow brackets) |
| `git.nix` | Gitsigns, conflict handling, Neogit, Diffview |
| `modules/` | Diagnostics, formatting, fff file search, Neotest, Overseer, Trouble, and plugin integrations |
| `lang/` | Language servers, toolchains, formatters, linters, and language-specific setup |
| `lsp.nix` | Native LSP runtime path, shared handlers, and server activation |
| `better-diagnostic-virtual-text.nix` | Inline diagnostic rendering and native virtual-text configuration |
| `sidekick.nix` | Sidekick AI CLI integration and optional Copilot LSP/NES support |
| `packages.nix` | Shared plugin libraries and CLI tools |
| `lua/` | Native per-server configs and shared LSP Lua modules |

Subdirectories use explicit import files. The `_nvf` directory is skipped by
the repository's automatic module import and is imported by `nvf.nix`.

## Additional plugins

The shared NVF setup also enables:

- **meow.yarn.nvim** for LSP type and call hierarchy views. It uses the
  existing `nui.nvim` dependency and is pinned as a flake source input.
- **better-diagnostic-virtual-text** for inline diagnostic text. Native
  diagnostic virtual text is disabled to avoid duplicate rendering.
- **ghost.nvim** for read-only AI-assisted code questions. It is pinned as
  a flake source input; its configured `<leader>ii` mapping asks about the
  current code. Ghost forwards the question and nearby project/code context
  to its configured AI CLI backend.
- **sidekick.nvim** for AI CLI integration, with `<leader>aa` to toggle
  the CLI and `<leader>as` to select one. Its setup, keymaps, and optional
  Copilot integration are owned by `sidekick.nix`. Next Edit Suggestions
  additionally require Neovim 0.11.2+ and the official Copilot language
  server. Enable it with `ryan.nvim.copilotLsp.enable = true` in the NVF
  module configuration. This installs the proprietary
  `copilot-language-server` package from a narrowly scoped unfree-enabled
  package set and registers the `copilot` LSP config supplied by
  nvim-lspconfig. It is disabled by default. After enabling it, sign in with
  `:LspCopilotSignIn` and run `:checkhealth sidekick`.

The custom plugin sources are pinned to specific upstream commits in
`flake.nix`. After changing flake inputs, regenerate `flake.lock` with
`nix flake lock`.

## Language tooling

Language modules own their server and toolchain configuration. The server
registry is the `ryan.nvim.lspServers` option; add servers there rather than
editing the activation list in `lsp.nix`.

Formatters and linters are configured alongside their language. Shared
format-on-save and lint behavior lives in `modules/formatting.nix`.
Haskell Tools starts HLS, so HLS is not also enabled through the shared LSP
registry.

Neotest adapters currently configured: Haskell, Vitest, Elixir, Jest, and
Playwright. Their setup and keymaps are in `modules/neotest.nix`.

## Checks

Run `just check` before committing. It runs the repository's
`nix flake check --no-build` validation.
