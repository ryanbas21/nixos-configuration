# Editor defaults and globals previously loaded from dotfiles.
{ ... }:
{
  vim.globals = {
    mapleader = " ";
    toggle_theme_icon = "   ";
    loaded_node_provider = 0;
    loaded_python3_provider = 0;
    loaded_perl_provider = 0;
    loaded_ruby_provider = 0;
  };

  vim.options = {
    laststatus = 3;
    showmode = false;
    clipboard = "unnamedplus";
    cursorline = true;
    cursorlineopt = "number";

    expandtab = true;
    shiftwidth = 2;
    smartindent = true;
    tabstop = 2;
    softtabstop = 2;

    swapfile = false;
    ignorecase = true;
    smartcase = true;
    mouse = "a";
    mousemoveevent = true;

    number = true;
    numberwidth = 2;
    ruler = false;
    relativenumber = true;

    signcolumn = "yes";
    splitbelow = true;
    splitright = true;
    timeoutlen = 400;
    undofile = true;
    updatetime = 250;
  };

  # These are append operations in the Lua config, rather than replacements.
  vim.luaConfigRC.editor-options = ''
    vim.opt.fillchars = { eob = " " }
    vim.opt.shortmess:append("sI")
    vim.opt.whichwrap:append("<>[]hl")
  '';
}
