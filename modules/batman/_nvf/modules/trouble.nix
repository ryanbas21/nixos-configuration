# Trouble diagnostics, symbols, and location-list keymaps.
{ ... }:
{
  vim.keymaps = [
    { mode = "n"; key = "<leader>xx"; action = ":Trouble diagnostics toggle<CR>"; desc = "Diagnostics"; }
    { mode = "n"; key = "<leader>xX"; action = ":Trouble diagnostics toggle filter.buf=0<CR>"; desc = "Buffer Diagnostics"; }
    { mode = "n"; key = "<leader>cs"; action = ":Trouble symbols toggle focus=false<CR>"; desc = "Symbols"; }
    { mode = "n"; key = "<leader>xL"; action = ":Trouble loclist toggle<CR>"; desc = "Location List"; }
    { mode = "n"; key = "<leader>qf"; action = ":Trouble qflist toggle<CR>"; desc = "Quickfix List"; }
  ];
}
