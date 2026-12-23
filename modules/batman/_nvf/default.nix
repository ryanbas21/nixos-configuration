# Entry point for the manually imported NVF settings modules.
{ ... }:
{
  imports = [
    ./core.nix
    ./modules/default.nix
    ./lsp.nix
    ./lang/default.nix
    ./packages.nix
  ];
}
