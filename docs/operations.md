# Operations

[← README](../README.md) · [Architecture](architecture.md) · [Machines](machines.md)

Day-to-day ritual: updating inputs, deploying, rollback, and what CI checks.

## Updating inputs

The lockfile is the source of truth: no machine moves until a new one is
committed here. The ritual, run on the desktop:

1. `nix flake update` moves every input; `nix flake update <input>` moves
   one. Move `nixpkgs` and `home-manager` together — home-manager master
   tracks nixpkgs-unstable, and a lock where the two diverge is the classic
   source of "option does not exist" eval failures.
2. `nix flake check --no-build` evaluates the NixOS hosts, the Apple Silicon
   standalone home, and every other output in about a minute. This is exactly what
   CI runs on every push, so this step just moves any failure from a red
   badge on GitHub to before you committed.
3. `sudo nixos-rebuild test --flake .#nixos` builds and activates without
   touching the boot entries; run `switch` once the machine has been
   through a session you care about. CI boots both NixOS hosts as VMs
   on every push (`test-hosts`) — with the secret-decrypting hooks
   running against throwaway key material — but a local `test` still
   catches breakage *before* the commit, including the parts CI
   structurally cannot see (real key bytes, hardware).
4. Commit the lock and push. The laptop and Mac need nothing: their
   one-liners read this repository's `flake.lock` straight from GitHub.

Notes on individual inputs:

- `agenix` regularly looks months stale and usually isn't: upstream
  releases rarely, and the locked rev has more than once been HEAD when
  checked. Verify with `nix flake metadata github:ryantm/agenix` before
  treating it as stale (checked 2026-09-01: `b027ee2` is HEAD).
