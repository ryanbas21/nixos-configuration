{ ... }:
{
  nixos.modules.base = { ... }: {
    nix.distributedBuilds = true;
    nix.settings.builders-use-substitutes = true;

    nix.buildMachines = [
      {
        hostName = "eu.nixbuild.net";
        system = "x86_64-linux";
        maxJobs = 100;
        supportedFeatures = [
          "benchmark"
          "big-parallel"
          "ca-derivations"
          "kvm"
          "nixos-test"
        ];
      }
      {
        hostName = "192.168.1.82";
        sshUser = "remotebuild";
        sshKey = "/home/batman/.ssh/harmonia";
        system = "x86_64-linux";
        supportedFeatures = [
          "nixos-test"
          "big-parallel"
          "kvm"
        ];
      }
    ];

    nix.settings.builders = "@/etc/nix/machines";

    programs.ssh.extraConfig = ''
      Host eu.nixbuild.net
        ServerAliveInterval 60
        IdentityFile /home/batman/.ssh/harmonia
    '';

    programs.ssh.knownHosts = {
      nixbuild = {
        hostNames = [ "eu.nixbuild.net" ];
        publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPIQCZc54poJ8vqawd8TraNryQeJnvH1eLpIDgbiqymM";
      };
    };
  };
}
