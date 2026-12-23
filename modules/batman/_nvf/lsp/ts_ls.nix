# ts_ls language-server setup.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "ts_ls" ];
  vim.extraPackages = [ pkgs.typescript-language-server pkgs.nodejs ];
}
