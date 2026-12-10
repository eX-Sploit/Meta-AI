# Codex and Copilot package layout

Use this layout at the selected package root. Manifest paths resolve from
that root.

```text
<plugin-root>/
├── plugin.json
├── .plugin/plugin.json
├── skills/<skill-id>/SKILL.md
├── mcp.json
├── com.github.copilot/
│   ├── agents/<agent-id>.agent.md
│   └── hooks/hooks.json
├── com.openai/agents/<agent-id>.toml
└── hooks/hooks.json
```

Include the component files and directories the plugin uses. Keep bundled
references, scripts, and assets beside their skill. Use the same workflow skill
from both agents when both hosts need a role for it.

## Portable manifest

Write `plugin.json` at the package root. Use the package ID in the manifest
and any catalog entries. Agent Plugins 1.0 discovers portable skills and
MCP servers at fixed locations. OpenAI display metadata and OpenAI-specific
overrides belong in `extensions.com.openai`. Use the author and interface
fields when the target project or caller supplies their values.
[Agent Plugins specification](https://agent-plugins.org/specification) ·
[OpenAI packaging guide](https://developers.openai.com/plugins/build/plugins)

```json
{
  "$schema": "https://agent-plugins.org/schemas/1.0.0/plugin.schema.json",
  "name": "example-plugin",
  "version": "1.0.0",
  "description": "Build release notes from verified changes.",
  "author": {
    "name": "Example Author"
  },
  "extensions": {
    "com.openai": {
      "interface": {
        "displayName": "Example Plugin",
        "shortDescription": "Build release notes from verified changes.",
        "category": "Developer Tools"
      }
    }
  }
}
```

## Copilot compatibility manifest

Write `.plugin/plugin.json` with the same identity, version, and description.
Keep `skills`, `agents`, and `hooks` only for components present in the package.
Modern Copilot uses the portable manifest and the
`com.github.copilot` component paths. Legacy Copilot uses this compatibility
manifest. Test legacy MCP support separately when the request includes it.
[Copilot CLI plugin reference](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-plugin-reference)

```json
{
  "name": "example-plugin",
  "version": "1.0.0",
  "description": "Build release notes from verified changes.",
  "skills": "./skills/",
  "agents": "./com.github.copilot/agents/",
  "hooks": "./com.github.copilot/hooks/hooks.json"
}
```

## Host-specific components

- **Agents.** Use `.agent.md` under `com.github.copilot/agents/` and standalone
  TOML under `com.openai/agents/`. Copilot discovers its agents from the package.
  To enable a Codex role template, the user copies it to their project's
  `.codex/agents/` or personal `~/.codex/agents/` and starts a new session.
  [Copilot CLI plugin reference](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-plugin-reference) ·
  [Codex subagents](https://learn.chatgpt.com/docs/agent-configuration/subagents)
- **Hooks.** Use each host's event and command schema. Start with the paths in
  the layout above and verify discovery on the target release. If the target
  Codex release needs its compatibility manifest for hook discovery, use
  `.codex-plugin/plugin.json` with a `hooks` path such as `./hooks/hooks.json`.
  For a dual-host package using this layout, keep the Copilot
  `.plugin/plugin.json` as well. Verify which manifest each client selects
  and recheck skill and MCP discovery with that layout. Use the compatibility
  manifests alone if the portable manifest takes precedence on the affected
  release.
  [OpenAI packaging guide](https://developers.openai.com/plugins/build/plugins) ·
  [Codex compatibility issue](https://github.com/openai/codex/issues/47925)
- **MCP servers.** Use root `mcp.json` and the matching
  `https://agent-plugins.org/schemas/1.0.0/mcp.schema.json` schema for a portable
  plugin. Use the requested endpoints or bundled executables. Resolve bundled
  resources through `PLUGIN_ROOT` where supported and keep credentials in the
  host's secret configuration. Use `PLUGIN_DATA` for writable plugin files
  and `$PLUGIN_DATA/logs/` for diagnostics where the host supplies it. For
  standalone scripts, follow the target project's per-user log convention.
  [Agent Plugins MCP specification](https://agent-plugins.org/specification#72-mcp-servers)

## Local use

For Copilot CLI, mount the package with `copilot --plugin-dir <plugin-root>`.
For a standalone package on Codex CLI, use a local development marketplace
that references a copy of the package when the client requires a catalog.
Keep the test catalog in a separate directory and use the package ID with
that catalog's name. [Copilot CLI plugin reference](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-plugin-reference) ·
[OpenAI packaging guide](https://developers.openai.com/plugins/build/plugins)

