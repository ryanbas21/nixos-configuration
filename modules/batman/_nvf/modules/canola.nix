# canola plugin, setup, and keybindings.
{ pkgs, ... }:
let vp = pkgs.vimPlugins;
in {
  vim.lazy.plugins = {
# The fork reads vim.g.canola while its plugin is sourced and has no
      # setup() function. Assign the options in before, which runs first.
      # It always replaces netrw, and its keymap tables use callback=.
      "${vp.canola-nvim.pname}" = {
        package = vp.canola-nvim;
        lazy = false;
        keys = [
          {
            key = "-";
            mode = "n";
            action = "function() require('canola').open_float() end";
            lua = true;
            desc = "Open Oil Directory";
          }
        ];
        before = ''
          vim.g.canola = {
            keymaps = {
              ["g?"] = { callback = "actions.show_help", mode = "n" },
              ["<CR>"] = "actions.select",
              ["<C-s>"] = { callback = "actions.select", opts = { vertical = true } },
              ["<C-h>"] = { callback = "actions.select", opts = { horizontal = true } },
              ["<C-t>"] = { callback = "actions.select", opts = { tab = true } },
              ["<C-p>"] = "actions.preview",
              ["<C-c>"] = { callback = "actions.close", mode = "n" },
              ["<C-q>"] = { callback = "actions.close", mode = "n" },
              ["<C-l>"] = "actions.refresh",
              ["_"] = { callback = "actions.open_cwd", mode = "n" },
              ["`"] = { callback = "actions.cd", mode = "n" },
              ["g~"] = { callback = "actions.cd", opts = { scope = "tab" }, mode = "n" },
              ["gs"] = { callback = "actions.change_sort", mode = "n" },
              ["gx"] = "actions.open_external",
              ["g."] = { callback = "actions.toggle_hidden", mode = "n" },
            },
          }
        '';
      };
  };
}
