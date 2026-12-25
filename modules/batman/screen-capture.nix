# Kooha screen recorder for Linux desktop sessions.
{ ... }:

{
  users.batman.home.linuxDesktop = { pkgs, ... }: {
    home.packages = [ pkgs.kooha ];
  };
}
