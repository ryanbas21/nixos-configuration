# Snacks.nvim utilities, dashboard, picker/explorer, and visual enhancements.
{ ... }:
{
  vim.utility.snacks-nvim = {
    enable = true;
    setupOpts = {
      bigfile.enabled = true;
      dashboard.enabled = true;
      explorer = { enabled = true; replace_netrw = true; };
      indent.enabled = true;
      input.enabled = true;
      picker.enabled = true;
      rename.enabled = false;
      notifier.enabled = false;
      quickfile.enabled = true;
      scope.enabled = true;
      scroll.enabled = true;
      statuscolumn.enabled = true;
      words.enabled = true;
      zen.enabled = false;
    };
  };
  vim.keymaps = [
    { mode = "n"; key = "<C-n>"; action = "function() Snacks.explorer.open() end"; lua = true; desc = "Explorer"; }
    { mode = "n"; key = "<leader>ff"; action = "function() Snacks.picker.files() end"; lua = true; desc = "Find files"; }
    { mode = "n"; key = "<leader><leader>"; action = "function() Snacks.picker.git_files() end"; lua = true; desc = "Git files"; }
    { mode = "n"; key = "<leader>fg"; action = "function() Snacks.picker.grep() end"; lua = true; desc = "Grep"; }
    { mode = "n"; key = "<leader>fb"; action = "function() Snacks.picker.buffers() end"; lua = true; desc = "Buffers"; }
    { mode = "n"; key = "<leader>;"; action = "function() Snacks.picker.lines() end"; lua = true; desc = "Buffer lines"; }
    { mode = "n"; key = "<leader>fh"; action = "function() Snacks.picker.help() end"; lua = true; desc = "Help"; }
    { mode = "n"; key = "<leader>fr"; action = "function() Snacks.picker.recent() end"; lua = true; desc = "Recent files"; }
    { mode = "n"; key = "<leader>fc"; action = "function() Snacks.picker.git_log() end"; lua = true; desc = "Git commits"; }
    { mode = "n"; key = "<leader>th"; action = "function() Snacks.picker.colorschemes() end"; lua = true; desc = "Colorschemes"; }
  ];
}
