# Shared nvim-lint setup for filetypes without language-owned lint rules.
{ ... }:
{
  vim.diagnostics.nvim-lint = {
    enable = true;
    linters_by_ft = {
      sh = [ "bash" ];
      gitcommit = [ "gitlint" ];
    };
    lint_after_save = false;
  };
}
