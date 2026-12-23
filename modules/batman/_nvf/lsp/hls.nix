# Haskell Language Server and Haskell tooling.
{ pkgs, ... }:
{
  # haskell-tools owns starting HLS; do not also register it with vim.lsp.enable.
  vim.extraPackages = [
    pkgs.haskell-language-server
    pkgs.hlint
    pkgs.haskellPackages.fourmolu
  ];
}
