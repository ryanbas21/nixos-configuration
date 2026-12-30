# Packages and CLI tools for batman.
{ inputs, ... }: {
  users.batman.home.base = { pkgs, ... }: {
    home.packages = with pkgs; [
      fd
      bat
      bind
      ripgrep
      tree
      just
      git
    ];
  };

  users.batman.home.nixos = { pkgs, ... }: {
    home.packages = with pkgs; [
      cachix
      xclip
      inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
      inputs.psysonic.packages.${pkgs.stdenv.hostPlatform.system}.psysonic
      inputs.rigup.packages.${pkgs.stdenv.hostPlatform.system}.rigup
      tor-browser
      lm_sensors
      btop
      signal-desktop
      telegram-desktop
      discord
      _1password-cli
      gnumake
      gcc
      sshfs
      inputs.mermaid-rs-renderer.packages.${pkgs.system}.default
    ];
  };
}
