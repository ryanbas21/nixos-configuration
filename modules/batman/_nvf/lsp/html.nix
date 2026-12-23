# html language-server setup.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "html" ];
  vim.extraPackages = [ pkgs.vscode-langservers-extracted ];
}
