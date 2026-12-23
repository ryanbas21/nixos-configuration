# Lazy-loaded nvim-lspconfig bridge and native LSP activation.
{ lib, pkgs, ryan-nvim, config, ... }:
let
  vp = pkgs.vimPlugins;
  nvimCfg = "${ryan-nvim}/nvim/.config/nvim";
in
{
  vim.lazy.plugins = {
    "${vp.nvim-lspconfig.pname}" = {
      package = vp.nvim-lspconfig;
      event = "BufReadPre";
      after = ''
        dofile("${nvimCfg + "/lua/configs/lsp/handlers.lua"}")
        -- Server-specific configs live in the dotfiles lsp/*.lua directory.
        -- This explicit registry replaces stdpath("config") discovery,
        -- which does not work under NVIM_APPNAME=nvf.
        --
        -- Haskell Tools owns the HLS client; keep its formatter aligned
        -- with Conform even when the dotfiles flake input is pinned.
        vim.lsp.config("hls", {
          settings = { haskell = { formattingProvider = "fourmolu" } },
        })
        -- Effect's language service is a tsserver plugin. Inject it only
        -- for projects that have installed it, and reserve ts_ls for those
        -- workspaces because tsgo cannot load tsserver plugins.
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
        vim.lsp.enable({${lib.concatStringsSep ", " (map (s: "\"" + s + "\"") config.ryan.nvim.lspServers)}})
      '';
    };
  };
}
