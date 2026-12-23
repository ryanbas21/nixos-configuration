# Gleam language server and formatter.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "gleam" ];
  vim.extraPackages = [ pkgs.gleam ];
  vim.formatter.conform-nvim.setupOpts.formatters_by_ft.gleam = [ "gleam" ];
}
