# C, C++, CMake, Zig, Typst, and Swift language servers.
{ pkgs, ... }:
let
  candidates = [
    { server = "clangd"; package = "clang-tools"; }
    { server = "neocmake"; package = "neocmakelsp"; }
    { server = "zls"; package = "zls"; }
    { server = "tinymist"; package = "tinymist"; }
    { server = "sourcekit"; package = "swift"; }
  ];
  available = builtins.filter (item: builtins.hasAttr item.package pkgs) candidates;
in
{
  ryan.nvim.lspServers = map (item: item.server) available;
  vim.extraPackages = map (item: builtins.getAttr item.package pkgs) available;
}
