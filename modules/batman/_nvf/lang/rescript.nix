# ReScript language server, syntax support, and formatter.
{ pkgs, ... }:
let
  vim-rescript = pkgs.vimUtils.buildVimPlugin {
    pname = "vim-rescript";
    version = "ed9e678";
    doCheck = false;
    src = pkgs.fetchFromGitHub {
      owner = "rescript-lang";
      repo = "vim-rescript";
      rev = "ed9e678862815609fe40abb23c66919c16455574";
      hash = "sha256-LCIcxsE4fJ2DnQN2inzoKsnoKfBF2ktr4Bt8hrT0gts=";
    };
  };
in
{
  ryan.nvim.lspServers = [ "rescript" ];
  vim.extraPackages = [ pkgs.rescript-language-server ];
  vim.extraPlugins.vim-rescript.package = vim-rescript;
  vim.formatter.conform-nvim.setupOpts.formatters_by_ft.rescript = [ "rescript-format" ];
}
