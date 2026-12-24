# Native LSP registry and activation.
{ lib, pkgs, ryan-nvim, config, ... }:
let
  vp = pkgs.vimPlugins;
  nvimCfg = "${ryan-nvim}/nvim/.config/nvim";
in
{
  options.ryan.nvim.lspServers = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = "Language servers enabled by the NVF Neovim configuration.";
  };

  config.vim.lazy.plugins = {
    "${vp.nvim-lspconfig.pname}" = {
      package = vp.nvim-lspconfig;
      event = "BufReadPre";
      after = ''
        dofile("${nvimCfg + "/lua/configs/lsp/handlers.lua"}")
        vim.lsp.enable({${lib.concatStringsSep ", " (map (s: "\"" + s + "\"") config.ryan.nvim.lspServers)}})
      '';
    };
  };
}
