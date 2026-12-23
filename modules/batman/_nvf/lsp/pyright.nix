# Python language server and Ruff tooling.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "pyright" ];
  vim.extraPackages = [ pkgs.pyright pkgs.ruff ];
}
