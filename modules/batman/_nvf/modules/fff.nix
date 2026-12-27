# fff.nvim file finder and live grep. Snacks keeps the other pickers.
{ pkgs, ... }:
{
  vim.extraPlugins.fff-nvim = {
    package = pkgs.vimPlugins.fff-nvim;
    setup = "require('fff').setup {}";
  };

  vim.keymaps = [
    {
      mode = "n";
      key = "<leader>ff";
      action = "function() require('fff').find_files() end";
      lua = true;
      desc = "Find files";
    }
    {
      mode = "n";
      key = "<leader>fg";
      action = "function() require('fff').live_grep() end";
      lua = true;
      desc = "Grep";
    }
    {
      mode = "n";
      key = "<leader><leader>";
      action = "function() require('fff').find_in_git_root() end";
      lua = true;
      desc = "Git files";
    }
  ];
}
