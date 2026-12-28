# Sidekick AI CLI integration and optional Copilot Next Edit Suggestions.
{ lib, pkgs, config, ... }:
let
  # Copilot is proprietary. Evaluate this package from a narrowly-scoped
  # package set so enabling this option does not require allowing all unfree
  # packages in the system package set.
  copilotPkgs = import pkgs.path {
    inherit (pkgs) system;
    config.allowUnfreePredicate = pkg:
      lib.getName pkg == "copilot-language-server";
  };
  # Nixpkgs adds copilot-language-server as a runtime dependency, which is
  # unfree. Sidekick's CLI integration does not need the Copilot LSP.
  sidekick = pkgs.vimPlugins.sidekick-nvim.overrideAttrs (_: {
    runtimeDeps = [ ];
  });
in
{
  options.ryan.nvim.copilotLsp.enable = lib.mkEnableOption ''
    GitHub Copilot's language server for Sidekick Next Edit Suggestions.
    This enables the proprietary copilot-language-server package.
  '';

  config.vim = {
    extraPackages = lib.optionals config.ryan.nvim.copilotLsp.enable [
      copilotPkgs.copilot-language-server
    ];

    extraPlugins.sidekick-nvim = {
      package = sidekick;
      setup = ''require("sidekick").setup({})'';
    };

    keymaps = [
      {
        mode = "n";
        key = "<leader>aa";
        action = ''function() require("sidekick.cli").toggle() end'';
        lua = true;
        desc = "Toggle Sidekick CLI";
      }
      {
        mode = "n";
        key = "<leader>as";
        action = ''function() require("sidekick.cli").select() end'';
        lua = true;
        desc = "Select Sidekick CLI";
      }
    ];
  };
}
