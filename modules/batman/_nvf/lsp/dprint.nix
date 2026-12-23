# dprint language-server setup.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "dprint" ];
  vim.extraPackages = [ pkgs.dprint ];
}
