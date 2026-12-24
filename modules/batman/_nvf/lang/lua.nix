# Lua language server, formatter, and linter.
{ pkgs, ... }:
{
  ryan.nvim.lspServers = [ "lua_ls" ];
  vim.extraPackages = [
    pkgs.lua-language-server
    pkgs.stylua
    pkgs.luajitPackages.luacheck
  ];
  vim.formatter.conform-nvim.setupOpts.formatters_by_ft = {
    lua = [ "stylua" ];
    luals = [ "stylua" ];
  };
  vim.diagnostics.nvim-lint.linters_by_ft.lua = [ "luacheck" ];
}
