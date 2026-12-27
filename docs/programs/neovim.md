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
| `packages.nix` | Shared plugin libraries and CLI tools |
| `lua/` | Native per-server configs and shared LSP Lua modules |

Subdirectories use explicit import files. The `_nvf` directory is skipped by
the repository's automatic module import and is imported by `nvf.nix`.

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
