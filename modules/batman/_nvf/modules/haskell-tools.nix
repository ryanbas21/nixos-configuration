# Haskell Tools, snippet integration, and Haskell-buffer keybindings.
{ pkgs, lib, ... }:
let
  vp = pkgs.vimPlugins;
  inherit (lib.generators) mkLuaInline;
in
{
  vim.extraPlugins.haskell-snippets-nvim.package =
    vp.haskell-snippets-nvim.overrideAttrs (_: { dependencies = [ ]; doCheck = false; });

  vim.lazy.plugins."haskell-tools.nvim" = {
    package = vp.haskell-tools-nvim;
    lazy = false;
  };

  vim.augroups = [{ name = "user_haskell_keymaps"; }];
  vim.autocmds = [{
    event = [ "FileType" ];
    pattern = [ "haskell" ];
    group = "user_haskell_keymaps";
    callback = mkLuaInline ''
      function(ev)
        local opts = { buffer = ev.buf, silent = true }
        vim.keymap.set("n", "<leader>hh", function()
          require("haskell-tools").hoogle.hoogle_signature()
        end, vim.tbl_extend("force", opts, { desc = "Hoogle Signature" }))
        vim.keymap.set("n", "<leader>ea", function()
          require("haskell-tools").lsp.buf_eval_all()
        end, vim.tbl_extend("force", opts, { desc = "Haskell Evaluate code lens" }))
        vim.keymap.set("n", "<leader>rr", function()
          require("haskell-tools").repl.toggle()
        end, vim.tbl_extend("force", opts, { desc = "Haskell Toggle REPL" }))
        vim.keymap.set("n", "<leader>rf", function()
          require("haskell-tools").repl.toggle(vim.api.nvim_buf_get_name(ev.buf))
        end, vim.tbl_extend("force", opts, { desc = "Haskell REPL for file" }))
        vim.keymap.set("n", "<leader>rq", function()
          require("haskell-tools").repl.quit()
        end, vim.tbl_extend("force", opts, { desc = "Haskell Quit REPL" }))
      end
    '';
  }];
}
