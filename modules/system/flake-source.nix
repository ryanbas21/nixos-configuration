# Supply the flake source and revision metadata to host-module consumers.
# nixosSystem provides these for real host outputs; keeping mkDefault
# definitions here gives direct VM-test imports the same Nix path and
# version metadata without overriding nixosSystem's own values.
{
  inputs,
  lib,
  ...
}: {
  nixos.modules.base = {
    nixpkgs.flake.source = lib.mkDefault inputs.nixpkgs.outPath;

    system.nixos = {
      versionSuffix = lib.mkDefault ".${lib.substring 0 8 (inputs.nixpkgs.lastModifiedDate or "19700101")}.${inputs.nixpkgs.shortRev or "dirty"}";
      revision = lib.mkDefault (inputs.nixpkgs.rev or null);
    };
  };
}
