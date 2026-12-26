# Advisory end-to-end install trial for the primary NixOS host.
#
# Unlike the regular disko round-trip (which installs a minimal NixOS
# system), this extends the real nixosConfigurations.nixos module graph,
# formats the tracked disko layout on a disposable QEMU disk, installs
# that host's system toplevel, and boots it. The host's LUKS layout is
# exercised with a throwaway keyfile in place of the machine's TPM slot;
# Home Manager's activation hooks receive the same committed throwaway
# test credentials used by vm-tests.nix.
#
# This is deliberately a separate, advisory check. The workflow that runs
# it uses continue-on-error and is not part of the required CI workflow.
{ config, lib, inputs, ... }:
let
  pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;
  hostEval = config.flake.nixosConfigurations.nixos;

  diskoLib = pkgs.callPackage "${inputs.disko}/lib" {
    makeTest = import "${inputs.nixpkgs}/nixos/tests/make-test-python.nix";
    eval-config = import "${inputs.nixpkgs}/nixos/lib/eval-config.nix";
    qemu-common = import "${inputs.nixpkgs}/nixos/lib/qemu-common.nix";
  };

  testGpgFingerprint = "BCB847C56E49C73AB5EA4EFDF2A3CD24F27B2319";

  productionHostWithTestEnvironment = { config, lib, modulesPath, ... }: {
    imports = [
      "${inputs.disko}/module.nix"
      (modulesPath + "/testing/test-instrumentation.nix")
      (modulesPath + "/profiles/qemu-guest.nix")
    ];

    # Let disko generate the real ESP/LUKS/btrfs filesystems for the
    # remapped QEMU disk. The tracked host hardware module already uses
    # the matching PARTLABELs and /dev/mapper/cryptroot paths.
    disko.enableConfig = true;

    # The real host unlocks via TPM. A disposable keyfile stands in for
    # that TPM slot in QEMU; it is never derived from or related to the
    # machine's real credentials.
    boot.initrd.luks.devices."cryptroot".keyFile = "/tmp/secret.key";
    boot.initrd.luks.devices."cryptroot".crypttabExtraOpts = lib.mkForce [ ];
    boot.initrd.secrets."/tmp/secret.key" = pkgs.writeText "nixos-trial-luks-key" "secretsecret";

    # A portable UEFI boot path for the QEMU guest.
    boot.loader.systemd-boot.enable = lib.mkForce true;
    boot.loader.grub.enable = lib.mkForce false;

    # The disko harness shares the store over 9p; keeping /nix/store
    # off the scratch disk makes the test practical on hosted runners.
    fileSystems."/nix/store" = lib.mkForce {
      device = "nix-store";
      fsType = "9p";
      neededForBoot = true;
      options = [ "trans=virtio" "version=9p2000.L" "cache=loose" ];
    };

    # Never try to decrypt production age files in CI.
    age.secrets = lib.mkForce { };
    # The test's /nix/store is a shared 9p mount. Do not ask the daemon
    # to chown that host-provided filesystem to the build-users group.
    nix.settings.build-users-group = lib.mkForce "";
    services.clamav.daemon.enable = lib.mkForce false;
    services.clamav.updater.enable = lib.mkForce false;

    # Seed the disposable activation identity before Home Manager runs,
    # matching the real install runbook without exposing any real key.
    systemd.services.vm-test-identity = {
      description = "Seed throwaway identity for the NixOS install trial";
      before = [ "home-manager-batman.service" ];
      after = [ "nss-lookup.target" ];
      wantedBy = [ "home-manager-batman.service" ];
      serviceConfig.Type = "oneshot";
      # disko's test harness loads the closure registration into the
      # installer's Nix database, not the target's. Register the Home
      # Manager closure here so activation can realise it.
      script = ''
        ${config.nix.package}/bin/nix-store --load-db < ${pkgs.closureInfo {
          rootPaths = [ config.home-manager.users.batman.home.activationPackage ];
        }}/registration

        install -d -m 700 -o batman /home/batman/.ssh
        install -m 600 -o batman ${./vm-tests/test-identity} /home/batman/.ssh/id_borg
      '';
    };

    home-manager.users.batman = { lib, ... }: {

      # Omit the production Vicinae secret override in this disposable VM.

      programs.vicinae.settingOverrides = lib.mkForce [];

      # Keep Home Manager secret paths defined, but disable decryption in the disposable VM.
      age.enable = lib.mkForce false;
      activationSecrets.gpg.file = lib.mkForce ./vm-tests/test-gpg.age;
      activationSecrets.gpg.fingerprint = lib.mkForce testGpgFingerprint;
      activationSecrets.cachix.authToken = lib.mkForce ./vm-tests/test-cachix-auth-token.age;
      activationSecrets.cachix.signingKey = lib.mkForce ./vm-tests/test-cachix-signing-key.age;
      activationSecrets.hypnotixProviders = lib.mkForce ./vm-tests/test-hypnotix-providers.age;
    };
  };
