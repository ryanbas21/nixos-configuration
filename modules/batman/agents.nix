# Agent deployment integration for batman.
#
# The selected rig owns its tools, Pi entrypoint, preferences and skills.
# This module only deploys the personal agent rig on supported hosts and
# supplies machine-owned credentials / optional MCP configuration.
{ inputs, ... }:

{
  users.batman.home.base = { config, lib, pkgs, ... }:
    let
      system = pkgs.stdenv.hostPlatform.system;
      isLinux = pkgs.stdenv.hostPlatform.isLinux;
      agentRig = inputs.riglets.rigs.${system}.agents;
    in
    {
      options.programs.piAgent.mcpServers = lib.mkOption {
        type = lib.types.attrsOf lib.types.anything;
        default = { };
        description = "Additional Pi MCP servers using Pi's mcp.json schema. Supply credentials through the secret manager/environment.";
      };

      # Consume the composed rig as a unit. NixOS does not maintain a
      # second package list for Pi, Bun, RTK, Herdr, or their dependencies.
      # The upstream rigup Pi entrypoint injects RIG_MANIFEST/RIG_DOCS and
      # starts Pi with the composed rig's manifest in its system prompt.
      home.packages = lib.mkIf (isLinux && agentRig ? entrypoint) [
        agentRig.toolRoot
        agentRig.entrypoint
      ];

      # Materialize the personal rig's config at the conventional user
      # locations. The config itself is owned by pi-personal in riglets.
      home.file.".pi/agent/settings.json".source =
        "${agentRig.configRoot}/.pi/agent/settings.json";
      home.file.".pi/agent/model-router.json".source =
        "${agentRig.configRoot}/.pi/agent/model-router.json";
      home.file.".pi/agent/fzf.json".source =
        "${agentRig.configRoot}/.pi/agent/fzf.json";
      home.file.".pi/agent/skills" = {
        source = "${agentRig.configRoot}/.pi/agent/skills";
        recursive = true;
      };
      home.file.".npmrc".source = "${agentRig.configRoot}/.npmrc";
      home.file.".bunfig.toml".source = "${agentRig.configRoot}/.bunfig.toml";
      home.file.".config/herdr/config.toml".source =
        "${agentRig.configRoot}/herdr/config.toml";

      # Pi's MCP adapter expects a top-level mcpServers object.
      # Empty by default; credentials remain outside the Nix store.
      home.file.".pi/agent/mcp.json".text = builtins.toJSON {
        mcpServers = config.programs.piAgent.mcpServers;
      };
    };
}
