# TypeScript, JavaScript, and Effect language-service configuration.
{ lib, pkgs, ... }:
let
  inherit (lib.generators) mkLuaInline;
in
{
  ryan.nvim.lspServers = [ "dprint" "ts_ls" "tsgo" ];

  vim.extraPackages = [
    pkgs.dprint
    pkgs.nodejs
    pkgs.typescript-language-server
  ];

  vim.formatter.conform-nvim.setupOpts = {
    formatters.dprint.require_cwd = true;
    formatters_by_ft = {
      typescript = mkLuaInline ''{ "dprint", "biome", "prettierd", stop_after_first = true }'';
      javascript = mkLuaInline ''{ "dprint", "biome", "prettierd", stop_after_first = true }'';
      typescriptreact = mkLuaInline ''{ "dprint", "biome", "prettierd", stop_after_first = true }'';
      javascriptreact = mkLuaInline ''{ "dprint", "biome", "prettierd", stop_after_first = true }'';
    };
  };

  vim.luaConfigRC.typescript = ''
    vim.lsp.config("ts_ls", {
      before_init = function(init_params, config)
        local els = (config.root_dir or "") .. "/node_modules/@effect/language-service"
        if vim.uv.fs_stat(els) then
          init_params.initializationOptions = vim.tbl_deep_extend("force", init_params.initializationOptions or {}, {
            plugins = {
              {
                name = "@effect/language-service",
                location = els,
                enableForWorkspaceTypeOperation = true,
              },
            },
          })
        end
      end,
    })

    local function ts_root(want_ts_ls)
      return function(bufnr, on_dir)
        local root = vim.fs.root(bufnr, {
          { "pnpm-lock.yaml", "package-lock.json", "yarn.lock", "bun.lock", "bun.lockb" },
          { ".git" },
        }) or vim.fn.getcwd()
        local effect = vim.uv.fs_stat(root .. "/node_modules/@effect/language-service") ~= nil
        local tsgo = vim.fs.find("node_modules/.bin/tsgo", {
          path = vim.api.nvim_buf_get_name(bufnr),
          upward = true,
        })[1]
        local use_ts_ls = effect or tsgo == nil
        if use_ts_ls == want_ts_ls then on_dir(root) end
      end
    end

    vim.lsp.config("ts_ls", { root_dir = ts_root(true) })
    vim.lsp.config("tsgo", { root_dir = ts_root(false) })
  '';
}
