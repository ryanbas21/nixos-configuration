# AI agents

[← program notes](index.md) · module: `batman/agents.nix`

## The tool bundle

The shared Pi harness and Bun runtime come from the **riglets** flake input.
The remaining agent utilities come from **llm-agents** (github:numtide/llm-agents.nix,
own nixpkgs pin — which is why its tools substitute from `cache.numtide.com`,
see [nix caches](nix-caches.md)):

| Tool | What it is |
|---|---|
| **pi** | the coding-agent harness this config centers on |
| openskills | skill/package discovery for pi |
| plannotator | planning tool |
| herdr | session herd manager |
| rtk | runtime toolkit |

Plus `pkgs.bun` — pi's `npmCommand` is set to `bun`, so extension/package
installs run through bun, not npm.

All Linux-only (`mkIf isLinux`): llm-agents exports no x86_64-darwin
packages. Assigned to `home.base`, so the laptop gets the bundle too.

## What lands where

`agents.nix` writes pi's config files into `~/.pi/agent/`:

- **`settings.json`** (declarative, from `piSettings`): theme
  `catppuccin-mocha`, `defaultProvider = "zai-coding-plan"`,
  `defaultModel = "router/auto"` (sessions start on the model
  router's logical provider — see below), `defaultThinkingLevel =
  "high"`, `hideThinkingBlock`, telemetry off,
  and the extension package list — pi-resource-center, context-mode,
  pi-studio, pi-subagents, pi-mcp-adapter, obsidian-notes,
  pi-ralph-wiggum (from a git source), the model router, and more. Treat
  this list as the source of truth; pi's own runtime additions land
  outside it (and home-manager's `backupFileExtension` deals with drift
  on re-activation).
- **`model-router.json`**: budget-capped automatic model selection —
  `maxSessionBudget = 1.0`, active from session start via
  `settings.json`'s `defaultModel = "router/auto"` (the earlier
  `enableOnNewSession` key was dead config: pi-model-router 0.4.4
  never reads it), with zai GLM tiers:
  `glm-5.3`+high thinking for `high`, `glm-5.2`+medium for `medium`,
  `glm-5.0`+medium for `low`.
- **`fzf.json`**: sourced from the dotfiles repo (`ryan-nvim`).
- **`skills/`**: composed from the shared `agents` rig, the language rigs,
  and the personal skills in `ryan-nvim`.
- **`mcp.json`**: user-extensible through the `programs.piAgent.mcpServers`
  Home Manager option. It defaults to an empty attrset; no MCP servers are
  imposed by the shared rig.

For example, add a server in the `users.batman.home.base` Home Manager
configuration:

```nix
programs.piAgent.mcpServers = {
  my-server = {
    command = "${pkgs.my-mcp-server}/bin/my-mcp-server";
    args = [ "--stdio" ];
    env = {
      API_TOKEN = "${API_TOKEN}";
    };
  };
};
```

Keep credentials in the secret manager/environment rather than committing
literal tokens. Pi's MCP configuration is kept in the deployment layer: rigup
currently does not generate Pi MCP configuration, so riglets remain free
of harness-specific MCP assumptions.

## The ZAI key flow

pi's default provider (`zai-coding-plan`) authenticates with
`ZAI_API_KEY`. The chain:

1. `secrets/zai-api-key.age` — encrypted in the repo, desktop-only
   (`home.pc`, declared in `agenix.nix`);
2. activation decrypts it to `/run/user/1000/agenix/zai-api-key`
   (tmpfs);
3. fish's `interactiveShellInit` exports `ZAI_API_KEY` from that path —
   **guarded by `test -r`** so the standalone machines (no secrets) just
   skip it instead of erroring on every shell.

Net effect: on the desktop the key is available to any interactive
process; on the laptop/Mac pi runs without it (only local/offline
flows).

## Release-age cooldown (npm and bun)

`~/.npmrc` sets `min-release-age=7` and `~/.bunfig.toml` sets
`minimumReleaseAge = 604800` (seconds — bun's unit): both refuse
package versions published inside the last 7 days, the
supply-chain blast-radius window behind Pareto Security's "Package
managers delay new releases" check. Side effect: installing a
brand-new release errors (npm ETARGET / bun "no matching version")
— pi runtime-extension installs included; exempt a genuinely
can't-wait name via `min-release-age-exclude` (npm) /
`minimumReleaseAgeExcludes` (bun).

## Editing

Everything above is plain Nix data → change and rebuild; there is no
runtime-only state to preserve except pi's own installed packages.
The provider/auth model means a new machine is one `fish` spawn away
from working (after the [bootstrap](../bootstrap.md) key restore).
