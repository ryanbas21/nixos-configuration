# Shared plugin libraries and tools used across multiple feature modules.
{ pkgs, ... }:
let
  vp = pkgs.vimPlugins;

  # nixpkgs builds the gitlint-core subproject, whose Python distribution
  # metadata is named "gitlint-core" even though the package attribute and
  # executable are called gitlint. Match the metadata check to that name.
  gitlintPackage = pkgs.gitlint.overridePythonAttrs (_: {
    pname = "gitlint-core";
  });
in
{
  vim.extraPlugins = {
    nui-nvim.package = vp.nui-nvim;
    nvim-nio.package = vp.nvim-nio;
    promise-async.package = vp.promise-async;
  };

  vim.extraPackages = with pkgs; [
    # Shared web formatters.
    prettierd
    biome

    # Tools used by hand-written mappings or non-language-specific workflows.
    eslint_d
    gitlintPackage
    actionlint
    git
    mermaid-rs-renderer
  ];

}
