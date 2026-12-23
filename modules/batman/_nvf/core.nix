# NVF core runtime, Treesitter, and native LSP integration.
{ pkgs, ryan-nvim, ... }:
let
  vp = pkgs.vimPlugins;
  nvimCfg = "${ryan-nvim}/nvim/.config/nvim";
in
{
  vim = {
    viAlias = true;
    options.mousemoveevent = true;
    vimAlias = true;

    # Don't let nvf inject its own default keymaps; the user's mappings.lua
    # and the ported plugin specs own all keybindings.
    vendoredKeymaps.enable = false;

    # Expose the existing nvim config dir on the runtimepath (prepended so
    # its lsp/*.lua win over nvim-lspconfig's). NVIM_APPNAME=nvf, so there
    # is no stdpath collision. Makes require("configs..."), require("lsp...")
    # style modules resolve.
    additionalRuntimePaths = [
      {
        path = nvimCfg;
        position = "prepend";
      }
    ];

    # Core lua, sourced as-is at the end of startup (init.lua used to do
    # this in a vim.schedule). init.lua itself is NOT sourced: it bootstraps
    # lazy.nvim and prepends mason to PATH — both retired.
    extraLuaFiles = [
      (nvimCfg + "/lua/options.lua")
      (nvimCfg + "/lua/mappings.lua")
      (nvimCfg + "/lua/autocmds.lua")
    ];

    ########################################################################
    # Treesitter — owned by nvf. Main-branch semantics, all grammars from
    # Nix. The old treesitter plugin spec is intentionally not ported.
    ########################################################################
    treesitter = {
      enable = true;
      grammars = vp.nvim-treesitter.allGrammars;
      highlight.enable = true;
      # the old spec only enabled highlight; keep behavior
      indent.enable = false;
      fold = false;
    };

    ########################################################################
    # LSP plumbing. nvf's lsp module is enabled only to host the
    # lightbulb/lspkind/trouble plugin modules; the actual server configs
    # are the user's own lsp/*.lua files driven by the native
    # `vim.lsp.enable` API (sourced from the nvim-lspconfig entry below,
    # same as configs/lsp/handlers.lua has always done).
    ########################################################################
    lsp = {
      enable = true;
      formatOnSave = false;
      inlayHints.enable = false;

      lightbulb = {
        enable = true;
        autocmd.enable = true;
        setupOpts = {
          sign.enabled = false;
          virtual_text = {
            enabled = true;
            text = "";
          };
        };
      };

      trouble = {
        enable = true;
        setupOpts.modes.preview_float = {
          mode = "diagnostics";
          preview = {
            type = "float";
            relative = "editor";
            border = "rounded";
            title = "Preview";
            title_pos = "center";
            position = [ 0 (-2) ];
            size = {
              width = 0.3;
              height = 0.3;
            };
            zindex = 200;
          };
        };
      };
    };
  };
}
