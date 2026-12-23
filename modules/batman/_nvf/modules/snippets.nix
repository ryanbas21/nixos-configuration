# LuaSnip and the shared SnipMate/VS Code snippet collections.
{ ... }:
{
  vim.snippets.luasnip = {
    enable = true;
    providers = [ "friendly-snippets" ];
    loaders = ''
      require('luasnip.loaders.from_snipmate').lazy_load()
      require('luasnip.loaders.from_vscode').lazy_load()
    '';
  };
  vim.keymaps = [
    { mode = [ "i" "s" ]; key = "<C-j>"; action = "function() require('luasnip').jump(1) end"; lua = true; desc = "Next snippet field"; }
    { mode = [ "i" "s" ]; key = "<C-l>"; action = "function() require('luasnip').jump(-1) end"; lua = true; desc = "Previous snippet field"; }
    {
      mode = [ "i" "s" ]; key = "<C-e>"; lua = true; desc = "Cycle snippet choice";
      action = ''function()
        local ls = require "luasnip"
        if ls.choice_active() then ls.change_choice(1) end
      end'';
    }
  ];
}
