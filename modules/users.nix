{lib, mkModuleOption, ...}: {
  options.users = lib.mkOption {
    type = lib.types.lazyAttrsOf (lib.types.submodule (userArgs @ {name, ...}: {
      options = {
        nixos.base = mkModuleOption {
          key = "${name}-nixos-base";
          static = {
            users.users.${name} = {
              isNormalUser = true;
              description = name;
              extraGroups = ["networkmanager" "wheel"];
            };
            home-manager.users.${name} = userArgs.config.home.nixos;
            # Activation can legitimately block for minutes inside
            # reloadSystemd when a changed oneshot unit gets restarted
            # in-switch. 15min avoids false failures during a backup.
            systemd.services."home-manager-${name}".serviceConfig.TimeoutStartSec = lib.mkForce "15min";
          };
        };
        home.base = mkModuleOption {key = "${name}-home-base";};
        home.darwin = mkModuleOption {key = "${name}-home-darwin";};
        home.linuxDesktop = mkModuleOption {key = "${name}-home-linux-desktop";};
        home.nixos = mkModuleOption {
          key = "${name}-home-nixos";
          static.imports = [
            userArgs.config.home.base
            userArgs.config.home.linuxDesktop
          ];
        };
      };
    }));
  };
}