in
{
  flake.checks.x86_64-linux."nixos:full-install-trial" =
    diskoLib.testLib.makeDiskoTest {
      name = "nixos-full-install-trial";
      inherit pkgs;
      disko-config = ./computers/nixos/_disko.nix;
      extendModules = hostEval.extendModules;
      extraInstallerConfig.virtualisation.emptyDiskImages = lib.mkForce [ 4096 ];
      extraSystemConfig = productionHostWithTestEnvironment;
      extraTestScript = ''
        import re

        machine.wait_for_unit("multi-user.target")

        # Preserve the real activation as a hard requirement, but print
        # its journal before failing so CI exposes the underlying hook error.
        if machine.execute("systemctl is-active --quiet home-manager-batman.service")[0] != 0:
            print(machine.succeed("systemctl status home-manager-batman.service --no-pager || true"))
            print(machine.succeed("systemctl cat home-manager-batman.service || true"))
            print(machine.succeed("systemctl show home-manager-batman.service -p ExecStart -p User -p Environment --no-pager || true"))
            print(machine.succeed("journalctl -b -u home-manager-batman.service --no-pager || true"))
            print(machine.succeed("journalctl -b -u vm-test-identity.service --no-pager || true"))
            print(machine.succeed("ls -la /home/batman/.ssh /home/batman || true"))
            unit = machine.succeed("systemctl cat home-manager-batman.service || true")
            print(unit)
            wrapper_match = re.search(r"(/nix/store/[a-z0-9]{32}-hm-setup-env)", unit)
            generation_match = re.search(r"(/nix/store/[a-z0-9]{32}-home-manager-generation)", unit)
            if wrapper_match and generation_match:
                wrapper = wrapper_match.group(1)
                generation = generation_match.group(1)
                root = "/tmp/hm-debug-root"
                for cmd in [
                    f"nix-store --check-validity {generation}",
                    f"nix-store -vv --realise {generation} --add-root {root}",
                ]:
                    status, out = machine.execute(f"su - batman -c '{cmd}' 2>&1")
                    print(f"=== {cmd} (exit {status}) ===")
                    print(out)
                print(machine.succeed("journalctl -b -u nix-daemon --no-pager || true"))
                print("=== Home Manager setup wrapper ===")
                print(machine.succeed(f"sed -n '1,240p' {wrapper} || true"))
                print("=== Home Manager generation files ===")
                print(machine.succeed(f"find {generation} -maxdepth 2 -type f -printf '%p\\n' || true"))
                print("=== Trace setup wrapper ===")
                print(machine.succeed(f"su - batman -c 'bash -x {wrapper} {generation}' 2>&1 || true"))
                print("=== Trace generation activation script ===")
                print(machine.succeed(f"su - batman -c 'bash -x {generation}/activate' 2>&1 || true"))
            else:
                print("Could not extract Home Manager wrapper/generation paths from unit:")
                print(unit)
            raise Exception("Home Manager activation failed; see the wrapper and generation activation traces above")
        machine.wait_for_unit("home-manager-batman.service")

        assert machine.succeed("hostname").strip() == "nixos"

        # Confirm the production activation hooks completed with only
        # throwaway test material.
        machine.succeed("su - batman -c 'gpg --list-secret-keys ${testGpgFingerprint} >/dev/null'")
        machine.succeed("grep -q test-token-vm-tests /home/batman/.config/cachix/cachix.dhall")
        machine.succeed("systemctl is-active NetworkManager.service")
        machine.succeed("systemctl is-active sshd.service")
        machine.succeed("cryptsetup status cryptroot")

        failed = [
          line
          for line in machine.succeed(
            "systemctl list-units --state=failed --no-legend"
          ).splitlines()
          if line.strip() and "smartd.service" not in line
        ]
        assert not failed, "\\n".join(failed)
      '';
    };
}
