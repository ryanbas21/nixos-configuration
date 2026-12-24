# PureScript language server runtime and formatter.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "purescriptls" ];
  # nixpkgs does not package purescript-language-server or purs-tidy.
  # The project shell supplies those commands; Node.js provides the runtime.
  vim.extraPackages = [ pkgs.nodejs ];
  vim.formatter.conform-nvim.setupOpts.formatters_by_ft.purescript = [ "purs-tidy" ];
}
