# Language servers that need no dedicated language module.
{ pkgs, lib, ... }:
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
  ryan.nvim.lspServers = [
    "angularls"
    "bashls"
    "clojure_lsp"
    "cssls"
    "elixirls"
    "eslint"
    "gopls"
    "html"
    "jdtls"
    "jsonls"
    "prismals"
    "rust_analyzer"
    "stylelint_lsp"
    "svelte"
    "tailwindcss"
  ];

  vim.extraPackages = [
    pkgs.angular-language-server
    pkgs.bash-language-server
    pkgs.clojure-lsp
    pkgs.vscode-langservers-extracted
    pkgs.elixir-ls
    pkgs.gopls
    pkgs.jdt-language-server
    pkgs.prisma-language-server
    pkgs.rust-analyzer
    pkgs.stylelint-lsp
    pkgs.stylelint
    pkgs.svelte-language-server
    pkgs.tailwindcss-language-server
  ];

  vim.extraPlugins.schemastore-nvim.package = schemastore-nvim;

  vim.formatter.conform-nvim.setupOpts.formatters_by_ft = {
    css = [ "prettierd" ];
    html = mkLuaInline ''{ "prettierd", "prettier", "biome", stop_after_first = true }'';
    json = mkLuaInline ''{ "dprint", "biome", "prettierd", stop_after_first = true }'';
  };
}
