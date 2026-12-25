# Program notes

[← docs](../../README.md)

Short operational notes for features whose purpose or setup is not obvious
from their module.

| Page | Modules | Covers |
|---|---|---|
| [Neovim](neovim.md) | batman/nvf.nix, batman/_nvf/ | NVF configuration |
| [Shell & CLI](shell-and-cli.md) | batman/fish.nix, fzf.nix, packages.nix | Shell tools and shared packages |
| [Identity](identity.md) | batman/git.nix, gh_cli.nix, ssh.nix, gpg.nix | Git identity, NixOS signing, SSH, GitHub CLI |
| [Backups](backup.md) | batman/backup.nix | Borgmatic and NAS backups |
| [Nix caches](nix-caches.md) | batman/cachix.nix, computers/harmonia.nix, system/base.nix | Cachix and Harmonia |
| [Disk layout](disko.md) | disko.nix, host _disko.nix files | Partition layouts |
| [Maintenance](maintenance.md) | system/maintenance.nix | Garbage collection and boot entries |
| [DNS & time](dns-and-time.md) | system/dns.nix, system/time.nix | DNS and time synchronization |
| [Security](security.md) | system/sudo.nix, system/security.nix, system/base.nix | Host security settings |
| [Virtualization](virtualization.md) | system/virtualization.nix | Docker and VirtualBox |
| [Vicinae](vicinae.md) | batman/vicinae.nix | Desktop launcher |
| [Desktop apps](desktop-apps.md) | batman desktop modules, system/base.nix | Plasma, Ghostty, Obsidian, and desktop applications |
| [Hyprland](hyprland.md) | batman/hyprland.nix | Hyprland session |
| [AI agents](agents.md) | batman/agents.nix | Riglets deployment and Pi integration |
| [Observability](observability.md) | system/observability.nix | Alerts, health checks, and host metrics |
| [Snapshots](snapshots.md) | system/snapper.nix | Btrfs snapshots |
| [Laptop power](laptop-power.md) | Framework host modules | Framework power and hardware controls |
