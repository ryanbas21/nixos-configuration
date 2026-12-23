# Nix language server and formatter.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "nixd" ];
  vim.extraPackages = [ pkgs.nixd pkgs.nixfmt ];
}
