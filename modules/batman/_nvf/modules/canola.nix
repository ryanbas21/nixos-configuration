# canola plugin, setup, and keybindings.
{ pkgs, ... }:
let vp = pkgs.vimPlugins;
in {
  vim.lazy.plugins = {
# ---- canola (oil fork). The fork has NO setup(): config is a
      # plain serializable table in vim.g.canola, read by its own
      # plugin/canola.lua (require("canola").init()) as the pack is
      # sourced — so the old spec's require("canola").setup({...})
      # throws "attempt to call field 'setup' (a nil value)". The table
      # is assigned in `before`, which lz.n runs before sourcing the
      # pack. Two old options are not portable: default_file_explorer
      # (canola always takes over netrw) and g\ toggle_trash (moved to
      # the unpackaged canola-collection); table-form keymaps use the
      # fork's callback= spelling.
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
