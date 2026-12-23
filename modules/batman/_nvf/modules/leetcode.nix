# leetcode plugin, setup, and keybindings.
{ pkgs, ... }:
let vp = pkgs.vimPlugins;
in {
  vim.lazy.plugins = {
# ---- leetcode (nvf's leetcode module is not used: it forces
      # telescope.nvim, which this config does not use)
      "leetcode-nvim" = {
        package = "leetcode-nvim";
        cmd = "Leet";
        setupModule = "leetcode";
        setupOpts = {
          arg = "leetcode.nvim";
          lang = "python3";
        };
      };
  };
}
