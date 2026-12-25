# Native LSP registry and activation.
# nvim-lspconfig remains a source of fallback server configs while local
# native lsp/*.lua definitions are migrated; the registry owns activation.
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

  config.vim = {
    additionalRuntimePaths = [
      {
        path = nvimCfg;
        position = "prepend";
      }
    ];

    lazy.plugins = {
      "${vp.nvim-lspconfig.pname}" = {
        package = vp.nvim-lspconfig;
        event = "BufReadPre";
        after = ''
          vim.g.ryan_nvim_lsp_registry = true
          dofile("${nvimCfg + "/lua/configs/lsp/handlers.lua"}")
          vim.lsp.enable({${lib.concatStringsSep ", " (map (s: "\""+s+"\"") config.ryan.nvim.lspServers)}})
        '';
      };
    };
  };
}
