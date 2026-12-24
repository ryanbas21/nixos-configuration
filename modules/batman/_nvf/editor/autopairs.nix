# Automatic pairing, surround editing, and dot-repeat support.
{ ... }:
{
  vim.autopairs.nvim-autopairs = {
    enable = true;
    setupOpts.check_ts = true;
  };
  vim.utility.surround.enable = true;

  vim.lazy.plugins."vim-repeat" = {
    package = "vim-repeat";
    event = "BufEnter";
  };
}
