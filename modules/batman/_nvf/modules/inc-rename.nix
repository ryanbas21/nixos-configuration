# incremental LSP rename plugin, setup, and keybindings.
{ pkgs, ... }:
let vp = pkgs.vimPlugins;
in {
  vim.lazy.plugins = {
# ---- inc-rename
      "${vp.inc-rename-nvim.pname}" = {
        package = vp.inc-rename-nvim;
        event = "LspAttach";
        keys = [
          {
            key = "<leader>rn";
            mode = "n";
            action = ":IncRename ";
            desc = "Rename under cursor";
          }
        ];
        after = ''
          require("inc_rename").setup {}
        '';
      };
  };
}
