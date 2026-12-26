# Native Stremio desktop client.
{ ... }: {
  users.batman.home.nixos = { pkgs, ... }: {
    home.packages = [
      pkgs.stremio-linux-shell
    ];
  };
}