- `vicinae` deliberately has **no** `follows` on nixpkgs (a follows makes
  its binary cache miss — see
  [nix caches](programs/nix-caches.md#substituter-order-desktop-modulesnixosbasenix)).
- `git-hooks` (the pre-commit flake) follows nixpkgs like everything
  else; only its hook-tool pins move on their own.

Cadence is demand-driven, not calendared: update when a package is needed
newer, or for security fixes — not on a schedule.

## Deployment steady state

**Deployment** needs nothing beyond a clone of this repo. On the desktop the
clone lives at `/etc/nixos`, so the steady state is:

```sh
cd /etc/nixos && git pull
sudo nixos-rebuild switch --flake .#nixos
```

The laptop and Mac deploy with the one-liners in
[Machines](machines.md) — no clone required.

## Rollback & failure recovery

Three tiers, depending on how broken things are:

**Rebuild broke something, system still usable.**
`sudo nixos-rebuild switch --rollback` activates the previous generation
immediately and moves the boot default back. Home-manager rolls back
**with** it — batman's home is activated as part of system activation
(the NixOS-module integration), so there is no separate
`home-manager rollback` step to remember.

**System won't boot.** The systemd-boot menu lists every retained
generation ("NixOS - Generation N" entries). Boot the previous one, then
run `sudo nixos-rebuild switch --rollback` from inside it to make the
choice sticky — otherwise the newest (broken) generation stays the
default. To see what exists:

```sh
sudo nix-env -p /nix/var/nix/profiles/system --list-generations
```

**Never rebuild another host's config on the machine you're on.**
2026-09-09: `just rebuild nixos` run ON the framework switched the
*desktop's* config onto the laptop — black screen (desktop GPU stack
on the iGPU), unbootable default entry (desktop LUKS/ESP mounts),
secure boot rejecting the unsigned desktop bootloader; recovery took
a firmware SB disable plus a manual older-generation boot.
`just rebuild`/`just boot` now refuse a host that doesn't match
`hostname` (deploy-harmonia is exempt — it targets the server from
the desktop by design).

**Data.** A rollback reverts configuration, not data — the borg
repository is the recovery path for files
([backups](programs/backup.md)).

Caveats worth knowing:

- Secrets re-decrypt fine after rollback: the agenix identity
  (`~/.ssh/id_borg`) is user-level state that predates and outlives any
  generation.
- `sudo nixos-rebuild test --flake .#nixos` before `switch` (step 3 of
  the [update ritual](#updating-inputs)) is the cheap way to never need
  this section: it activates without touching boot entries, so a bad
  activation never costs you the boot menu.
- Rollback reach is bounded by [maintenance](programs/maintenance.md):
  the weekly GC keeps 30 days of generations, and
  `boot.loader.systemd-boot.configurationLimit = 10` caps the boot menu —
  the two guardrails are one policy.

## CVE drift (vulnix)

The NVD feed moves daily; the whitelist moves only at triage. The
nightly `vulnix-drift` workflow scans main's host closures and opens
(or updates) one `vulnix-drift` tracking issue when anything
unwhitelisted appears. The ritual when it fires — same day, while the
batch is small:

1. `just triage-vulnix CVE-… --pin name=version` for each finding
   dumps the NVD CPE nodes with affected/not-affected verdicts — the
   data that separates false positives from real accepted risk
   (docs/programs/security.md).
2. `nix why-depends <toplevel> <out-path>` judges exposure.
3. Extend `security/vulnix-whitelist.toml` with the verdict, commit,
   push — the issue auto-closes on the next green nightly run.

`just vulnix [host]` runs the same scan locally before pushing (the
wrapper warms `~/.cache/vulnix` from harmonia's LAN mirror first —
see the "Self-hosted NVD warmth" note in
[security](programs/security.md)). The CI scan is currently report-only; review new package versions and
triage findings before accepting a lockfile update.
The mirror lands on the server with the next `just deploy-harmonia`
(from the desktop), after which the first `vulnix-nvd-warm` run pulls
the full feed into `/var/lib/vulnix-nvd/nvd`.

## CI (.github/workflows/ci.yml)

CI runs on pushes to main and pull requests. The workflow has these jobs:

- **flake-check** — a fast eval-only job (`nix flake check --no-build`)
  covering every output: the NixOS hosts against their tracked hardware
  files, the Apple Silicon standalone home, and the rest. Catches module/option
  breakage after a `nix flake update` in ~1 minute.
- **build-homes** — builds the Apple Silicon Home Manager activation package
  on a native macOS runner.
- **test-macos** — activates the CI-only Home Manager profile, then checks
  Fish, Neovim, and a Git commit under the runner identity.
- **build-hosts** — a matrix job that builds the **real** toplevel of
  every NixOS host (`nixos`, `framework`, `harmonia`) and pushes the
  built paths to `nix-configs`. The VM-test closures are close but
  not identical (VM guest hardware, throwaway key material), so this
  is the job that makes a local `nixos-rebuild switch`, a
  `--target-host` deploy, and a fresh-metal install substitute
  end-to-end (the full story in
  [nix caches](programs/nix-caches.md)).
- **test-harmonia** — boots the real harmonia module as a UEFI QEMU guest
  and proves the cache serves signed narinfos
  (`modules/computers/harmonia/vm-test.nix`) — the resurrection
  guarantee, on every push.
- **test-hosts** — boots the real `nixos` and `framework` modules as UEFI
  QEMU guests and asserts the fresh-boot contract
  ([modules/vm-tests.nix](../modules/vm-tests.nix)): multi-user.target,
  the boot-path home-manager activation, the batman account, core
  services, no failed units. The activation-time secret decryption
  (rage + `~/.ssh/id_borg`: GPG import + ownertrust, cachix dhall
  materialization, the hypnotix dconf write) runs against committed
  throwaway key material — the harmonia vm-test pattern — so the
  decrypt machinery itself is under test on every push; only the real
  key BYTES stay in 1Password. (This is the automation of the
  [bootstrap](bootstrap.md) runbooks' guarantee — and it already paid
  off once: it reproduced the framework laptop's real first-boot
  failure, the bare `dconf write` without a D-Bus session, now fixed
  with the same `dbus-run-session` wrapper home-manager itself uses.)
- **vulnix** — scans each host closure and reports advisory findings.
  It is currently report-only and does not block the workflow.
- **test-disko** — executes every `_disko.nix` for real in VMs
  ([modules/disko-tests.nix](../modules/disko-tests.nix), built on
  disko's own `makeDiskoTest` harness): scratch disk →
  destroy,format,mount (idempotency checked) → minimal NixOS installed
  onto it → that system **booted** as a second VM → every mounted
  filesystem compared against the host's tracked `_hardware.nix`
  mount table. The labels contract — "a disko-formatted disk and the
  live disk satisfy the identical config" — as a test, on every push.

The build jobs push everything they build to the personal cachix
cache (`nix-configs`, self-signed with our own keypair), so later runs
— and bare-metal installs — substitute instead of rebuilding; the full
story, including the credentials provisioning and the war stories, is
in [nix caches](programs/nix-caches.md).

**Validation from anywhere, no hardware needed:** `nix flake check`
(with or without `--no-build`) evaluates the host toplevel against the
real tracked hardware file; `nix build -L
.#checks.x86_64-linux."nixos:vm-test"` boots the host as a VM and
asserts the fresh-boot state (same for `framework` and `harmonia`);
and `nix build -L .#checks.x86_64-linux."disko:framework"` partitions,
formats, installs onto, and BOOTS the disk layout (same for the other
hosts).
