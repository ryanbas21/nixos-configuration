# elmls language-server setup.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "elmls" ];
  vim.extraPackages = [
    pkgs.elmPackages.elm
    pkgs.elmPackages.elm-language-server
    pkgs.elmPackages.elm-format
  ];
}
