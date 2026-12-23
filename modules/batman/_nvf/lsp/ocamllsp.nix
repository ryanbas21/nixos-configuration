# OCaml Language Server and formatter.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "ocamllsp" ];
  vim.extraPackages = [
    pkgs.ocamlPackages.ocaml-lsp
    pkgs.ocamlformat
  ];
}
