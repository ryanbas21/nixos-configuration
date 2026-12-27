{ ... }:
let
  gc = {
    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
  };

  optimise = { nix.settings.auto-optimise-store = true; };

  bootEntries = { boot.loader.systemd-boot.configurationLimit = 10; };
in
{
  nixos.modules.base = gc // optimise // bootEntries;

  nixos.hostModules.harmonia.module = optimise // bootEntries;
}
