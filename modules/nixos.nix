{
  config,
  lib,
  inputs,
  ...
}:
{
  options.nixos.hostModules = lib.mkOption {
    type = lib.types.lazyAttrsOf (
      lib.types.submodule {
        options.module = lib.mkOption { type = lib.types.deferredModule; };
      }
    );
    default = { };
  };

  config =
    let
      hosts = lib.mapAttrs (
        _name: host:
        inputs.nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [ host.module ];
          specialArgs = { inherit inputs; };
        }
      ) config.nixos.hostModules;
    in
    {
      flake.nixosConfigurations = hosts;
      flake.checks.x86_64-linux = lib.mapAttrs' (
        name: host: lib.nameValuePair "configurations:nixos:${name}" host.config.system.build.toplevel
      ) hosts;
    };
}
