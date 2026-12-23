# hover.nvim plugin, setup, and keybindings.
{ pkgs, ... }:
let vp = pkgs.vimPlugins;
in {
  vim.lazy.plugins = {
# ---- hover.nvim
      "${vp.hover-nvim.pname}" = {
        package = vp.hover-nvim;
        keys = [
          {
            key = "K";
            mode = "n";
            action = "function() require('hover').hover() end";
            lua = true;
            desc = "hover.nvim";
          }
          {
            key = "gK";
            mode = "n";
            action = "function() require('hover').hover_select() end";
            lua = true;
            desc = "hover select provider";
          }
          {
            key = "<C-p>";
            mode = "n";
            action = "function() require('hover').hover_switch 'previous' end";
            lua = true;
            desc = "hover previous provider";
          }
          {
            key = "<C-y>";
            mode = "n";
            action = "function() require('hover').hover_switch 'next' end";
            lua = true;
            desc = "hover next provider";
          }
          {
            key = "<MouseMove>";
            mode = "n";
            action = ''
              function()
                
                require('hover').hover_mouse {}
              end
            '';
            lua = true;
            desc = "hover mouse move";
          }
        ];
        after = ''
          require("hover").setup {
            init = function()
              -- Require providers
              require "hover.providers.lsp"
              require "hover.providers.gh"
              require "hover.providers.gh_user"
              -- require "hover.providers.jira"
              -- require "hover.providers.dap"
              require "hover.providers.fold_preview"
              require "hover.providers.diagnostic"
              -- require "hover.providers.man"
              require "hover.providers.dictionary"
            end,
            preview_opts = {
              border = "single",
            },
            preview_window = true,
            title = true,
            mouse_providers = {
              "LSP",
            },
            mouse_delay = 1000,
          }
        '';
      };
  };
}
