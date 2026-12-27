{
  users.users.remotebuild = {
    isSystemUser = true;
    createHome = false;
    group = "remotebuild";
    useDefaultShell = true;

  };

  users.groups.remotebuild = { };

  nix = {
    nrBuildUsers = 64;
    settings = {
      trusted-users = [ "root" "remotebuild" ];
      allowed-users = [ "root" "remotebuild" ];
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
