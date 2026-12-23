# PureScript LSP runtime; the project dev shell supplies its npm/Nix toolchain.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "purescriptls" ];
  # nixpkgs does not package purescript-language-server or purs-tidy.
  # Keep Node available; the project shell must expose both commands on PATH.
  vim.extraPackages = [ pkgs.nodejs ];
}
