# Treesitter-aware end keyword insertion.
{ pkgs, ... }:
let vp = pkgs.vimPlugins;
in {
  vim.lazy.plugins = {

      "${vp.nvim-treesitter-endwise.pname}" = {
        package = vp.nvim-treesitter-endwise;
        event = "InsertEnter";
      };
  };
}
