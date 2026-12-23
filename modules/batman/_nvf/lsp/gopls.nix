# gopls language-server setup.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "gopls" ];
  vim.extraPackages = [ pkgs.gopls ];
}
