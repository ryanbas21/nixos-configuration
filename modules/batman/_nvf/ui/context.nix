# Editing context cues: enclosing scope, TODO comments, color previews and nested brackets.
{ ... }:
{
  vim.treesitter.context.enable = true;
  vim.notes.todo-comments = {
    enable = true;
    # The default <leader>tdq would delay the <leader>td gitsigns mapping.
    mappings.quickFix = "<leader>qt";
  };
  vim.ui.nvim-highlight-colors.enable = true;
  vim.visuals.rainbow-delimiters.enable = true;
}
