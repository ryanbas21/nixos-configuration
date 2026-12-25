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
            home-manager.users.${name} = userArgs.config.home.pc;
            systemd.services."home-manager-${name}".serviceConfig.TimeoutStartSec = lib.mkForce "15min";
          };
        };
        home.base = mkModuleOption {key = "${name}-home-base";};
        home.linux = mkModuleOption {key = "${name}-home-linux";};
        home.darwin = mkModuleOption {key = "${name}-home-darwin";};
        home.desktop = mkModuleOption {key = "${name}-home-desktop";};
        home.framework = mkModuleOption {key = "${name}-home-framework";};
        home.linuxDesktop = mkModuleOption {key = "${name}-home-linux-desktop";};
        home.ryanLinux = mkModuleOption {key = "${name}-home-ryan-linux";};
        home.intelMac = mkModuleOption {key = "${name}-home-intel-mac";};
        home.appleSiliconMac = mkModuleOption {key = "${name}-home-apple-silicon-mac";};
        home.pc = mkModuleOption {
          key = "${name}-home-pc";
          static.imports = [
            userArgs.config.home.base
            userArgs.config.home.linux
          ];
        };
      };
    }));
  };
}
