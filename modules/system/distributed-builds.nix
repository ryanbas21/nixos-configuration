{ ... }:
{
  nixos.modules.base = { ... }: {
    nix.distributedBuilds = true;
    nix.settings.builders-use-substitutes = true;
    nix.buildMachines = [
      {
        hostName = "192.168.1.82";
        sshUser = "remotebuild";
        sshKey = "/home/batman/.ssh/harmonia";
        system = "x86_64-linux";
        supportedFeatures = [ "nixos-test" "big-parallel" "kvm" ];
      }
    ];
    systemd.services.nix-daemon.environment.NIX_SSHOPTS =
      "-o IdentitiesOnly=yes -o IdentityFile=/home/batman/.ssh/harmonia -o StrictHostKeyChecking=yes -o BatchMode=yes";

  };
}
