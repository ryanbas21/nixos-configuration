# Agent deployment integration for batman.
#
# The selected rig owns the agent experience. This module deploys it on Linux
# and supplies machine-owned credentials / optional MCP configuration.
{ inputs, ... }:

{
  users.batman.home.base = { config, lib, pkgs, ... }:
    let
      system = pkgs.stdenv.hostPlatform.system;
      isLinux = pkgs.stdenv.hostPlatform.isLinux;

      # riglets currently exports the personal deployment for Linux only.
      # Keep the reference lazy and out of the Darwin Home Manager config.
      agentRig = if isLinux then inputs.riglets.rigs.${system}.ryan-agents else null;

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
      options.programs.piAgent.mcpServers = lib.mkOption {
        type = lib.types.attrsOf lib.types.anything;
        default = { };
        description = "Additional Pi MCP servers using Pi's mcp.json schema. Supply credentials through the secret manager/environment.";
      };

      config = {
        # Pi and its personal configuration are a Linux deployment choice.
        # Do not evaluate the riglets output on Intel macOS, where this
        # repository intentionally does not export the personal agent rig.
        home.sessionPath = lib.mkIf isLinux [
          "${agentRig.toolRoot}/bin"
        ];

        home.packages = lib.mkIf (isLinux && agentRig ? entrypoint) [
          agentRig.entrypoint
        ];

        home.file = lib.mkIf isLinux {
          ".pi/agent/settings.json".source =
            "${agentRig.configRoot}/.pi/agent/settings.json";
          ".pi/agent/model-router.json".source =
            "${agentRig.configRoot}/.pi/agent/model-router.json";
          ".pi/agent/fzf.json".source =
            "${agentRig.configRoot}/.pi/agent/fzf.json";
          ".pi/agent/skills" = {
            source = piSkills;
            recursive = true;
          };
          ".npmrc".source = "${agentRig.configRoot}/.npmrc";
          ".bunfig.toml".source = "${agentRig.configRoot}/.bunfig.toml";
          ".config/herdr/config.toml".source =
            "${agentRig.configRoot}/herdr/config.toml";

          # Pi's MCP adapter expects a top-level mcpServers object.
          # Empty by default; credentials remain outside the Nix store.
          ".pi/agent/mcp.json".text = builtins.toJSON {
            mcpServers = config.programs.piAgent.mcpServers;
          };
        };
      };
    };
}
