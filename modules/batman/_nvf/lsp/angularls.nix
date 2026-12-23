# angularls language-server setup.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "angularls" ];
  vim.extraPackages = [ pkgs.angular-language-server ];
}
