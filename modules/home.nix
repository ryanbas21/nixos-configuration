# Standalone Home Manager export for the Apple Silicon Mac.
{ config, lib, inputs, evalModulesModule, unfreeNames, ... }: {
  options.home.configurations = lib.mkOption {
    type = lib.types.lazyAttrsOf (lib.types.submodule (homeArgs @ { ... }: {
      imports = [ evalModulesModule ];
      options = {
        username = lib.mkOption { type = lib.types.str; };
        system = lib.mkOption { type = lib.types.str; };
        homeDirectory = lib.mkOption { type = lib.types.str; };
      };
      config = {
        fn = inputs.home-manager.lib.homeManagerConfiguration;
        args.pkgs = import inputs.nixpkgs {
          system = homeArgs.config.system;
          config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) unfreeNames;
        };
        module = {
          imports = [
            config.homeManager.modules.base
            config.users.batman.home.base
            config.users.batman.home.darwin
          ];

          home = {
            username = homeArgs.config.username;
            homeDirectory = homeArgs.config.homeDirectory;
            stateVersion = "26.05";
          };
        };
      };
    }));
  };
  config = {
    flake.homeConfigurations =
      lib.mapAttrs (_name: { configuration, ... }: configuration) config.home.configurations;

    home.configurations.ryan-apple-silicon-mac = {
      username = "ryan";
      system = "aarch64-darwin";
      homeDirectory = "/Users/ryan.basmajian";
    };
  };
}
