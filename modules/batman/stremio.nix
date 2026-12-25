# Native Stremio desktop client.
{ ... }: {
  users.batman.home.linuxDesktop = { pkgs, ... }: {
    home.packages = [
      pkgs.stremio-linux-shell
    ];
  };
}
