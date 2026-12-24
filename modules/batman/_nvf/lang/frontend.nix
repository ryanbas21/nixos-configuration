# Additional frontend language servers beyond the existing Svelte/TypeScript stack.
{ pkgs, ... }:
let
  candidates = [
    { server = "astro"; package = "astro-language-server"; }
    { server = "vue_ls"; package = "vue-language-server"; }
    { server = "graphql"; package = "graphql-language-service-cli"; }
  ];
  available = builtins.filter (item: builtins.hasAttr item.package pkgs) candidates;
in
{
  ryan.nvim.lspServers = map (item: item.server) available;
  vim.extraPackages = map (item: builtins.getAttr item.package pkgs) available;
}
