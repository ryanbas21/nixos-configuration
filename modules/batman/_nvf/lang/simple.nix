# Language servers without additional language-specific configuration.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [
    "angularls"
    "bashls"
    "clojure_lsp"
    "elixirls"
    "eslint"
    "gopls"
    "jdtls"
    "prismals"
    "rust_analyzer"
    "stylelint_lsp"
    "svelte"
    "tailwindcss"
  ];
  vim.extraPackages = [
    pkgs.angular-language-server
    pkgs.bash-language-server
    pkgs.clojure-lsp
    pkgs.elixir-ls
    pkgs.gopls
    pkgs.jdt-language-server
    pkgs.prisma-language-server
    pkgs.rust-analyzer
    pkgs.stylelint-lsp
    pkgs.stylelint
    pkgs.svelte-language-server
    pkgs.tailwindcss-language-server
  ];
}
