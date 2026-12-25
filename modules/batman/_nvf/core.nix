# Core NVF setup: Treesitter and shared LSP plugin support.
{ pkgs, ... }:
let
  vp = pkgs.vimPlugins;
in
{
  vim = {
    viAlias = true;
    vimAlias = true;
    vendoredKeymaps.enable = false;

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
