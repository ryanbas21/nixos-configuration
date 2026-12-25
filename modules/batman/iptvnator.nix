{ ... }: {
  users.batman.home.nixos = { pkgs, ... }: {
    home.packages = [
      pkgs.iptvnator
    ];
  };
}
