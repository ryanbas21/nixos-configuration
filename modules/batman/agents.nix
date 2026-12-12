# Agent deployment integration for batman.
#
# The selected rig owns its tools, Pi entrypoint, preferences and skills.
# This module only deploys the composed personal agent rig and supplies
# machine-owned credentials / optional MCP configuration.
{ inputs, ... }:

{
  users.batman.home.base = { config, lib, pkgs, ... }:
    let
      system = pkgs.stdenv.hostPlatform.system;
      isLinux = pkgs.stdenv.hostPlatform.isLinux;
      agentRig = inputs.riglets.rigs.${system}.ryan-agents;
      piSkills = pkgs.runCommandLocal "pi-global-skills" { } ''
        mkdir -p "$out"

        # Shared riglet docs (e.g. Obsidian) become native Pi skills.
        for skill in ${agentRig.docRoot}/*; do
          [ -d "$skill" ] || continue
          ln -sfn "$skill" "$out/$(basename "$skill")"
        done

        # Preserve personal skills from pi-personal; they take precedence
        # over a shared skill with the same directory name.
        for skill in ${agentRig.configRoot}/.pi/agent/skills/*; do
          [ -e "$skill" ] || continue
          ln -sfn "$skill" "$out/$(basename "$skill")"
        done
      '';
    in
    {
      # This is a Home Manager module. Once it declares options, its
      # configuration assignments must be nested under config.
      options.programs.piAgent.mcpServers = lib.mkOption {
        type = lib.types.attrsOf lib.types.anything;
        default = { };
        description = "Additional Pi MCP servers using Pi's mcp.json schema. Supply credentials through the secret manager/environment.";
      };

      config = {
        # Consume the composed rig as a unit. NixOS does not maintain a
        # second package list for Pi, Bun, RTK, Herdr, or their dependencies.
        # The upstream rigup Pi entrypoint injects RIG_MANIFEST/RIG_DOCS and
        # starts Pi with the composed rig's manifest in its system prompt.
        # Keep the rig's tools on PATH without adding the whole toolRoot
        # to home.packages, where its binaries can collide with host-owned
        # versions (git, gcc, etc.). The Pi entrypoint also prepends this
        # same toolRoot for PATH-poor launch contexts.
        home.sessionPath = lib.mkIf isLinux [
          "${agentRig.toolRoot}/bin"
        ];

        home.packages = lib.mkIf (isLinux && agentRig ? entrypoint) [
          agentRig.entrypoint
        ];

        # Materialize the personal rig's config at conventional user paths.
        home.file.".pi/agent/settings.json".source =
          "${agentRig.configRoot}/.pi/agent/settings.json";
        home.file.".pi/agent/model-router.json".source =
          "${agentRig.configRoot}/.pi/agent/model-router.json";
        home.file.".pi/agent/fzf.json".source =
          "${agentRig.configRoot}/.pi/agent/fzf.json";
        home.file.".pi/agent/skills" = {
          source = piSkills;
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
    };
}
