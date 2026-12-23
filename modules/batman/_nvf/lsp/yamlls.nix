# YAML language server, formatter, and linter.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "yamlls" ];
  vim.extraPackages = [
    pkgs.yaml-language-server
    pkgs.yamlfix
    pkgs.yamllint
  ];
}
