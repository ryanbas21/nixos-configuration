# Shared Conform setup and format-on-save policy.
{ lib, ... }:
let
  inherit (lib.generators) mkLuaInline;
in
{
  vim.formatter.conform-nvim = {
    enable = true;
    setupOpts = {
      formatters = {
        biome.require_cwd = true;
        prettierd.require_cwd = true;
        prettier.require_cwd = true;
      };
      formatters_by_ft._ = [ "trim_whitespace" ];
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
