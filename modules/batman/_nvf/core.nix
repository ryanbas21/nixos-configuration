# NVF runtime paths, Treesitter, and shared LSP plugin support.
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
    vendoredKeymaps.enable = false;

    additionalRuntimePaths = [
      {
        path = nvimCfg;
        position = "prepend";
      }
    ];

    extraLuaFiles = [
      (nvimCfg + "/lua/options.lua")
      (nvimCfg + "/lua/mappings.lua")
      (nvimCfg + "/lua/autocmds.lua")
    ];

    treesitter = {
      enable = true;
      grammars = vp.nvim-treesitter.allGrammars;
      highlight.enable = true;
      indent.enable = false;
      fold = false;
    };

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
