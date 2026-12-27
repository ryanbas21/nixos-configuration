{ ... }:

{
  nixos.modules.base = {
    nix.settings.allowed-users = [
      "root"
      "@wheel"
    ];
  };
}
