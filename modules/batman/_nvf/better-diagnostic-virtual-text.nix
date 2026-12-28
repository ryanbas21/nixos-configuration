# better-diagnostic-virtual-text setup and diagnostic rendering configuration.
{ pkgs, ... }:
{
  vim.extraPlugins.better-diagnostic-virtual-text = {
    package = pkgs.vimPlugins.better-diagnostic-virtual-text;
    setup = ''require("better-diagnostic-virtual-text").setup({})'';
  };

  vim.luaConfigRC.better-diagnostic-virtual-text = ''
    -- Let better-diagnostic-virtual-text own inline diagnostic rendering.
    vim.diagnostic.config({ virtual_text = false })
  '';
}
