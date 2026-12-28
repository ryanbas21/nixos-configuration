# Native LSP configs and activation owned by this NVF module tree.
{ lib, pkgs, config, ... }:
let
  vp = pkgs.vimPlugins;
  nvimConfig = ./.;
in
{
  options.ryan.nvim.lspServers = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = "Language servers enabled by the NVF Neovim configuration.";
  };

  config.vim = {
    # The module directory contains lsp/*.lua and lua/configs/*.lua. Neovim
    # discovers native server configs from runtimepath and resolves Lua modules
    # from the same root.
    additionalRuntimePaths = [
      {
        path = nvimConfig;
        position = "prepend";
      }
    ];

    lazy.plugins = {
      "${vp.nvim-lspconfig.pname}" = {
        package = vp.nvim-lspconfig;
        event = "BufReadPre";
        after = ''
          vim.g.ryan_nvim_lsp_registry = true
          dofile("${./lua/configs/lsp/handlers.lua}")
          vim.lsp.enable({${lib.concatStringsSep ", " (map (s: "\"" + s + "\"") (config.ryan.nvim.lspServers ++ lib.optional config.ryan.nvim.copilotLsp.enable "copilot"))}})
        '';
      };
    };
  };
}
