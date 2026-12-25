# Native Stremio desktop client.
{ ... }: {
  users.batman.home.desktop = { pkgs, ... }: {
    home.packages = [
      pkgs.stremio-linux-shell
    ];
  };
}
