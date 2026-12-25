# Kooha screen recorder for Linux desktop sessions.
{ ... }:

{
  users.batman.home.nixos = { pkgs, ... }: {
    home.packages = [ pkgs.kooha ];
  };
}
