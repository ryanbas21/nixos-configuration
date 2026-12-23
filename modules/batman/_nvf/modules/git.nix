# Git signs, conflict resolution, Neogit, Diffview, and their keybindings.
{ ... }:
{
  vim.git = {
    gitsigns.enable = true;
    git-conflict = {
      enable = true;
      mappings = {
        ours = "<leader>co";
        theirs = "<leader>ct";
        both = "<leader>cb";
        none = "<leader>c0";
        nextConflict = "]x";
        prevConflict = "[x";
      };
    };
    neogit = {
      enable = true;
      setupOpts.integrations.diffview = true;
    };
  };
  vim.utility.diffview-nvim = {
    enable = true;
    setupOpts.default_args.DiffviewOpen = [ ];
  };
  vim.keymaps = [
    { mode = "n"; key = "<leader>pr"; action = ":DiffviewOpen origin/main...HEAD --imply-local<CR>"; desc = "Review PR / branch"; }
    { mode = "n"; key = "<leader>gd"; action = ":DiffviewOpen<CR>"; desc = "Open Diffview"; }
    { mode = "n"; key = "<leader>gD"; action = ":DiffviewClose<CR>"; desc = "Close Diffview"; }
    { mode = "n"; key = "<leader>gs"; action = "function() require('neogit').open {} end"; lua = true; desc = "Open Neogit"; }
    { mode = "n"; key = "<leader>td"; action = "function() require('gitsigns').toggle_deleted {} end"; lua = true; desc = "Toggle deleted lines"; }
    { mode = "n"; key = "<leader>hD"; action = "function() require('gitsigns').diffthis '~' end"; lua = true; desc = "Diff against previous"; }
    { mode = "n"; key = "<leader>hs"; action = "function() require('gitsigns').stage_hunk() end"; lua = true; desc = "Stage hunk"; }
    { mode = "n"; key = "<leader>hr"; action = ''function() require('gitsigns').reset_hunk { vim.fn.line ".", vim.fn.line "v" } end''; lua = true; desc = "Reset hunk"; }
    { mode = "n"; key = "<leader>hS"; action = "function() require('gitsigns').stage_buffer {} end"; lua = true; desc = "Stage buffer"; }
    { mode = "n"; key = "<leader>hd"; action = "function() require('gitsigns').diffthis {} end"; lua = true; desc = "Diff buffer"; }
    { mode = "n"; key = "<leader>tb"; action = "function() require('gitsigns').toggle_current_line_blame {} end"; lua = true; desc = "Toggle line blame"; }
    { mode = "n"; key = "<leader>hb"; action = "function() require('gitsigns').blame_line { full = true } end"; lua = true; desc = "Blame line"; }
    { mode = "n"; key = "<leader>hP"; action = "function() require('gitsigns').preview_hunk {} end"; lua = true; desc = "Preview hunk"; }
    { mode = "n"; key = "<leader>hR"; action = "function() require('gitsigns').reset_buffer {} end"; lua = true; desc = "Reset buffer"; }
    { mode = "n"; key = "<leader>hu"; action = "function() require('gitsigns').undo_stage_hunk {} end"; lua = true; desc = "Undo stage hunk"; }
    { mode = "n"; key = "<leader>hn"; action = "function() require('gitsigns').next_hunk {} end"; lua = true; desc = "Next hunk"; }
    { mode = "n"; key = "<leader>hp"; action = "function() require('gitsigns').prev_hunk {} end"; lua = true; desc = "Previous hunk"; }
  ];
}
