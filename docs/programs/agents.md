# AI agents

[← program notes](index.md) · module: `batman/agents.nix`

## Ownership

The **riglets** flake owns the agent experience:

- `pi` reuses rigup's Pi entrypoint, which exposes the composed rig's tools and documentation, sets `RIG_DOCS` and `RIG_MANIFEST`, and injects the rig manifest into Pi's system prompt.
- `pi-personal` owns personal Pi settings, extensions, Herdr configuration, package-manager policy, supporting tools, and the existing personal skill library. Its model-router file comes from the separately overridable `model-router` flake input.
- `obsidian` provides the shared Obsidian skill.
- Language riglets provide their own toolchains, instructions, and language-specific integrations (including the Effect-aware TypeScript language-server wrapper).

Language riglets are agent-neutral. Selecting Haskell or TypeScript does not select Pi, personal settings, or Obsidian. A project opts into those independently in its own `rigup.toml`. This machine intentionally selects the `ryan-agents` convenience rig because it is the personal deployment.

## Deployment responsibilities

`agents.nix` is a deployment adapter:

- Adds the explicitly selected `ryan-agents` rig's `toolRoot/bin` to `home.sessionPath` and installs its rigup Pi `entrypoint` on Linux. The entrypoint also prepends the tool root for launch contexts that do not source Home Manager session variables.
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

## Model router

The NixOS flake provides its own `model-router` input from `config/model-router/model-router.json` and wires Riglets' input to it with `inputs.model-router.follows = "model-router"`. The file is therefore owned and edited in this repository, while Riglets supplies a default for consumers that do not override it.

Edit `config/model-router/model-router.json` to change models, thinking levels, or routing policy. After editing, refresh the local flake input lock with:

```sh
nix flake lock --update-input model-router
```

No Riglets source change is needed for model updates. The deployed Pi config is materialized from the selected input during the Nix build.

## Project activation

Select the exact capabilities a project needs in its `rigup.toml`. For example, `my-riglets = ["typescript"]` gives the project TypeScript tools only. Add `"pi"` to opt into the shared Pi harness; add `"pi-personal"` only if the project owner wants this personal setup; add `"obsidian"` only if the Obsidian workflow is useful. A project can choose another harness or no agent at all.

The global NixOS deployment intentionally installs the personal `ryan-agents` rig. This is a machine-level choice and is not inherited by project language rigs. It does not install every language toolchain or every language skill.

## Editing

- Change reusable tools, skills, and extensions in the Riglets repository.
- Change model selection and routing in `config/model-router/model-router.json` here; update the `model-router` flake lock input after edits.
- Change credentials and genuinely host-specific integration here.
- Add MCP servers through `programs.piAgent.mcpServers`, with credentials supplied externally.
- Select project capabilities in each project's `rigup.toml`.
