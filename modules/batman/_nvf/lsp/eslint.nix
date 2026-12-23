# eslint language-server setup.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "eslint" ];
  vim.extraPackages = [ pkgs.vscode-langservers-extracted ];
}
