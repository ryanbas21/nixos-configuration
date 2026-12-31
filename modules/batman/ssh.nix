# SSH config for batman's machines — client half (the Host blocks in
# home.nixos below) and server half (id_borg in authorized_keys, via the
# nixos.base block at the bottom).
{ ... }: {
  users.batman.home.nixos =
    { lib, pkgs, ... }:
    let
      wakeDesktop = pkgs.writeShellScript "wake-desktop" ''
        host=192.168.1.57
        probe() { ${pkgs.bash}/bin/bash -c "exec 3<>/dev/tcp/$host/22" 2>/dev/null; }
        if probe; then exec ${lib.getExe' pkgs.nmap "ncat"} "$host" 22; fi
        ${pkgs.wol}/bin/wol -i 192.168.1.255 30:56:0f:42:22:00 >/dev/null 2>&1 || true
        for _ in $(seq 1 120); do
          if probe; then exec ${lib.getExe' pkgs.nmap "ncat"} "$host" 22; fi
          sleep 1
        done
        echo "wake-desktop: $host:22 never came up within 120s of the magic packet" >&2
        exit 1
      '';
    in
    {
      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;

        settings = {
          "*" = {
            ForwardAgent = false;
            AddKeysToAgent = "no";
            Compression = false;
            ServerAliveInterval = 0;
            ServerAliveCountMax = 3;
            HashKnownHosts = false;
            UserKnownHostsFile = "~/.ssh/known_hosts";
            ControlMaster = "no";
            ControlPath = "~/.ssh/master-%r@%n:%p";
            ControlPersist = "no";
          };

          "github.com" = {
            HostName = "github.com";
            User = "git";
            IdentityFile = "~/.ssh/git";
            IdentitiesOnly = true;
          };

          "harmonia" = {
            HostName = "192.168.1.82";
            User = "root";
            IdentityFile = "~/.ssh/id_borg";
            IdentitiesOnly = true;
          };

          "media" = {
            HostName = "192.168.1.33";
            User = "ryan";
            IdentityFile = "~/.ssh/id_borg";
            IdentitiesOnly = true;
          };

          "utils" = {
            HostName = "192.168.1.39";
            User = "ryan";
            IdentityFile = "~/.ssh/id_borg";
            IdentitiesOnly = true;
          };

          "ha" = {
            HostName = "192.168.1.38";
            User = "ryan";
            IdentityFile = "~/.ssh/harmonia";
            IdentitiesOnly = true;
          };

          "nas" = {
            HostName = "192.168.1.30";
            User = "ryan";
            IdentityFile = "~/.ssh/id_borg";
            IdentitiesOnly = true;
          };

          "framework" = {
            HostName = "192.168.1.52";
            User = "batman";
            IdentityFile = "~/.ssh/id_borg";
            IdentitiesOnly = true;
          };

          "desktop" = {
            HostName = "192.168.1.57";
            User = "batman";
            IdentityFile = "~/.ssh/id_borg";
            IdentitiesOnly = true;
            ProxyCommand = "${wakeDesktop}";
          };

          "n8n" = {
            HostName = "192.168.1.41";
            User = "ryan";
            IdentityFile = "~/.ssh/id_borg";
            IdentitiesOnly = true;
          };

          "actual" = {
            HostName = "192.168.1.132";
            User = "root";
            IdentityFile = "~/.ssh/id_borg";
            IdentitiesOnly = true;
          };

          "nixbuild" = {
            HostName = "eu.nixbuild.net";
            ServerAliveInterval = 60;
            IdentityFile = "~/.ssh/harmonia";
            IdentitiesOnly = true;
          };
        };
      };
    };

  users.batman.nixos.base = {
    users.users.batman.openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIELiz8KiOJ2x7L1J2yx3X8RZkZ3bd/uHcsUH5rzVw8Cl batman@nixos"
    ];
  };
}
