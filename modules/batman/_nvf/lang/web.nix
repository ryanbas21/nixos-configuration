# CSS, HTML, and JSON language servers, schemas, and formatters.
{ lib, pkgs, ... }:
let
  inherit (lib.generators) mkLuaInline;
  schemastore-nvim = pkgs.vimUtils.buildVimPlugin {
    pname = "schemastore-nvim";
    version = "e954496";
    doCheck = false;
    src = pkgs.fetchFromGitHub {
      owner = "b0o";
      repo = "schemastore.nvim";
      rev = "e954496f8ef22904e8a84f5078f4a110fdc7a0d3";
      hash = "sha256-b8HOclkr3FoCNUDJ6f0ULsfyiQB38+9PNxl0CibVL60=";
    };
  };
in
{
  ryan.nvim.lspServers = [ "cssls" "eslint" "html" "jsonls" ];
  vim.extraPackages = [ pkgs.vscode-langservers-extracted ];
  vim.extraPlugins.schemastore-nvim.package = schemastore-nvim;
  vim.formatter.conform-nvim.setupOpts.formatters_by_ft = {
    css = [ "prettierd" ];
    html = mkLuaInline ''{ "prettierd", "prettier", "biome", stop_after_first = true }'';
    json = mkLuaInline ''{ "dprint", "biome", "prettierd", stop_after_first = true }'';
  };
}
