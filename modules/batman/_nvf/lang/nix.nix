# Nix language server and formatter.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "nixd" ];
  vim.extraPackages = [ pkgs.nixd pkgs.nixfmt ];
  vim.formatter.conform-nvim.setupOpts.formatters_by_ft.nix = [ "nixfmt" ];
}
