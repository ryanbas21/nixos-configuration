# cssls language-server setup.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "cssls" ];
  vim.extraPackages = [ pkgs.vscode-langservers-extracted ];
}
