# clojure_lsp language-server setup.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "clojure_lsp" ];
  vim.extraPackages = [ pkgs.clojure-lsp ];
}
