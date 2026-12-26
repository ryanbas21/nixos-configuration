# Real graphical-session integration tests for both desktop hosts.
#
# Each test boots the exact host module in a disposable UEFI QEMU guest,
# activates Home Manager with the same throwaway secret fixtures as the
# boot tests, and logs batman into the selected SDDM Wayland session.
# Plasma and Hyprland are tested independently so failures are attributable.
#
# QEMU uses software rendering; this covers the virtual GPU path available
# on GitHub Linux runners, not physical GPU acceleration or host drivers.
{ config, lib, inputs, ... }:
let
  hosts = [ "nixos" "framework" ];
  sessions = [ "plasma" "hyprland" ];
  cases = builtins.concatMap
    (host: map (session: { inherit host session; }) sessions)
    hosts;
  checkNames = map
    ({ host, session }: "desktop-session:${host}:${session}")
    cases;
  pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;
  fingerprint = "BCB847C56E49C73AB5EA4EFDF2A3CD24F27B2319";
in
{
  flake.checks.x86_64-linux = lib.genAttrs checkNames
    (checkName:
      let
        parts = lib.splitString ":" checkName;
        host = builtins.elemAt parts 1;
        session = builtins.elemAt parts 2;
        hostEval = config.flake.nixosConfigurations.${host};
        hostModule = config.nixos.hostModules.${host}.module;
      in
      pkgs.testers.runNixOSTest {
        name = "${host}-${session}-session-test";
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
            # Wayland compositors need a DRM-capable virtual GPU. The
            # NixOS test driver's default headless VGA device is enough
            # for boot tests, but cannot host a real Plasma/Hyprland session.
            graphics = true;
            qemu.options = [ "-vga virtio" ];
          };

          # The test root is not btrfs and has no physical TPM or host key.
          services.snapper.configs = lib.mkForce { };
          services.clamav.daemon.enable = lib.mkForce false;
          services.clamav.updater.enable = lib.mkForce false;
          age.secrets = lib.mkForce { };
            # Vicinae's production override references its agenix secret.
            # The test VM deliberately has no production user secrets.
            programs.vicinae.settingOverrides = lib.mkForce [];
          # A real login starts Home Manager's agenix user unit. Keep
          # production user secrets out of this VM just as system secrets
          # are excluded above; the activation hooks use the test fixtures.
          boot.initrd.luks.devices = lib.mkForce { };

          # Test-only autologin; production display-manager settings are
          # not modified. Both session desktop files come from host config.
          services.displayManager = {
            defaultSession = session;
            autoLogin = {
              enable = true;
              user = "batman";
            };
          };

          systemd.services.vm-test-identity = {
            description = "Seed disposable identity for desktop VM test";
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
            # Keep production Home Manager agenix secrets out of this VM.
            age.secrets = lib.mkForce { };
            activationSecrets.gpg.file = lib.mkForce ./vm-tests/test-gpg.age;
            activationSecrets.gpg.fingerprint = lib.mkForce fingerprint;
            activationSecrets.cachix.authToken = lib.mkForce ./vm-tests/test-cachix-auth-token.age;
            activationSecrets.cachix.signingKey = lib.mkForce ./vm-tests/test-cachix-signing-key.age;
            activationSecrets.hypnotixProviders = lib.mkForce ./vm-tests/test-hypnotix-providers.age;
          };
        };

        testScript = ''
          import json

          machine.start()
          machine.wait_for_unit("multi-user.target")
          machine.wait_for_unit("home-manager-batman.service")
          machine.wait_for_unit("graphical.target")
          machine.wait_for_unit("display-manager.service")

          if "${session}" == "plasma":
              machine.wait_until_succeeds("pgrep -u batman -x plasmashell")
              machine.wait_until_succeeds("pgrep -u batman -x kwin_wayland")
              machine.wait_until_succeeds("pgrep -u batman -x kded6")
          else:
              # The real Home Manager-generated Lua configuration is loaded
              # by the compositor. Verify the compositor, output and a
              # representative declarative setting through its live IPC.
              machine.wait_until_succeeds("pgrep -u batman -x Hyprland")
              hypr_pid = machine.succeed(
                  "pgrep -u batman -x Hyprland | head -n1"
              ).strip()
              environ = machine.succeed(
                  f"tr '\\0' '\\n' < /proc/{hypr_pid}/environ"
              )
              signature = next(
                  line.split("=", 1)[1]
                  for line in environ.splitlines()
                  if line.startswith("HYPRLAND_INSTANCE_SIGNATURE=")
              )
              runtime_dir = machine.succeed(
                  "printf /run/user/%s $(id -u batman)"
              ).strip()
              hyprctl = (
                  "runuser -u batman -- env "
                  f"XDG_RUNTIME_DIR={runtime_dir} "
                  f"HYPRLAND_INSTANCE_SIGNATURE={signature} "
                  "hyprctl"
              )
              monitors = json.loads(machine.succeed(f"{hyprctl} -j monitors"))
              assert monitors, "Hyprland started without an active monitor"
              layout = json.loads(
                  machine.succeed(f"{hyprctl} -j getoption general:layout")
              )
              assert layout.get("str") == "master", layout
              keyboard = json.loads(
                  machine.succeed(f"{hyprctl} -j getoption input:kb_layout")
              )
              assert keyboard.get("str") == "us", keyboard

          # Confirm SDDM created an active Wayland user session.
          sessions_out = machine.succeed("loginctl list-sessions --no-legend")
          batman_sessions = [
              row.split()
              for row in sessions_out.splitlines()
              if len(row.split()) >= 3 and row.split()[2] == "batman"
          ]
          assert len(batman_sessions) == 1, sessions_out
          login_session = machine.succeed(
              f"loginctl show-session {batman_sessions[0][0]} -p Type -p Class -p State"
          )
          assert "Type=wayland" in login_session, login_session
          assert "Class=user" in login_session, login_session
          assert "State=active" in login_session, login_session

          # Home Manager profile and applications work as the logged-in user.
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
          assert not failed, "\\n".join(failed)
        '';
      });
}
