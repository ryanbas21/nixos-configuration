# Lua language server, formatter, and linter.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "lua_ls" ];
  vim.extraPackages = [
    pkgs.lua-language-server
    pkgs.stylua
    pkgs.luajitPackages.luacheck
  ];
}
