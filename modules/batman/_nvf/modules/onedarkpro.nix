# OnedarkPro theme and highlight configuration.
{ pkgs, lib, ... }:
let inherit (lib.generators) mkLuaInline; vp = pkgs.vimPlugins;
in {
  vim.lazy.plugins = {
# ---- onedarkpro (was lazy=false, priority 999; `make extras` build
      # step skipped — the default themes are in the repo)
      "${vp.onedarkpro-nvim.pname}" = {
        package = vp.onedarkpro-nvim;
        lazy = false;
        priority = 999;
        setupModule = "onedarkpro";
        setupOpts = mkLuaInline ''
          {
            colors = {
              onedark = {
                codeblock = "require('onedarkpro.helpers').lighten('bg', 2, 'onedark')",
                statusline_bg = "#2e323b",
                statuscolumn_border = "#4b5160",
                ellipsis = "#808080",
                picker_results = "require('onedarkpro.helpers').darken('bg', 4, 'onedark')",
                picker_selection = "require('onedarkpro.helpers').darken('bg', 8, 'onedark')",
                breadcrumbs = "require('onedarkpro.helpers').darken('gray', 10, 'onedark')",
                light_gray = "require('onedarkpro.helpers').darken('gray', 7, 'onedark')",
              },
              rainbow = {
                "''${green}",
                "''${blue}",
                "''${purple}",
                "''${red}",
                "''${orange}",
                "''${yellow}",
                "''${cyan}",
              },
            },
            highlights = {
              ["@markup.quote.markdown"] = { italic = true, extend = true },
              NormalFloat = { bg = "''${bg}" },
              FloatBorder = { fg = "''${gray}", bg = "''${bg}" },
              CursorLineNr = { bg = "''${bg}", fg = "''${fg}", italic = true },
              MatchParen = { fg = "''${cyan}" },
              ModeMsg = { fg = "''${gray}" },
              Search = { bg = "''${selection}", fg = "''${yellow}", underline = true },
              VimLogo = { fg = { dark = "#81b766", light = "#029632" } },
              SnacksDashboardDesc = { fg = "''${blue}", bold = true },
              SnacksDashboardKey = { fg = "''${orange}", bold = true, italic = true },
              SnacksDashboardIcon = { fg = "''${blue}" },
              LuaSnipChoiceNode = { fg = "''${yellow}" },
              LuaSnipInsertNode = { fg = "''${yellow}" },
              NeotestAdapterName = { fg = "''${purple}", bold = true },
              NeotestFocused = { bold = true },
              NeotestNamespace = { fg = "''${blue}", bold = true },
              UfoFoldedEllipsis = { fg = "''${yellow}" },
              SnacksPickerDir = { fg = "''${gray}", italic = true },
              SnacksPickerPreview = { bg = "''${bg}" },
              SnacksPickerPreviewBorder = { fg = "''${bg}", bg = "''${bg}" },
              SnacksPickerPreviewTitle = { bg = "''${green}", fg = "''${bg}", bold = true },
            },
            caching = false,
            cache_path = vim.fn.expand(vim.fn.stdpath "cache" .. "/onedarkpro_dotfiles"),
            plugins = {
              barbar = false,
              lsp_saga = false,
              marks = false,
              polygot = false,
              startify = false,
              telescope = false,
              trouble = false,
              vim_ultest = false,
              which_key = false,
            },
            styles = {
              tags = "italic",
              methods = "bold",
              functions = "bold",
              keywords = "italic",
              comments = "italic",
              parameters = "italic",
              conditionals = "italic",
              virtual_text = "italic",
            },
            options = {
              cursorline = true,
            },
          }
        '';
        after = ''
          vim.cmd.colorscheme "onedark"
        '';
      };
  };
}
