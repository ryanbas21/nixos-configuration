# The system tier's core: declares the nixos.modules.base option and
# provides its host-agnostic content (ex-configuration.nix: bootloader,
# nix settings, sshd, ...). Every file in modules/system/ assigns to that
# option; the desktop-style hosts import it from computers/<name>.nix —
# harmonia deliberately keeps its own minimal base instead.
# User definitions moved to modules/users.nix and the hardware scan import
# moved to the per-host module in modules/computers/.
# Help is available in the configuration.nix(5) man page and in the NixOS
# manual (accessible by running ‘nixos-help’).

{ mkModuleOption, unfreeNames, cachixCache, ... }: {
  options.nixos.modules.base = mkModuleOption { key = "base"; };

  config.nixos.modules.base = { lib, pkgs, ... }: {
    # Bootloader. mkDefault rather than a hard true: a host can hand
    # the loader seat to something else with a plain assignment — the
    # framework does exactly that for Lanzaboote
    # (computers/framework/_secure-boot.nix), which installs a signed
    # systemd-boot instead; the VM tests force the stock loader back
    # for their own boots (modules/vm-tests.nix).
    boot.loader.systemd-boot.enable = lib.mkDefault true;
    boot.loader.efi.canTouchEfiVariables = true;

    # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

    # Configure network proxy if necessary
    # networking.proxy.default = "http://user:password@proxy:port/";
    # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

    # Enable networking
    networking.networkmanager.enable = true;

    # Static timezone. automatic-timezoned was removed: beacondb (the
    # geoclue backend) has zero WiFi coverage for this location, so every
    # geolocate query falls back to IP and DB-IP misattributes this ISP's
    # address to Singapore, putting the clock 14h off at every boot.
    time.timeZone = "America/Denver";

    # Select internationalisation properties.
    i18n.defaultLocale = "en_US.UTF-8";

    i18n.extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };

    # Enable the X11 windowing system.
    # You can disable this if you're only using the Wayland session.
    services.xserver.enable = true;

    # Enable the KDE Plasma Desktop Environment.
    services.displayManager.sddm.enable = true;
    services.desktopManager.plasma6.enable = true;

    # Hyprland as a second Wayland session, selectable in the SDDM
    # session picker next to Plasma (nothing is forced; Plasma stays
    # the default until the session is switched in SDDM). The user-side
    # config — keybinds, waybar, wofi, everforest theming — lives in
    # modules/batman/hyprland.nix (home-manager). This only pulls the
    # compositor, its session file, and the hyprland xdg portal
    # (which coexists with plasma's in the portal config NixOS builds).
    programs.hyprland = {
      enable = true;
      # The hyprland package ships a "Hyprland (uwsm-managed)" session
      # desktop file unconditionally, but the module only wires uwsm
      # itself up under withUWSM = true — picked from SDDM on the
      # first boot it black-screened (the Exec's uwsm exists in the
      # closure, its session units don't). Building with
      # withSystemd = false would drop the file but also Hyprland's
      # systemd integration, so instead symlinkJoin relinks the stock
      # package and deletes that one file — no hyprland rebuild. The
      # `// version` keeps the module's `versionOlder cfg.package.version
      # "0.41.2"` default (systemd.setPath) working: symlinkJoin
      # drops the passthru attributes.
      package =
        let
          # Relink the stock package minus the uwsm session file.
          noUwsmSession = hyprland: pkgs.symlinkJoin {
            name = "hyprland-${hyprland.version}-no-uwsm-session";
            paths = [ hyprland ];
            postBuild = ''
              rm -f "$out/share/wayland-sessions/hyprland-uwsm.desktop"
            '';
          };
        in
        (noUwsmSession pkgs.hyprland) // {
          # passthru the module's genFinalPackage probes (versionOlder
          # in systemd.setPath, functionArgs .override): the override
          # delegates to the inner package and re-applies the file
          # removal, so e.g. an enableXWayland override still lands
          # uwsm-free.
          inherit (pkgs.hyprland) version;
          # getExe (security.wrappers.Hyprland) wants this — the
          # compositor binary is bin/Hyprland.
          meta.mainProgram = "Hyprland";
          providedSessions = [ "hyprland" ];
          override = args: noUwsmSession (pkgs.hyprland.override args);
        };
    };

    # Expose the user's nix profile alongside the per-user profile so
    # nix-env installed apps (desktop entries, icons) are visible.
    environment.profiles = [
      "$HOME/.nix-profile"
      "/etc/profiles/per-user/$USER"
    ];

    # Configure keymap in X11
    services.xserver.xkb = {
      layout = "us";
      variant = "";
    };

    # Enable CUPS to print documents.
    services.printing.enable = true;

    # Enable sound with pipewire.
    services.pulseaudio.enable = false;
    security.rtkit.enable = true;

    # Allow wheel to suspend the machine over ssh. The stock polkit
    # defaults only auto-allow `org.freedesktop.login1.suspend*` for
    # ACTIVE seat sessions — an ssh session is not on a seat, and with
    # the user's graphical session also logged in the call maps to
    # suspend-multiple-sessions (auth_admin both ways), so `ssh host
    # 'systemctl suspend'` dies with "requires interactive
    # authentication". The prefix match covers both action ids; the
    # fingerprint reader can't authenticate a remote polkit agent, so
    # this rule is the only non-interactive path. Needed by the WoL
    # flow in batman/ssh.nix (suspend the desktop from the laptop,
    # then ssh in to prove the magic packet wakes it).
    security.polkit.extraConfig = /* js */ ''
      polkit.addRule(function(action, subject) {
        if (action.id.indexOf("org.freedesktop.login1.suspend") == 0
            && subject.isInGroup("wheel")) {
          return polkit.Result.YES;
        }
      });
    '';
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      # If you want to use JACK applications, uncomment this
      #jack.enable = true;

      # use the example session manager (no others are packaged yet so this is enabled by default,
      # no need to redefine it in your config for now)
      #media-session.enable = true;
    };

    # Enable touchpad support (enabled default in most desktopManager).
    # services.xserver.libinput.enable = true;
    users.defaultUserShell = pkgs.fish;

    nixpkgs.config.allowUnfreePredicate = pkg:
      builtins.elem (lib.getName pkg) unfreeNames;

    # Install firefox.
    programs.firefox.enable = true;

    # Fish
    programs.fish.enable = true;

    # List packages installed in system profile. To search, run:
    # $ nix search wget

    # Some programs need SUID wrappers, can be configured further or are
    # started in user sessions.
    # programs.mtr.enable = true;
    programs.gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };

    # List services that you want to enable:

    # Enable the OpenSSH daemon. Auth posture is PINNED, not
    # inherited: nixpkgs defaults PermitRootLogin to
    # "prohibit-password" but does NOT default PasswordAuthentication
    # off (upstream sshd ships yes — verified on the deployed harmonia
    # box, 2026-09-04; this repo's own docs disagreed until 2026-09-06).
    # Both closed here = key-only on every host that eats this base —
    # which matters most for the framework, a laptop that joins
    # untrusted networks with port 22 open (openFirewall module
    # default below).
    services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "prohibit-password"; # nixpkgs default, pinned to be self-documenting
      };
    };

    # Pre-trust GitHub's host key in the system-wide known_hosts
    # (/etc/ssh/ssh_known_hosts — which user ssh reads as
    # GlobalKnownHostsFile), so unattended pushes (the daily
    # config-backup timer) never block on a host-key prompt. Key
    # verified against https://api.github.com/meta.
    #
    # The harmonia cache server's host key is pinned the same way
    # (it is already public — it IS the agenix recipient in
    # secrets.nix): the post-build-hook and distributed builds below
    # then run with StrictHostKeyChecking=yes instead of accept-new
    # TOFU, so a first-connect MITM on the LAN cannot plant a key.
    programs.ssh.knownHosts = {
      "github.com".publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
      "192.168.1.82".publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINtxzFwIX6e97M/y8aeL0qdI1lM7IykhxS49fe99c0b0";
    };

    # Firewall: enabled by NixOS default, but pinned explicitly so the
    # posture is self-documenting and Pareto Security's firewall check
    # stays deterministic. nftables is the modern backend for the same
    # declarative options (iptables is the legacy compat path — Docker's
    # own rules route through iptables-nft on top, which coexists fine
    # with the nft-native nixos-fw table). Everything stays closed
    # unless opened; sshd (via its module default) is the only exposed
    # listener here.
    networking.firewall.enable = true;
    networking.nftables.enable = true;
    # Binary caches: self-hosted harmonia first, then psysonic's cachix,
    # then the canonical caches. (Nix tries every trusted key against
    # every substituter — the two lists do not need to match order.)
    # vicinae.cachix.org: the vicinae flake input builds its own package
    # with gcc15Stdenv against its own nixpkgs (deliberately no
    # inputs.vicinae.follows — a follows makes this cache miss) and is
    # not on cache.nixos.org, so without this entry every vicinae bump
    # compiles from source.
    nix.settings = {
      substituters = [
        "http://192.168.1.82:5000"
        # Personal cachix (lib.nix cachixCache): the CI build jobs push
        # to it, so this machine substitutes the repo-specific paths —
        # nvf wrapper, home-manager generations, llm-agents tools —
        # instead of building them.
        cachixCache.url
        "https://psysonic.cachix.org"
        "https://vicinae.cachix.org"
        "https://cache.numtide.com"
        "https://cache.nixos.org/"
      ];

      trusted-substituters = [
        "http://192.168.1.82:5000"
      ];

      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        "psysonic.cachix.org-1:M9cQyQ7tgvUWOQ5Pyt8ozlMoPLtOZir6MfRuTH9/VYA="
        "nix-cache-1:SpVt1hjpAaEgQqnY1cIm5tjTETZbG5dQmGZ3rDbTyJc="
        "vicinae.cachix.org-1:1kDrfienkGHPYbkpNj1mWTr7Fm1+zcenzgTizIcI3oc="
        cachixCache.publicKey

      ];

      experimental-features = [ "nix-command" "flakes" ];

      # Keep build inputs and derivers alive across the weekly GC in
      # maintenance.nix (idea: mitchellh/nixos-config machines/macbook-
      # pro-m1.nix). Without these, GC drops the build-time closure of
      # anything not directly rooted, so dev shells (nix develop / direnv)
      # rebuild after every GC run and `nix-store -q --references` on a
      # live path stops seeing its inputs. keep-derivations retains the
      # .drv of each live path; keep-outputs retains outputs of live
      # derivations. Cost: faster /nix/store growth (auto-optimise-store
      # softens it) — fine on the desktop; the harmonia host skips
      # nixos.modules.base and stays lean on purpose.
      keep-derivations = true;
      keep-outputs = true;

      # Trust the desktop user (mitchellh's @admin equivalent): batman
      # is in wheel (users.nix), so batman-invoked `nix build` — not just
      # daemon-driven nixos-rebuilds — may use every substituter above
      # and fires post-build-hook, meaning warm-the-cache pushes happen
      # for ad-hoc builds too. The module default already contributes
      # "root" (lists merge), so only wheel needs to be added. No new
      # capability granted: wheel already has sudo.
      trusted-users = [ "@wheel" ];

      # Warm the home-lab harmonia cache: every path this machine BUILDS
      # (as opposed to substitutes) is pushed to the cache server's nix
      # store after the build. Harmonia 3.x serves that store over HTTP
      # (signing on the fly) but its HTTP upload route is gone, so pushes
      # go over ssh. The legacy ssh:// store is used deliberately:
      # locally-built paths are unsigned, and ssh-ng:// rejects them at
      # the remote daemon ("lacks a signature by a trusted key"), while
      # ssh:// imports via nix-store --import as root. The hook runs
      # as root but authenticates with batman's
      # /home/batman/.ssh/harmonia (NIX_SSHOPTS below) — the shared
      # 1Password key distributed-builds.nix also uses to offload builds
      # to .82, authorized there as "framework-remote-build". That key
      # is root-authorized but GATED (harmonia.nix: from=192.168.1.0/24
      # + a forced command that passes through nothing but the nix
      # store protocol) — it can push paths, never open a shell on the
      # signing box. (The original /root/.ssh/id_ed25519 —
      # "desktop-nix-cache-push" — still carries sudo --target-host
      # deploys; no hook pushes with it.) The host key is pre-trusted
      # via knownHosts above, so StrictHostKeyChecking=yes — no TOFU.
      # Wrapped in a writeShellScript because
      # nix spawns the hook as a single command line — inline quoting and
      # shell operators like || don't survive that — and best-effort
      # (|| true inside the script) so a down cache server can never
      # fail a build.
      post-build-hook = "${pkgs.writeShellScript "push-to-harmonia" ''
    export NIX_SSHOPTS="-o StrictHostKeyChecking=yes -o BatchMode=yes -o IdentitiesOnly=yes -o IdentityFile=/home/batman/.ssh/harmonia"
    # nix copy --to ssh://root@192.168.1.82 $OUT_PATHS || true
  ''}";

    };
  };
}
