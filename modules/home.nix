# Standalone Home Manager export for the Apple Silicon Mac.
{ config, inputs, unfreeNames, lib, ... }: {
  flake.homeConfigurations.ryan-apple-silicon-mac =
    inputs.home-manager.lib.homeManagerConfiguration {
      pkgs = import inputs.nixpkgs {
        system = "aarch64-darwin";
        config.allowUnfreePredicate = pkg:
          builtins.elem (lib.getName pkg) unfreeNames;
      };

      modules = [
        config.homeManager.modules.base
        config.users.batman.home.base
        config.users.batman.home.darwin
        {
          home = {
            username = "ryan";
            homeDirectory = "/Users/ryan.basmajian";
            stateVersion = "26.05";
          };
        }
      ];
    };
}
