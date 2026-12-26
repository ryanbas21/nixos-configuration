# Exercise real Plasma Wayland logins independently of the host boot tests.
# The only added behavior is test-only SDDM autologin inside disposable QEMU
# guests; production login and display-manager settings are not changed.
# QEMU uses software rendering, so this covers the runner's virtual GPU path,
# not physical GPU acceleration or host-specific graphics drivers.
{ config, lib, inputs, ... }:
let
  hosts = [ "nixos" "framework" ];
  pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;
  fingerprint = "BCB847C56E49C73AB5EA4EFDF2A3CD24F27B2319";
in
{
  flake.checks.x86_64-linux = lib.genAttrs
    (map (host: "plasma:${host}") hosts)
    (checkName:
      let
        host = lib.head (lib.splitString ":" checkName);
        hostEval = config.flake.nixosConfigurations.${host};
        hostModule = config.nixos.hostModules.${host}.module;
      in
      pkgs.testers.runNixOSTest {
        name = "${host}-plasma-session-test";
        node.pkgsReadOnly = false;
        nodes.machine = { ... }: {
          imports = [ hostModule ] ++ lib.optionals (host == "framework") [
            {
              boot.lanzaboote.enable = lib.mkForce false;
              boot.loader.systemd-boot.enable = lib.mkForce true;
            }
          ];
          virtualisation = {
            useEFIBoot = true;
            memorySize = 4096;
            cores = 2;
          };

          # The test root is not btrfs and has no physical TPM or host key.
          services.snapper.configs = lib.mkForce { };
          services.clamav.daemon.enable = lib.mkForce false;
          services.clamav.updater.enable = lib.mkForce false;
          age.secrets = lib.mkForce { };
          boot.initrd.luks.devices = lib.mkForce { };

          # Test-only autologin exercises the host's real SDDM + Plasma setup.
          services.displayManager = {
            defaultSession = "plasma";
            autoLogin = {
              enable = true;
              user = "batman";
            };
          };

          systemd.services.vm-test-identity = {
            description = "Seed disposable identity for Plasma VM test";
            before = [ "home-manager-batman.service" ];
            after = [ "nss-lookup.target" ];
            wantedBy = [ "home-manager-batman.service" ];
            serviceConfig.Type = "oneshot";
            script = ''
              install -d -m 700 -o batman /home/batman/.ssh
              install -m 600 -o batman ${./vm-tests/test-identity} /home/batman/.ssh/id_borg
            '';
          };

          home-manager.users.batman = { lib, ... }: {
            activationSecrets.gpg.file = lib.mkForce ./vm-tests/test-gpg.age;
            activationSecrets.gpg.fingerprint = lib.mkForce fingerprint;
            activationSecrets.cachix.authToken = lib.mkForce ./vm-tests/test-cachix-auth-token.age;
            activationSecrets.cachix.signingKey = lib.mkForce ./vm-tests/test-cachix-signing-key.age;
            activationSecrets.hypnotixProviders = lib.mkForce ./vm-tests/test-hypnotix-providers.age;
          };
        };

        testScript = ''
          machine.start()
          machine.wait_for_unit("multi-user.target")
          machine.wait_for_unit("home-manager-batman.service")
          machine.wait_for_unit("graphical.target")
          machine.wait_for_unit("display-manager.service")

          machine.wait_until_succeeds("pgrep -u batman -x plasmashell")
          machine.wait_until_succeeds("pgrep -u batman -x kwin_wayland")
          machine.wait_until_succeeds("pgrep -u batman -x kded6")

          sessions = machine.succeed("loginctl list-sessions --no-legend")
          batman = [
              row.split()
              for row in sessions.splitlines()
              if len(row.split()) >= 3 and row.split()[2] == "batman"
          ]
          assert len(batman) == 1, sessions
          session = machine.succeed(
              f"loginctl show-session {batman[0][0]} -p Type -p Class -p State"
          )
          assert "Type=wayland" in session, session
          assert "Class=user" in session, session
          assert "State=active" in session, session

          # Confirm Home Manager's user config and apps work after login.
          machine.succeed("su - batman -c 'test -f ~/.config/fish/config.fish'")
          machine.succeed("su - batman -c 'fish -lc true'")
          machine.succeed("su - batman -c 'nvim --headless +qa'")

          assert machine.succeed("hostname").strip() == "${hostEval.config.networking.hostName}"
          failed = [
            line
            for line in machine.succeed(
              "systemctl list-units --state=failed --no-legend"
            ).splitlines()
            if line.strip() and "smartd.service" not in line
          ]
          assert not failed, "\n".join(failed)
        '';
      });
}
