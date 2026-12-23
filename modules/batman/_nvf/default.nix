# Entry point for the manually imported NVF settings modules.
# Keep this list as the map of the editor configuration's responsibilities.
{ ... }:
{
  imports = [
    ./core.nix
    ./modules/default.nix
    ./lsp/default.nix
    ./lang/default.nix
    ./lazy-lsp.nix
    ./packages.nix
  ];
}
