# Noice command UI and notification routing.
{ ... }:
{
  vim.ui.noice = {
    enable = true;
    setupOpts = {
      lsp.override = {
        "vim.lsp.util.convert_input_to_markdown_lines" = true;
        "vim.lsp.util.stylize_markdown" = true;
        "cmp.entry.get_documentation" = true;
      };
      presets = {
        bottom_search = true;
        command_palette = true;
        long_message_to_split = true;
        inc_rename = true;
        lsp_doc_border = true;
      };
    };
  };
  vim.notify.nvim-notify.enable = true;
}
