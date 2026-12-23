# ToggleTerm floating terminal and terminal-mode mappings.
{ lib, ... }:
let inherit (lib.generators) mkLuaInline;
in {
  vim.terminal.toggleterm = {
    enable = true;
    setupOpts = {
      size = 20;
      open_mapping = "[[<c-\\>]]";
      hide_numbers = true;
      shade_terminals = true;
      start_in_insert = true;
      insert_mappings = true;
      terminal_mappings = true;
      persist_size = true;
      direction = "float";
      close_on_exit = true;
      shell = mkLuaInline "vim.o.shell";
      float_opts = { border = "curved"; winblend = 0; };
    };
  };
  vim.keymaps = [
    { mode = "n"; key = "<leader>tm"; action = ":ToggleTerm<CR>"; desc = "Toggle Terminal"; }
  ];
  vim.augroups = [{ name = "user_toggleterm_keymaps"; }];
  vim.autocmds = [{
    event = [ "TermOpen" ];
    pattern = [ "term://*" ];
    group = "user_toggleterm_keymaps";
    callback = mkLuaInline ''
      function()
        local opts = { buffer = 0 }
        vim.keymap.set("t", "<esc><esc>", [[<C-\><C-n>]], opts)
        vim.keymap.set("t", "<C-h>", [[<Cmd>wincmd h<CR>]], opts)
        vim.keymap.set("t", "<C-j>", [[<Cmd>wincmd j<CR>]], opts)
        vim.keymap.set("t", "<C-w>", [[<C-\><C-n><C-w>]], opts)
      end
    '';
  }];
}
