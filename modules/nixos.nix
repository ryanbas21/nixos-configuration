{ config, lib, inputs, ... }: {
  options.nixos.hostModules = lib.mkOption {
    type = lib.types.lazyAttrsOf lib.types.deferredModule;
    default = { };
  };

  config = {
    flake.nixosConfigurations = lib.mapAttrs
      (_name: module: inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [ module ];
      })
      config.nixos.hostModules;

    flake.checks.x86_64-linux = lib.mapAttrs'
      (name: host: lib.nameValuePair
        "configurations:nixos:${name}"
        host.config.system.build.toplevel)
      config.flake.nixosConfigurations;
  };
}
