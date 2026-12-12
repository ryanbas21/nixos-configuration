# AI agents

[← program notes](index.md) · module: `batman/agents.nix`

## Ownership

The **riglets** flake owns the agent experience:

- `pi` provides the Pi executable and Bun runtime.
- `pi-personal` provides personal Pi settings and model-router defaults.
- `obsidian` provides the shared Obsidian skill.
- Language rigs provide their own toolchains and language skills when selected by a project.

The `agents` rig composes the shared Pi runtime, personal preferences, and shared skills. Each language rig composes the reusable Pi runtime, your personal Pi configuration/utilities, shared skills, and only that language's capabilities.

NixOS does not install Pi or Bun, define Pi preferences, or aggregate every language skill globally. Use the project's rigup shell (or the composed `agents` rig) to put Pi and its runtime on PATH.

## Deployment responsibilities

`agents.nix` is intentionally a thin adapter:

- Materializes `agents.configRoot` into the user's config locations (Pi settings, fzf, Bun/npm policy, and herdr config).
- Supplies an empty-by-default `programs.piAgent.mcpServers` option for deployment-specific MCP servers.
- Keeps only the deployment-owned MCP extension point and credential/host integration.

For example:

```nix
programs.piAgent.mcpServers = {
  my-server = {
    command = "my-mcp-server";
    args = [ "--stdio" ];
  };
};
```

Keep credentials in the secret manager/environment rather than committing literal tokens. Pi API credentials are supplied independently of riglet configuration; a riglet defines provider/model preferences, never secrets.

## Personal preferences

Change Pi settings, model-router defaults, fzf preferences, package-manager policy, and herdr preferences in `riglets/pi-personal/config/`, not in this repository. The riglet can be composed into your personal `agents` rig without forcing those preferences on other users or projects.

## Editing

- Change reusable tools, skills, and personal agent preferences in the riglets repository.
- Change credentials and host-specific integration here.
- Select language riglets in each project's `rigup.toml`; do not add every language's tools or skills to the host.
