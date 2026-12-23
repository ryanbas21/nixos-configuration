# nvim-lint linters that complement rather than duplicate LSP diagnostics.
{ ... }:
{
  vim.diagnostics.nvim-lint = {
    enable = true;
    linters_by_ft = {
      haskell = [ "hlint" ];
      sh = [ "bash" ];
      gitcommit = [ "gitlint" ];
      yaml = [ "yamllint" ];
      python = [ "ruff" ];
      lua = [ "luacheck" ];
    };
    lint_after_save = false;
  };
}
