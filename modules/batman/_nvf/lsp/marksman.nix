# Markdown language server and formatter.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "marksman" ];
  vim.extraPackages = [ pkgs.marksman pkgs.mdformat ];
}
