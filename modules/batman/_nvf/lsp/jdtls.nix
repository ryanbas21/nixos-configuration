# jdtls language-server setup.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "jdtls" ];
  vim.extraPackages = [ pkgs.jdt-language-server ];
}
