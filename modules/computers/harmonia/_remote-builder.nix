{
  programs.ssh.knownHosts = {
    nixbuild = {
      hostNames = [ "eu.nixbuild.net" ];
      publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPIQCZc54poJ8vqawd8TraNryQeJnvH1eLpIDgbiqymM";
    };
  };
  users.users.remotebuild = {
    isSystemUser = true;
    createHome = false;
    group = "remotebuild";
    useDefaultShell = true;

  };

  users.groups.remotebuild = { };

  nix = {
    distributedBuilds = true;
    nrBuildUsers = 64;
    settings = {
      builders = "@/etc/nix/machines";
      trusted-users = [
        "root"
        "remotebuild"
        "batman"
      ];
      allowed-users = [
        "root"
        "remotebuild"
        "batman"
      ];
      max-jobs = "auto";
      cores = 0;
    };
  };

  systemd.services.nix-daemon.serviceConfig = {
    MemoryAccounting = true;
    MemoryMax = "90%";
    OOMScoreAdjust = 500;
  };
}
