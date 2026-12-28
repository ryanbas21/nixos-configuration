# Architecture

[← README](../README.md) · [Machines](machines.md) · [Operations](operations.md)

Three NixOS hosts and one standalone Home Manager profile share this flake:

- nixos — desktop
- framework — laptop
- harmonia — headless LAN cache server
- ryan-apple-silicon-mac — standalone macOS profile

The CI-only ci-macos profile uses the same macOS modules with a disposable
runner identity; it is not a user machine.

## Profiles

Home Manager features are assigned to user tiers:

| Tier | Contents | Used by |
|---|---|---|
| users.batman.home.base | Portable shell, editor, Git, apps, and CLI tools | All profiles |
| users.batman.home.darwin | macOS-specific settings | Apple Silicon Mac |
| users.batman.home.nixos | Base plus Linux desktop and NixOS integrations | Both desktop-style NixOS hosts |

The NixOS hosts compose their system modules from nixos.modules.base,
nixos.modules.workstation (graphical machines only)
and host-specific modules. Harmonia intentionally keeps a smaller,
self-contained system configuration.

## Flake structure

- flake.nix and outputs.nix declare inputs and initialize
  flake-parts with import-tree.
- Ordinary .nix files under modules/ are imported automatically.
  Paths containing /_ are skipped and imported explicitly when needed.
- Feature modules assign to option namespaces; they do not import one
  another.
- modules/nixos.nix passes nixos.hostModules.<name>.module to
  nixpkgs.lib.nixosSystem and exports nixosConfigurations.
- modules/home.nix builds the Apple Silicon profiles with
  homeManagerConfiguration.
- modules/users.nix composes the Home Manager tiers and the NixOS
  user account.

## Where to look

| Path | Responsibility |
|---|---|
| modules/computers/ | Host definitions and per-host hardware, disk, and service configuration |
| modules/system/ | Shared NixOS system modules |
| modules/batman/ | User-level features |
| modules/batman/_nvf/ | Manually imported Neovim settings |
| modules/vm-tests.nix | NixOS boot integration tests |
| modules/disko-tests.nix | Disk-layout integration tests |
| modules/disko.nix | Disko flake outputs |
| secrets/ and secrets.nix | Agenix-encrypted secrets and recipients |
| .github/workflows/ci.yml | Evaluation, builds, activation, and VM tests |

For host setup and hardware details, see [Machines](machines.md) and
[Bootstrap](bootstrap.md). For operational checks and deployment, see
[Operations](operations.md). Program-specific notes are indexed in
[Program notes](programs/index.md).
