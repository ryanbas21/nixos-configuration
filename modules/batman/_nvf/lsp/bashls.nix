# bashls language-server setup.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "bashls" ];
  vim.extraPackages = [ pkgs.bash-language-server ];
}
