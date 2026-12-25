# Shell & CLI

[← program notes](index.md) · modules: `batman/fish.nix`, `batman/fzf.nix`, `batman/packages.nix`

## Fish

The interactive shell everywhere (also `users.defaultUserShell` on the
NixOS side). `fish.nix` assigns to `home.base`, so the NixOS hosts and the Mac get the same shell bundle:

- **Plugins:** fzf-fish, autopair, sponge, done, colored-man-pages.
- **Abbreviations:** `gco` = `git checkout`; `ns` = `nix shell nixpkgs#`
  (which depends on `nixpkgs.flake.source` being set — that's what
  `modules/system/flake-source.nix` restores; see
  [architecture](../architecture.md)).
- **Environment set in `interactiveShellInit`:**
  - `fish_greeting` cleared;
  - `OP_BIOMETRIC_UNLOCK=true` — 1Password biometric unlock for its SSH
    agent;
  - `DEFAULT_USER` — hides the username segment in starship;
  - `ZAI_API_KEY` read from the agenix runtime dir, **guarded with
    `test -r`** so standalone machines (which carry no secrets) don't
    error on every shell.
- **fd is a hard dependency:** the fzf-fish plugin requires `fd` at
  runtime, so `fish.nix` installs it itself to stay self-contained.

**fzf-git.sh** (junegunn) keybindings (`Ctrl-G` prefixes) are closed over
from the `fzf-git-sh` flake input and dropped into
`~/.config/fish/conf.d/` — pinned, not packaged, because upstream ships
raw scripts.

## just (`batman/packages.nix`)

The repo's operations surface — every workflow is a Justfile recipe
(`just check`, `just rebuild`, `just usbguard-add`, …); docs/operations.md
is the ritual behind them. Installed for batman on every host, so the
Mac can run the eval-only recipes against the same flake.

## fzf

`fzf.nix` sets the default/file-widget command to
`fd --type f --strip-cwd-prefix --hidden --follow --exclude .git` —
hidden files included, `.git` excluded. There is no platform-specific fzf workaround in the remaining Apple Silicon profile.

## The rest of the shell UX

| Tool | Why |
|---|---|
| starship | prompt (`catppuccin-mocha` in the terminal, `DEFAULT_USER` hides the user segment) |
| zoxide | `z` jumping |
| carapace | completion bridge for non-fish-native CLIs (fish integration on) |
| eza | `ls` replacement |
| direnv + nix-direnv | per-project environments; `use flake` support |

## Package inventory (`batman/packages.nix`)

Assigned to `home.base` for portable tools and `home.nixos` for Linux applications and the NixOS-only Cachix CLI:

- **Shared:** `fd`, `bat`, `bind`, `ripgrep`, `tree`, `just`, `git`.
- **Linux / NixOS:** `cachix`, `xclip`, `agenix`, `psysonic`, `rigup`, `tor-browser`, `lm_sensors`, `btop`, `signal-desktop`, `telegram-desktop`, `discord`, `1password-cli`, `gnumake`, `gcc`, `sshfs`.
- `ghostty` is installed by `programs.ghostty`, using `ghostty-bin` on macOS.
- `discord`, `obsidian`, and `stremio-linux-shell` are on the `unfreeNames` allowlist in `modules/lib.nix`.

Where GUI apps live: ghostty's theme config is
[desktop apps](desktop-apps.md); the AI tooling (`pi`, `bun`, ...) is
[agents](agents.md).
