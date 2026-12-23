# gleam language-server setup.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "gleam" ];
  vim.extraPackages = [ pkgs.gleam ];
}
