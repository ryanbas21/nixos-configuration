# Additional frontend language servers beyond the existing Svelte/TypeScript stack.
{ pkgs, ... }:
let
  candidates = [
    { server = "astro"; package = "astro-language-server"; }
    # vue-language-server 3.3.14 currently builds with pnpm 11.27.0,
    # which nixpkgs rejects as insecure (CVE-2026-151531 and CVE-2026-151532).
    # Re-enable once nixpkgs updates its build-time pnpm to >= 11.28.5.
    { server = "graphql"; package = "graphql-language-service-cli"; }
  ];
  available = builtins.filter (item: builtins.hasAttr item.package pkgs) candidates;
in
{
  ryan.nvim.lspServers = map (item: item.server) available;
  vim.extraPackages = map (item: builtins.getAttr item.package pkgs) available;
}
