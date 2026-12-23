# prismals language-server setup.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "prismals" ];
  vim.extraPackages = [ pkgs.prisma-language-server ];
}
