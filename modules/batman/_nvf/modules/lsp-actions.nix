# LSP actions that are shared across language servers.
{ ... }:
{
  vim.keymaps = [
    {
      mode = "x";
      key = "<leader>ca";
      action = "vim.lsp.buf.code_action";
      lua = true;
      desc = "LSP code action (selection)";
    }
    {
      mode = "n";
      key = "<leader>cl";
      action = "vim.lsp.code_lens.run";
      desc = "LSP Run Code Lens";
    }
  ];
}
