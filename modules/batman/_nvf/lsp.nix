# Native LSP configs and activation owned by this NVF module tree.
{ lib, pkgs, config, ... }:
let
  vp = pkgs.vimPlugins;
  nvimConfig = ./.;

  # Copilot is proprietary. Evaluate this package from a narrowly-scoped
  # package set so enabling this option does not require allowing all unfree
  # packages in the system package set.
  copilotPkgs = import pkgs.path {
    inherit (pkgs) system;
    config.allowUnfreePredicate = pkg:
      lib.getName pkg == "copilot-language-server";
  };
in
{
  options.ryan.nvim = {
    lspServers = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Language servers enabled by the NVF Neovim configuration.";
    };

    copilotLsp.enable = lib.mkEnableOption ''
      GitHub Copilot's language server for Sidekick Next Edit Suggestions.
      This enables the proprietary copilot-language-server package.
    '';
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

    extraPackages = lib.optionals config.ryan.nvim.copilotLsp.enable [
      copilotPkgs.copilot-language-server
    ];

    lazy.plugins = {
      "${vp.nvim-lspconfig.pname}" = {
        package = vp.nvim-lspconfig;
        event = "BufReadPre";
        after = ''
          vim.g.ryan_nvim_lsp_registry = true
          dofile("${./lua/configs/lsp/handlers.lua}")
          vim.lsp.enable({${lib.concatStringsSep ", " (map (s: "\""+s+"\"") (config.ryan.nvim.lspServers ++ lib.optional config.ryan.nvim.copilotLsp.enable "copilot"))}})
        '';
      };
    };
  };
}
