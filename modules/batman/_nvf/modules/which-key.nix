# Which-key discovery and its local keymap.
{ ... }:
{
  vim.binds.whichKey = { enable = true; setupOpts = { }; };
  vim.keymaps = [{
    mode = "n";
    key = "<leader>?";
    action = "function() require('which-key').show { global = false } end";
    lua = true;
    desc = "Buffer Local Keymaps";
  }];
}
