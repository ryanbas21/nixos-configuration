# tailwindcss language-server setup.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "tailwindcss" ];
  vim.extraPackages = [ pkgs.tailwindcss-language-server ];
}
