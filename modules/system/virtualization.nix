# Docker (system daemon + rootless) and VirtualBox host. Assigned to
# nixos.modules.workstation, so headless hosts do not inherit either.
{ ... }:

{
  nixos.modules.workstation = {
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
