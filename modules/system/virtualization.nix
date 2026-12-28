# Docker (system daemon + rootless) and VirtualBox host. Assigned to
# nixos.modules.desktop, so headless hosts do not inherit either.
{ ... }:

{
  nixos.modules.desktop = {
    virtualisation = {
      docker = {
        enable = true;
        enableOnBoot = false;
      };

      virtualbox.host.enable = true;
    };

    users.users.batman.extraGroups = [
      "docker"
      "vboxusers"
    ];
  };
}
