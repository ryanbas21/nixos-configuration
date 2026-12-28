# Docker (system daemon + rootless) and VirtualBox host. Assigned to
# nixos.modules.workstation, so headless hosts do not inherit either.
{ ... }:

{
  nixos.modules.workstation = {
    virtualisation = {
      docker = {
        enable = true;
        enableOnBoot = false;
        # Daily driver: DOCKER_HOST points at the user daemon.
        rootless = {
          enable = true;
          setSocketVariable = true;
        };
      };

      virtualbox.host.enable = true;
    };

    users.users.batman.extraGroups = [
      "vboxusers"
    ];
  };
}
