# Automatic pairing and surround editing.
{ ... }:
{
  vim.autopairs.nvim-autopairs = {
    enable = true;
    setupOpts.check_ts = true;
  };
  vim.utility.surround.enable = true;
}
