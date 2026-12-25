# Packages and CLI tools for batman. Ported from ./home.nix (top level).
{ inputs, ... }: {
  users.batman.home.base = { lib, pkgs, ... }:
    let
      isLinux = pkgs.stdenv.hostPlatform.isLinux;
    in
    {
      # Portable userland shared by NixOS, Intel macOS, and Apple Silicon.
      home.packages = with pkgs; [
        fd
        bat
        bind # network tools
        cachix
        ripgrep
        tree
        just # repo ops surface; see docs/operations.md
        git
      ] ++ lib.optionals isLinux [
        # X11 clipboard integration is Linux desktop-only.
        xclip

        inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
        inputs.psysonic.packages.${pkgs.stdenv.hostPlatform.system}.psysonic
        inputs.rigup.packages.${pkgs.stdenv.hostPlatform.system}.rigup

        # Linux desktop / hardware tools.
        tor-browser
        lm_sensors
        btop
        signal-desktop
        telegram-desktop
        discord
        _1password-cli
        gnumake
        gcc
        ghostty
        sshfs
      ];
    };
}
