# svelte language-server setup.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "svelte" ];
  vim.extraPackages = [ pkgs.svelte-language-server ];
}
