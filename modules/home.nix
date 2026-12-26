# Standalone Home Manager exports for Apple Silicon macOS.
{ config, inputs, unfreeNames, lib, ... }:
let
  mkMac = { username, homeDirectory, forceNixConfig ? false }:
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
        (lib.optionalAttrs forceNixConfig {
          xdg.configFile."nix/nix.conf".force = true;
        })
        {
          home = {
            inherit username;
            inherit homeDirectory;
            stateVersion = "26.05";
          };
        }
      ];
    };
in
{
  flake.homeConfigurations = {
    ryan-apple-silicon-mac = mkMac {
      username = "ryan";
      homeDirectory = "/Users/ryan.basmajian";
    };

    # Disposable identity for the macOS activation integration test.
    ci-macos = mkMac {
      username = "runner";
      homeDirectory = "/Users/runner";
      forceNixConfig = true;
    };
  };
}
