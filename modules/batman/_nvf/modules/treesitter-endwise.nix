# treesitter-endwise plugin, setup, and keybindings.
{ pkgs, ... }:
let vp = pkgs.vimPlugins;
in {
  vim.lazy.plugins = {
# ---- treesitter endwise (no config in the original spec either)
      "${vp.nvim-treesitter-endwise.pname}" = {
        package = vp.nvim-treesitter-endwise;
        event = "InsertEnter";
      };
  };
}
