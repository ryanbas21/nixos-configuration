# Architecture

[← README](../README.md) · [Machines](machines.md) · [Operations](operations.md) · [Bootstrap](bootstrap.md)

How this flake is put together: the module machinery, the option
namespaces every feature file assigns to, and a complete file tour.

## The big picture

Two repos, five machine profiles:

- **github:ryanbas21/dotfiles** — remaining GNU Stow configs and personal Pi
  agent skills consumed through Riglets; Neovim configuration is now owned
  directly by this repository.
- **github:ryanbas21/nixos-configuration** — this repo, the only Nix repo:
  the NixOS desktop's system plus batman's home-manager (fish shell bundle,
  nvf-managed neovim, backups), and the standalone home-manager exports the
  laptop and Mac pull as users `ryan`.

```
github:ryanbas21/nixos-configuration   (this repo; all four machines)
        |
        | Riglets consumes personal Pi skills from dotfiles
        v
github:ryanbas21/riglets + github:ryanbas21/dotfiles
        ├── nixos desktop: system config + batman's home-manager
        ├── ryan-linux:     standalone home-manager for the CachyOS laptop
        ├── ryan-intel-mac: standalone home-manager for the Intel Mac
        ├── ryan-apple-silicon-mac: standalone home-manager for Apple Silicon
        └── harmonia:       NixOS cache server (192.168.1.82), headless
```

