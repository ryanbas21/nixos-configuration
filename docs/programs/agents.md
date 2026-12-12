# AI agents

[← program notes](index.md) · module: `batman/agents.nix`

## Ownership

The **riglets** flake owns the agent experience:

- `pi` reuses rigup's Pi entrypoint, which exposes the composed rig's tools and documentation, sets `RIG_DOCS` and `RIG_MANIFEST`, and injects the rig manifest into Pi's system prompt.
- `pi-personal` owns personal Pi settings, extensions, model-router defaults, Herdr configuration, package-manager policy, supporting tools, and the existing personal skill library.
- `obsidian` provides the shared Obsidian skill.
- Language riglets provide their own toolchains, instructions, and language-specific integrations (including the Effect-aware TypeScript language-server wrapper).

Language rigs import the personal agent foundation, so selecting a language rig composes its tools and docs with Pi and your personal agent setup. NixOS does not maintain a parallel list of agent packages, language tools, extensions, or skills.

## Deployment responsibilities

`agents.nix` is a deployment adapter:

- Adds the composed `agents` rig's `toolRoot/bin` to `home.sessionPath` and installs its rigup Pi `entrypoint` on Linux. The entrypoint also prepends the tool root for launch contexts that do not source Home Manager session variables.
- Materializes the personal rig's config files at Pi, Bun/npm, and Herdr user paths.
- Supplies an empty-by-default `programs.piAgent.mcpServers` extension point.
- Leaves credentials and host-specific integration in the deployment layer.

For example:

```nix
programs.piAgent.mcpServers = {
  my-server = {
    command = "my-mcp-server";
    args = [ "--stdio" ];
  };
};
```

Pi's MCP adapter expects this serialized shape:

```json
{
  "mcpServers": {
    "my-server": {
      "command": "my-mcp-server",
      "args": ["--stdio"]
    }
  }
}
```

Keep credentials in the secret manager/environment rather than committing literal tokens. Riglets define provider/model preferences, never API secrets.

## Project activation

Select a language rig in the project's `rigup.toml`. For example, a TypeScript rig composes the Pi foundation, personal configuration, shared skills, TypeScript tools, and the Effect-aware TypeScript language-server wrapper. From the project root, launch the composed agent with `rigup run .#typescript` (or `rigup run .#haskell`). Use `rigup shell .#typescript` when you want the tool environment without launching Pi. The project's rigup Pi entrypoint supplies that project's manifest and docs to Pi.

The global NixOS deployment only installs the personal `agents` rig. It does not install every language toolchain or every language skill.

## Editing

- Change reusable tools, skills, extensions, and personal preferences in the riglets repository.
- Change credentials and genuinely host-specific integration here.
- Add MCP servers through `programs.piAgent.mcpServers`, with credentials supplied externally.
- Select project capabilities in each project's `rigup.toml`.
