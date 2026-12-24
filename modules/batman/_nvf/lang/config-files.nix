# Language servers for common configuration and infrastructure files.
{ lib, pkgs, ... }:
let
  candidates = [
    { server = "taplo"; package = "taplo"; }
    { server = "dockerls"; package = "dockerfile-language-server-nodejs"; }
    { server = "terraformls"; package = "terraform-ls"; }
    { server = "lemminx"; package = "lemminx"; }
    { server = "sqls"; package = "sqls"; }
    { server = "texlab"; package = "texlab"; }
    { server = "helm_ls"; package = "helm-ls"; }
    { server = "just"; package = "just-lsp"; }
  ];
  available = builtins.filter (item: builtins.hasAttr item.package pkgs) candidates;
in
{
  ryan.nvim.lspServers = map (item: item.server) available;
  vim.extraPackages = map (item: builtins.getAttr item.package pkgs) available;
  vim.formatter.conform-nvim.setupOpts.formatters_by_ft.toml = lib.mkIf
    (builtins.hasAttr "taplo" pkgs)
    [ "taplo" ];
}
