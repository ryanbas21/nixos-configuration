# rust_analyzer language-server setup.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "rust_analyzer" ];
  vim.extraPackages = [ pkgs.rust-analyzer ];
}
