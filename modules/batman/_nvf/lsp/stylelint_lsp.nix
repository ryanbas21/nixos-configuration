# stylelint_lsp language-server setup.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "stylelint_lsp" ];
  vim.extraPackages = [ pkgs.stylelint-lsp pkgs.stylelint ];
}
