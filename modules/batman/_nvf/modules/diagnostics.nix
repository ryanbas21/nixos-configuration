# Cross-language nvim-lint setup.
{ ... }:
{
  vim.diagnostics.nvim-lint = {
    enable = true;
    linters_by_ft = {
      sh = [ "bash" ];
      gitcommit = [ "gitlint" ];
      yaml = [ "yamllint" ];
      python = [ "ruff" ];
      lua = [ "luacheck" ];
    };
    lint_after_save = false;
  };
}
