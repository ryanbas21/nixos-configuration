# Python language server, formatter, and linter.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "pyright" ];
  vim.extraPackages = [ pkgs.pyright pkgs.ruff ];
  vim.formatter.conform-nvim.setupOpts.formatters_by_ft.python = [ "ruff_format" ];
  vim.diagnostics.nvim-lint.linters_by_ft.python = [ "ruff" ];
}
