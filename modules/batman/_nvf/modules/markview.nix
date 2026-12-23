# markview plugin, setup, and keybindings.
{ pkgs, ... }:
let vp = pkgs.vimPlugins;
in {
  vim.lazy.plugins = {
# ---- markview (was lazy=false)
      "${vp.markview-nvim.pname}" = {
        package = vp.markview-nvim;
        lazy = false;
      };
  };
  vim.keymaps = [{ mode = "n"; key = "<leader>mp"; action = ":Markview toggle<CR>"; desc = "Toggle Markdown Preview"; }];
}
