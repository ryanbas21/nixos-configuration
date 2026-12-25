{ ... }: {
  users.batman.home.linuxDesktop = { pkgs, ... }: {
    home.packages = [
      pkgs.iptvnator
    ];
  };
}
