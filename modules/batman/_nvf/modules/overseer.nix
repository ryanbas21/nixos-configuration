# overseer plugin, setup, and keybindings.
{ pkgs, ... }:
let vp = pkgs.vimPlugins;
in {
  vim.lazy.plugins = {
# ---- overseer
      "${vp.overseer-nvim.pname}" = {
        package = vp.overseer-nvim;
        setupModule = "overseer";
        setupOpts = {
          templates = [ "builtin" "vscode" ];
          strategy = {
            "toggleterm" = {
              use_shell = false;
              direction = null;
              highlights = null;
              auto_scroll = null;
              close_on_exit = false;
              quit_on_exit = "never";
              open_on_start = true;
              hidden = false;
              on_create = null;
            };
          };
        };
        keys = [
          {
            key = "<leader>or";
            mode = "n";
            action = "<cmd>OverseerRun<cr>";
            desc = "Run Task";
          }
          {
            key = "<leader>ot";
            mode = "n";
            action = "<cmd>OverseerToggle<cr>";
            desc = "Toggle Task List";
          }
        ];
      };
  };
}
