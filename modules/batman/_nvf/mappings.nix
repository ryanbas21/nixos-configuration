# User keymaps previously loaded from dotfiles.
{ ... }:
{
  vim.keymaps = [
    { mode = "n"; key = "<C-h>"; action = "<C-w>h"; desc = "Switch window left"; }
    { mode = "n"; key = "<C-l>"; action = "<C-w>l"; desc = "Switch window right"; }
    { mode = "n"; key = "<C-j>"; action = "<C-w>j"; desc = "Switch window down"; }
    { mode = "n"; key = "<C-k>"; action = "<C-w>k"; desc = "Switch window up"; }

    { mode = "n"; key = "<C-s>"; action = "<cmd>w<CR>"; desc = "Save file"; }
    { mode = "n"; key = "<C-c>"; action = "<cmd>%y+<CR>"; desc = "Copy whole buffer"; }

    { mode = "n"; key = "<leader>st"; action = "<cmd>TwoslashQueriesInspect<CR>"; silent = true; desc = "Twoslash queries inspect"; }
    { mode = "n"; key = "<leader>,"; action = "<cmd>nohl<CR>"; desc = "Clear search highlights"; }
    { mode = "i"; key = "jk"; action = "<Esc>"; desc = "Exit insert mode"; }
    { mode = "n"; key = ",,"; action = "<C-6>"; desc = "Jump to alternate buffer"; }

    {
      mode = "n";
      key = "<leader>ef";
      action = ''
        function()
          local file = vim.fn.expand("%:p")
          vim.cmd("silent !eslint_d --fix " .. vim.fn.shellescape(file))
          vim.cmd("edit")
        end
      '';
      lua = true;
      desc = "ESLint fix current file";
    }
    {
      mode = "n";
      key = "<leader>qf";
      action = ''function() vim.lsp.buf.code_action({ context = { only = { "quickfix" } } }) end'';
      lua = true;
      desc = "LSP quick fix";
    }
    {
      mode = "n";
      key = "<leader>lf";
      action = ''function() vim.lsp.buf.code_action({ context = { only = { "source.fixAll" } } }) end'';
      lua = true;
      desc = "LSP fix all";
    }
  ];
}
