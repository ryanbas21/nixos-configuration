# elixirls language-server setup.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "elixirls" ];
  vim.extraPackages = [ pkgs.elixir-ls ];
}
