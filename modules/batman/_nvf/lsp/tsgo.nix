# tsgo is resolved from the project's @typescript/native-preview dependency.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "tsgo" ];
  vim.extraPackages = [ pkgs.nodejs ];
}
