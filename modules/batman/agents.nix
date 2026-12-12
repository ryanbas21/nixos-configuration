# Agent deployment integration for batman.
#
# The riglets flake owns the Pi runtime, personal preferences, extensions,
# and skills. This module only connects the composed personal agent rig to
# Home Manager and exposes deployment-owned secrets/MCP configuration.
{ inputs, ... }:

{
  users.batman.home.base = { config, lib, pkgs, ... }:
    let
      system = pkgs.stdenv.hostPlatform.system;
      agentRig = inputs.riglets.rigs.${system}.agents;
    in
    {
      options.programs.piAgent.mcpServers = lib.mkOption {
        type = lib.types.attrsOf lib.types.anything;
        default = { };
        description = "Additional Pi MCP server configuration using Pi's mcp.json schema. Supply credentials through the user's secret manager.";
      };

      # These are supporting agent utilities, not the Pi runtime itself.
      # Pi and its JavaScript runtime are provided by the selected riglet.
      home.packages = lib.mkIf pkgs.stdenv.hostPlatform.isLinux [
        inputs.llm-agents.packages.${system}.plannotator
        inputs.llm-agents.packages.${system}.plannotator-tui
        inputs.llm-agents.packages.${system}.herdr
      ];

      # Materialize the selected personal riglet's configuration at Pi's
      # user config location. NixOS does not define Pi preferences.
      home.file.".pi/agent/settings.json".source =
        "${agentRig.configRoot}/.pi/agent/settings.json";
      home.file.".pi/agent/model-router.json".source =
        "${agentRig.configRoot}/.pi/agent/model-router.json";

      # Personal fzf configuration remains sourced from the dotfiles repo
      # until it is folded into the personal Pi riglet.
      home.file.".pi/agent/fzf.json".source =
        "${inputs.ryan-nvim}/pi/.pi/agent/fzf.json";

      # MCP configuration is intentionally deployment-owned and empty by
      # default: users opt into their own servers and provide credentials
      # through their secret manager/environment.
      home.file.".pi/agent/mcp.json".text =
        builtins.toJSON config.programs.piAgent.mcpServers;

      # herdr is a supporting session utility; its config remains in the
      # dotfiles repo rather than being coupled to the generic Pi riglet.
      home.file.".config/herdr/config.toml".source =
        "${inputs.ryan-nvim}/herdr/.config/herdr/config.toml";
    };
}
