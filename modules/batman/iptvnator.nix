{ ... }: {
  users.batman.home.pc = { pkgs, ... }: {
    home.packages = [
      pkgs.iptvnator
    ];
  };
}
