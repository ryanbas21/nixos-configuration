# YAML language server, formatter, and linter.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "yamlls" ];
  vim.extraPackages = [
    pkgs.yaml-language-server
    pkgs.yamlfix
    pkgs.yamllint
  ];
  vim.formatter.conform-nvim.setupOpts.formatters_by_ft.yaml = [ "yamlfix" ];
  vim.diagnostics.nvim-lint.linters_by_ft.yaml = [ "yamllint" ];
}
