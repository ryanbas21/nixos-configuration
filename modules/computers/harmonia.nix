{ inputs, ... }: {
  nixos.hostModules.harmonia.module =
  { config, lib, pkgs, ... }:
      let
        nixStoreServeOnly = pkgs.writeShellScript "nix-store-serve-only" ''
          case "$SSH_ORIGINAL_COMMAND" in
            "nix-store --serve"*) exec $SSH_ORIGINAL_COMMAND ;;
            "nix daemon"*) exec $SSH_ORIGINAL_COMMAND ;;
            *) echo "authorized for the nix store protocol only" >&2; exit 1 ;;
          esac
        '';
      in
      {
        networking.hostName = "harmonia";

        system.stateVersion = "26.05";

        imports = [
          ./harmonia/_hardware.nix
          ./harmonia/_remote-builder.nix
          ./harmonia/_vulnix-cache.nix
          inputs.agenix.nixosModules.default
        ];

        services.openssh.enable = true;
        services.openssh.settings.PasswordAuthentication = false;
        time.timeZone = "America/Denver";
        zramSwap.enable = true;
        boot.kernel.sysctl = {
          "vm.swappiness" = 180;
          "vm.watermark_boost_factor" = 0;
          "vm.watermark_scale_factor" = 125;
          "vm.page-cluster" = 0;
        };
        services.openssh.openFirewall = false;
        networking.nftables.enable = true;
        networking.firewall.extraInputRules = ''
          ip saddr 192.168.1.0/24 tcp dport { 22, 5000 } accept
        '';
        nix.settings.experimental-features = [ "nix-command" "flakes" ];

        environment.systemPackages = with pkgs; [ git curl wget htop vim ];
        services.harmonia.cache = {
          enable = true;
          settings = {
            priority = 10;
          };
          signKeyPaths = [ config.age.secrets.harmonia-signing-key.path ];
        };
        age.identityPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
        age.secrets.harmonia-signing-key.file = ../../secrets/harmonia-signing-key.age;

        users.users.root.openssh.authorizedKeys.keys = [
          "from=\"192.168.1.0/24\",no-X11-forwarding,no-agent-forwarding,no-port-forwarding ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIlMK7jt86TlHnzvths3bWymyEZfmfxJcUQ1PkuJ/HEJ desktop-nix-cache-push"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIELiz8KiOJ2x7L1J2yx3X8RZkZ3bd/uHcsUH5rzVw8Cl batman@nixos"
        ];

        users.users.remotebuild.openssh.authorizedKeys.keys = [
          "from=\\"192.168.1.0/24\\",no-pty,no-X11-forwarding,no-agent-forwarding,no-port-forwarding,command=\\"${nixStoreServeOnly}\\" ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHfLjVoQb6UFKvs5mo4PdTBWILJksyQytl6/vjJWG01y framework-remote-build"
        ];

        system.activationScripts.harmoniaRootLegacyAuthorizedKeys =
          lib.stringAfter [ "users" ] ''
            if [ -f /root/.ssh/authorized_keys ]; then
              mv /root/.ssh/authorized_keys /root/.ssh/authorized_keys.pre-managed
              echo "harmonia: archived legacy /root/.ssh/authorized_keys — root keys are owned by /etc/ssh/authorized_keys.d/root" >&2
            fi
          '';

        assertions = [
          {
            assertion =
              lib.hasInfix "REPLACE-ME" config.fileSystems."/".device
              || config.users.users.root.openssh.authorizedKeys.keys != [ ];
            message = "harmonia: root authorized_keys is empty — a switch would replace the server's key file and lock out remote access. Paste the desktop push key (docs/programs/nix-caches.md, adoption runbook).";
          }
          {
            assertion = !config.nix.gc.automatic;
            message = "harmonia: nix.gc.automatic is on — a collector on the LAN cache host deletes the cache itself (2026-09-07: 7,304 paths / 38.4 GiB). See modules/system/maintenance.nix.";
          }
        ];
  };
}
