# Markdown language server and formatter.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "marksman" ];
  vim.extraPackages = [ pkgs.marksman pkgs.mdformat ];
  vim.formatter.conform-nvim.setupOpts.formatters_by_ft.markdown = [ "mdformat" ];
}
