# Native Stremio desktop client.
{ ... }: {
  users.batman.home.pc = { pkgs, ... }: {
    home.packages = [
      pkgs.stremio-linux-shell
    ];
  };
}
