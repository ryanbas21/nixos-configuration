# OCaml language server and formatter.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "ocamllsp" ];
  vim.extraPackages = [
    pkgs.ocamlPackages.ocaml-lsp
    pkgs.ocamlformat
  ];
  vim.formatter.conform-nvim.setupOpts.formatters_by_ft.ocaml = [ "ocamlformat" ];
}
