# Repeat plugin support for dot-repeat mappings.
{ ... }:
{
  vim.lazy.plugins."vim-repeat" = {
    package = "vim-repeat";
    event = "BufEnter";
  };
}
