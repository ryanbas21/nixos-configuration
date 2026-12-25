{ ... }: {
  users.batman.home.desktop = { pkgs, ... }: {
    home.packages = [
      pkgs.iptvnator
    ];
  };
}
