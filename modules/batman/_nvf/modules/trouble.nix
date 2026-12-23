# Trouble diagnostics, symbols, and location-list views.
{ pkgs, ... }:
let vp = pkgs.vimPlugins;
in {
  vim.lazy.plugins."trouble.nvim" = {
    package = vp.trouble-nvim;
    cmd = "Trouble";
    setupModule = "trouble";
    setupOpts = { };
    keys = [
      { key = "<leader>xx"; mode = "n"; action = "<cmd>Trouble diagnostics toggle<cr>"; desc = "Diagnostics"; }
      { key = "<leader>xX"; mode = "n"; action = "<cmd>Trouble diagnostics toggle filter.buf=0<cr>"; desc = "Buffer Diagnostics"; }
      { key = "<leader>cs"; mode = "n"; action = "<cmd>Trouble symbols toggle focus=false<cr>"; desc = "Symbols"; }
      { key = "<leader>xL"; mode = "n"; action = "<cmd>Trouble loclist toggle<cr>"; desc = "Location List"; }
      { key = "<leader>qf"; mode = "n"; action = "<cmd>Trouble qflist toggle<cr>"; desc = "Quickfix List"; }
    ];
  };
}