The model in three sentences: NixOS machines are hosts under
`modules/computers/`, each committing its own hardware scan
(`_hardware.nix`; the underscore keeps import-tree away so the host file
imports it manually). Non-NixOS machines consume the standalone
`homeConfigurations` built by `modules/home.nix` — no hardware anything,
user-space only. Both kinds eat the same feature files through
`users.<name>.home.*`, so fish and packages stay identical across the
fleet (modulo the Linux-only bits: nvf, ghostty, sshfs, messaging, and the
desktop's backup timers).

## Three terms, one sentence each

- **mkFlake (flake-parts)**: the entire flake output set is produced by one
  big module evaluation, and every file under `modules/` is a module of that
  evaluation.
- **import-tree**: a helper that recursively imports every `.nix` file under
  a directory, except files or directories whose path contains `/_` — those
  are manual-import only.
- **deferredModule**: a NixOS/home-manager module stored as an option's value
  instead of being imported now; it is merged and evaluated later, when the
  machinery feeds it into the real evaluation.

## How a host is assembled

Read the repo in this order:

1. `flake.nix` declares the inputs and nothing else, then hands off with
   `outputs = inputs: import ./outputs.nix inputs`.

1. `outputs.nix` runs `flake-parts.lib.mkFlake { inherit inputs; }`, imports
   the whole `modules/` tree via import-tree, and sets
   `systems = ["x86_64-linux"]`. From here on, "a file under `modules/`" and
   "an imported module" mean the same thing.

1. Feature files never import each other; they only assign to option
   namespaces:

   | Namespace | Holds | Files |
   |---|---|---|
   | `nixos.configurations.<name>` | per-host data, one submodule per host | `computers/<name>.nix` |
   | `nixos.modules.base` | the shared system-level module, merged into every host that imports it (the two desktop-style hosts; harmonia runs its own minimal base) | `system/*.nix` |
   | `homeManager.modules.base` | the shared home-manager module | `home-manager.nix` |
   | `home.configurations.<name>` | per-machine data for the standalone home-manager exports | `home.nix` |
   | `users.<name>.nixos.base` | the NixOS-side module for a user | `users.nix` (slots), `batman/*.nix` |
   | `users.<name>.home.base` | shared user environment | `batman/*.nix` |
   | `users.<name>.home.linux` / `home.darwin` | OS-specific user features | `batman/*.nix` |
   | `users.<name>.home.pc` | shared base + Linux tier for NixOS hosts | `users.nix` |
   | `users.<name>.home.linuxDesktop` | Linux GUI features shared by NixOS hosts | `batman/*.nix` |
   | `users.<name>.home.desktop` / `home.framework` | host-specific user features | `batman/*.nix` and `computers/*.nix` |

   A directory is a tier: `system/` holds system-tier features, `batman/`
   user-tier features, `computers/` hosts. The top level holds only
   machinery, wiring, and checks — the files that make the tiers exist,
   not the features that fill them.

1. `modules/nixos.nix` is machinery: each `nixos.configurations.<name>`
   wraps nixpkgs' `eval-config.nix` and exports, per host:

   - `flake.nixosConfigurations.<name>` — the full evaluation result;
   - `flake.checks."x86_64-linux"."configurations:nixos:<name>"` — the host
     toplevel, so `nix flake check` builds the whole system.

1. `modules/users.nix` wires a user together: the static part of
   `users.batman.nixos.base` declares the batman account (normal user,
   `wheel` + `networkmanager`) and sets
   `home-manager.users.batman = users.batman.home.pc`, which composes the
   shared base and Linux tier. `computers/nixos.nix` adds `home.desktop` and `home.linuxDesktop`;
   `computers/framework.nix` adds `home.framework` and `home.linuxDesktop`.

1. `modules/home-manager.nix` adds home-manager's NixOS module to
   `nixos.modules.base` (with `useGlobalPkgs` and `useUserPackages`) and sets
   `sharedModules` to `homeManager.modules.base` plus a small module syncing
   `home.stateVersion` from `osConfig.system.stateVersion`.

1. `modules/home.nix` is the standalone counterpart: each
   `home.configurations.<name>` wraps home-manager's
   `homeManagerConfiguration` over `homeManager.modules.base`,
   `users.batman.home.base`, the OS tier, and the matching machine tier
   (never `home.pc`, and never the osConfig stateVersion sync — `osConfig`
   is null standalone) and exports
   `flake.homeConfigurations.<name>`. The Intel Mac entry builds against
   the `nixpkgs-intel-mac` input because unstable dropped `x86_64-darwin`.

1. `modules/computers/nixos.nix` is the host itself, as data:
   `system.stateVersion = "26.05"`, plain
   `nixpkgs.hostPlatform = "x86_64-linux"`, the hostname, the NFS
   automounts (media, notes, nix-backups) with
   `boot.supportedFilesystems = [ "nfs" ]`, and
   `imports = [ ./nixos/_hardware.nix config.nixos.modules.base config.users.batman.nixos.base ]`.

1. `modules/computers/harmonia.nix` is the counter-example: a headless,
   single-purpose host (the cache server) that imports neither the
   desktop base nor a user slot — its minimal base, the harmonia service,
   the signing-key secret, and root's authorized_keys all live inline in
   the host file. Deployed remotely from the desktop via
   `--target-host`, never rebuilt on the box.

## Rules of the pattern

- **Drop a file to enable it.** Any `.nix` file anywhere under `modules/` is
  imported automatically; deleting it removes the feature. There are no
  `imports = [ ./foo.nix ];` lists between feature files.
- **`/_` means manual.** Any file or directory whose path contains `/_` is
  skipped by import-tree: `modules/batman/_nvf/` (nvf settings data) and
  every host's `modules/computers/<name>/_hardware.nix`.
- **One feature per file, freely named.** Paths carry no structural meaning;
  `modules/batman/` grouping is convention, not mechanism.
- **No `specialArgs` / `extraSpecialArgs`.** Feature files close over the
  `inputs` they need when assigning modules (`fish.nix` over
  `inputs.fzf-git-sh`; `nvf.nix` over `inputs.nvf`),
  so nothing is threaded through the NixOS/home-manager evaluations.
- **Lower-level modules are data.** NixOS/home-manager modules live in
  option values typed `deferredModule` (via `mkModuleOption`); the machinery
  files feed them to the real evaluations.

## Shared conventions (modules/lib.nix)

`modules/lib.nix` delivers three conventions to every module via
`_module.args`:

- **`mkModuleOption`** — the helper behind every module slot. It types the
  option as `deferredModuleWith` (merging optional `static` modules); its
  `apply` wraps the result with a `key` so merge errors point at the right
  slot.
- **`unfreeNames`** — the single allowlist behind every
  `allowUnfreePredicate` in the repo (`modules/system/base.nix` and the
  standalone exports in `modules/home.nix`). Verified against `meta.license`
  at the locked revisions: everything else in the fleet (ghostty, kodi,
  psysonic, rigup) is free-licensed. Names are per-derivation
  (`lib.getName`), so wrapped packages list their unwrapped halves too.
- **`cachixCache`** — the single source of the personal binary cache's URL
  and public key; see [nix caches](programs/nix-caches.md).

## Inputs

| Input | Provides |
|---|---|
| `nixpkgs` | `github:NixOS/nixpkgs/nixos-unstable`; the package set for the system, the desktop's home, and `ryan-linux` |
| `nixpkgs-intel-mac` | `github:NixOS/nixpkgs/nixpkgs-26.05-darwin`; feeds only the `ryan-intel-mac` export, since unstable dropped `x86_64-darwin` |
| `agenix` | secrets: the home-manager module + `agenix` CLI; follows `nixpkgs` |
| `home-manager` | user environments; follows `nixpkgs` |
| `disko` | declarative partitioning, consumed by the disko CLI via `flake.diskoConfigurations`; follows `nixpkgs` |
| `nvf` | the neovim distribution, `github:NotAShelf/nvf/v26.07`; follows `nixpkgs` |
| `riglets` | reusable agent/tooling modules; its personal Pi skills input points to dotfiles |
| `fzf-git-sh` | `github:junegunn/fzf-git.sh`, `flake = false`; fish keybindings |
| `psysonic` | the psysonic tool (`packages.nix`); own nixpkgs pin |
| `llm-agents` | pi, openskills, plannotator, herdr, rtk (`agents.nix`); own nixpkgs pin |
| `rigup` | the rigup tool (`packages.nix`); own nixpkgs pin |
| `flake-parts` | `mkFlake`, the module system everything runs on |
| `import-tree` | `github:vic/import-tree`, `flake = false`; the auto-importer |
| `vicinae` | the desktop launcher (`vicinae.nix`); own nixpkgs pin (deliberately no `follows` — see [nix caches](programs/nix-caches.md)) |

## Complete file tour

```
.
├── flake.nix                    inputs only; delegates to outputs.nix
├── outputs.nix                  mkFlake + import-tree of ./modules
├── flake.lock                   locked input revisions
├── LICENSE                      public domain
├── .gitignore                   result/, .direnv, test-driver history, key material
├── .github/workflows/ci.yml     CI: eval check + home/host builds + VM boot tests
├── modules/
│   ├── lib.nix                  mkModuleOption helper; unfree allowlist; cachixCache
│   ├── eval-modules.nix         generic "wrap any eval-config" machinery
│   ├── nixos.nix                host option tree; nixosConfigurations / checks exports
│   ├── home.nix                 standalone home option tree; homeConfigurations exports
│   ├── home-manager.nix         homeManager.modules.base; wires HM into NixOS
│   ├── users.nix                users.<name>.* slots; declares batman
│   ├── disko.nix                flake.diskoConfigurations — disk layouts
│   │                            for the disko CLI (not in any host eval)
│   ├── disko-tests.nix          flake.checks: execute+boot every _disko.nix
│   │                            in a VM (CI test-disko)
│   ├── vm-tests.nix             flake.checks: fresh-boot VM tests that boot the
│   │                            real nixos/framework modules (CI test-hosts)
│   ├── pre-commit.nix          git-hooks.nix flakeModule — deadnix pre-commit
│   │                            hook + the `nix develop` shell that installs it
│   ├── system/                  the system tier: every file assigns to
│   │                            nixos.modules.base, the shared layer the
│   │                            desktop-style hosts import (harmonia does not)
│   │   ├── base.nix             host-agnostic system base (ex-configuration.nix)
│   │   ├── flake-source.nix     nixpkgs.flake.source + version metadata
│   │   ├── time.nix             ntpd-rs time sync (timeZone static in base.nix)
│   │   ├── dns.nix              systemd-resolved: pihole first, then mullvad/
│   │   │                        quad9/cloudflare; opportunistic DoT
│   │   ├── security.nix         paretosecurity posture checks (system service)
│   │   ├── sudo.nix             sudo-rs replaces classic sudo
│   │   ├── maintenance.nix      GC + store optimisation + boot-entry caps
│   │   │                        (both NixOS hosts; see programs/maintenance)
│   │   ├── observability.nix    ntfy failure hooks + weekly health digest
│   │   │                        + sysstat + journald cap (both NixOS hosts;
│   │   │                        see programs/observability)
│   │   ├── oom.nix              earlyoom proactive OOM killer (both hosts)
│   │   ├── snapper.nix          btrfs timeline snapshots, bounded retention
│   │   │                        (see programs/snapshots)
│   │   ├── locate.nix           plocate index + daily updatedb
│   │   ├── wifi-privacy.nix     per-SSID stable MACs (NetworkManager)
│   │   ├── hardware.nix         TRIM, btrfs scrub, zramSwap, smartd
│   │   ├── virtualization.nix   docker (rootless + socket-activated system daemon)
│   │   │                        + VirtualBox host
│   │   ├── distributed-builds.nix  desktop builds on the harmonia server
│   │   └── onepassword.nix      1Password GUI + CLI at system level (polkit)
│   ├── computers/
│   │   ├── nixos.nix            the desktop host, as data (hostname, NFS mounts)
│   │   ├── framework.nix        the laptop host, as data (its own NFS export)
│   │   ├── harmonia.nix         the cache-server host: headless, own minimal
│   │   │                        base, harmonia service + signing-key secret
│   │   ├── nixos/
│   │   │   ├── _hardware.nix    mounts (by partlabel) + kernel facts
│   │   │   └── _disko.nix       declarative partition layout (disko CLI)
│   │   ├── framework/
│   │   │   ├── _hardware.nix    mounts (partlabel + /dev/mapper/cryptroot),
│   │   │   │                    LUKS/TPM unlock policy, kernel facts
│   │   │   ├── _battery-alert.nix  low-battery dunst alerts, user session
│   │   │   │                    (see programs/laptop-power)
│   │   │   ├── _disko.nix       declarative layout (LUKS2 + btrfs subvols)
│   │   │   ├── _pam.nix         fprintd PAM integrations
│   │   │   ├── _power.nix       charge ceiling, p-p-d, framework-control,
│   │   │   │                    s2idle pin (see programs/laptop-power)
│   │   │   ├── _ups.nix         rack-UPS watcher → ntfy (see laptop-power)
│   │   │   └── _usbguard.nix    NOT IMPORTED: policy template + runbook
│   │   │                        (generate policy on the laptop first)
│   │   └── harmonia/
│   │       ├── _hardware.nix    the server's hardware scan
│   │       ├── _disko.nix       the server's layout mirror
│   │       ├── _remote-builder.nix  distributed-build host config
│   │       └── vm-test.nix      boots the real host module; proves the cache
│   ├── batman/
│       ├── fish.nix             fish + shell UX
│       ├── fzf.nix              fzf with fd as the file finder
│       ├── git.nix              git identity, signing, aliases
│       ├── gh_cli.nix           gh CLI over ssh protocol
│       ├── ghostty.nix          Linux ghostty terminal (Catppuccin Frappe)
│       ├── ssh.nix              ssh client config; dedicated GitHub push key
│       ├── agenix.nix           user-level secrets + GPG auto-import
│       ├── agents.nix           pi + llm-agents tools, model router
│       ├── nvf.nix              shared NVF wiring for Linux and macOS
│       ├── packages.nix         home.packages (messaging, 1Password CLI, build tools)
│       ├── backup.nix           borgmatic to the NAS (home.pc; desktop)
│       ├── cachix.nix           nix-configs cache: agenix creds + CI secret
│       │                        sync + Mac's declarative nix.conf
│       ├── obsidian.nix         obsidian vault (home.desktop)
│       ├── kodi.nix             kodi media center + IPTV PVR (home.desktop)
│       ├── hypnotix.nix         IPTV player, XWayland-forced (home.desktop)
│       ├── screen-capture.nix   kooha screen recorder (home.desktop)
│       ├── hyprland.nix        Hyprland session stack (home.desktop)
│       ├── time-of-day-gamma.nix KWin Night Light, fixed Denver coordinates
│       │                        (home.desktop)
│       ├── vicinae.nix          vicinae launcher (HM module + NixOS setcap)
│       └── _nvf/
│           └── default.nix      nvf settings module (manual import)
│   └── vm-tests/                throwaway ed25519 identity + .age fixtures
│                                the boot tests decrypt against (CI);
│                                never real key material
└── scripts/
    ├── adopt-harmonia.sh        automates the harmonia adoption runbook's steps
    └── harmonia-warmth.sh       probes the LAN cache: which closure paths it serves
```

Notes on the machinery files that are not self-explanatory:

- `modules/eval-modules.nix`: a reusable option set (`fn`, `module`, `args`,
  `configuration`) that calls any eval-config-style function with the
  accumulated module; `modules/nixos.nix` instantiates it with
  `import "${inputs.nixpkgs}/nixos/lib/eval-config.nix"` and
  `modules/home.nix` with `homeManagerConfiguration`.
- `modules/system/flake-source.nix`: restores what
  `nixpkgs.lib.nixosSystem` injects but plain eval-config loses:
  `nixpkgs.flake.source = mkDefault inputs.nixpkgs.outPath` (keeps
  `<nixpkgs>`/registry resolution working — the fish abbreviation
  `ns = "nix shell nixpkgs#"` depends on it) plus revision-aware
  `system.nixos` version metadata.

Per-feature notes live in [docs/programs/](programs/index.md).
