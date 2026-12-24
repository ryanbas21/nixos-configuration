# dprint language server and shared formatter executable.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "dprint" ];
  vim.extraPackages = [ pkgs.dprint ];
  vim.formatter.conform-nvim.setupOpts.formatters.dprint.require_cwd = true;
}
