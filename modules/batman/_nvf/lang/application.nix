# Additional application-language servers.
{ pkgs, ... }:
let
  candidates = [
    { server = "intelephense"; package = "intelephense"; }
    { server = "ruby_lsp"; package = "ruby-lsp"; }
    { server = "kotlin_language_server"; package = "kotlin-language-server"; }
    { server = "csharp_ls"; package = "csharp-ls"; }
    { server = "powershell_es"; package = "powershell-editor-services"; }
  ];
  available = builtins.filter
    (item:
      builtins.hasAttr item.package pkgs
      && (item.package != "intelephense" || (pkgs.config.allowUnfree or false)))
    candidates;
in
{
  ryan.nvim.lspServers = map (item: item.server) available;
  vim.extraPackages = map (item: builtins.getAttr item.package pkgs) available;
}
