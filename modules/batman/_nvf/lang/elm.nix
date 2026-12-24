# Elm language server and formatter.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "elmls" ];
  vim.extraPackages = [
    pkgs.elmPackages.elm
    pkgs.elmPackages.elm-language-server
    pkgs.elmPackages.elm-format
  ];
  vim.formatter.conform-nvim.setupOpts.formatters_by_ft.elm = [ "elm_format" ];
}
