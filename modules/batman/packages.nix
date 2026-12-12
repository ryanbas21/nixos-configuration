# Packages and CLI tools for batman. Ported from ./home.nix (top level).
{ inputs, ... }: {
  users.batman.home.base = { lib, pkgs, ... }: {

    # Two chunks: everything, plus one Linux-only block (no x86_64-darwin
    # builds, or deliberately Mac-excluded — per-package reasons live in
    # docs/programs/shell-and-cli.md). The 1Password GUI is system-level
    # — modules/system/onepassword.nix — and the desktop's op is the setgid
    # onepassword-cli wrapper from the same module; /run/wrappers/bin
    # precedes profiles in PATH, so the CLI package here only actually
    # serves the standalone Linux laptop.
    home.packages = lib.mkMerge [
      (with pkgs; [
        fd
        bat
        bind # network tools
        xclip
        cachix
        ripgrep
        tree
        lemonade
        # the repo's ops surface — Justfile recipes (just check, just
        # rebuild, just usbguard-add, …); see docs/operations.md
        just
      ])

      # Linux-only
      (lib.mkIf pkgs.stdenv.hostPlatform.isLinux [
        inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
        inputs.psysonic.packages.${pkgs.stdenv.hostPlatform.system}.psysonic
        inputs.rigup.packages.${pkgs.stdenv.hostPlatform.system}.rigup

        # Tor Browser is available only on Linux.
        pkgs.tor-browser

        # Temperature monitoring.
        pkgs.lm_sensors
        pkgs.btop

        #messaging
        pkgs.signal-desktop
        pkgs.telegram-desktop
        pkgs.discord

        pkgs._1password-cli

        #utils
        pkgs.gnumake
        pkgs.gcc
        pkgs.git
        pkgs.ghostty
        pkgs.sshfs
      ])
    ];
  };
}
