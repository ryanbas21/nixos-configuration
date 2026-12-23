# Conform formatters and per-filetype formatting policy.
{ lib, ... }:
let
  inherit (lib.generators) mkLuaInline;
in
{
  vim.formatter.conform-nvim = {
    enable = true;
    setupOpts = {
      formatters = {
        dprint.require_cwd = true;
        biome.require_cwd = true;
        prettierd.require_cwd = true;
        prettier.require_cwd = true;
      };
      formatters_by_ft = {
        nix = [ "nixfmt" ];
        lua = [ "stylua" ];
        css = [ "prettierd" ];
        elm = [ "elm_format" ];
        ocaml = [ "ocamlformat" ];
        gleam = [ "gleam" ];
        yaml = [ "yamlfix" ];
        markdown = [ "mdformat" ];
        haskell = [ "fourmolu" ];
        purescript = [ "purs-tidy" ];
        rescript = [ "rescript-format" ];
        python = [ "ruff_format" ];
        html = mkLuaInline ''{ "prettierd", "prettier", "biome", stop_after_first = true }'';
        typescript = mkLuaInline ''{ "dprint", "biome", "prettierd", stop_after_first = true }'';
        javascript = mkLuaInline ''{ "dprint", "biome", "prettierd", stop_after_first = true }'';
        typescriptreact = mkLuaInline ''{ "dprint", "biome", "prettierd", stop_after_first = true }'';
        json = mkLuaInline ''{ "dprint", "biome", "prettierd", stop_after_first = true }'';
        javascriptreact = mkLuaInline ''{ "dprint", "biome", "prettierd", stop_after_first = true }'';
        luals = [ "stylua" ];
        "_" = [ "trim_whitespace" ];
      };
      format_on_save = mkLuaInline ''
        function(bufnr)
          local bufname = vim.api.nvim_buf_get_name(bufnr)
          if bufname:match "package%.json$" then
            return false
          end
          return { timeout_ms = 500, lsp_format = "fallback" }
        end
      '';
    };
  };
}
