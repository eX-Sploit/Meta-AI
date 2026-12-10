# Meta

Meta helps you create and update agents, skills, hooks, plugins, and project
guidance for OpenAI Codex and GitHub Copilot. Describe what you want your
assistant to do. Meta chooses a customization that fits, writes the files in
your project, and reports what it checked.

Try asking for something you already do regularly.

> Use the `meta-build` skill to turn the release checklist in `docs/releasing.md`
> into a reusable skill for this project.

## Getting started

### GitHub Copilot CLI

From the project you want to customize, start Copilot with the local Meta
checkout mounted as a plugin. [Copilot CLI plugin guide](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-plugin-reference)

```sh
copilot --plugin-dir "/path/to/Meta-AI"
```

Ask for the `/meta-build` skill in chat, or use `/agent` to select
`meta-builder` directly. [Copilot CLI skills](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/add-skills) · [Copilot CLI custom agents](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/create-custom-agents-for-cli)

### OpenAI Codex

Copy Meta's package files into `plugins/meta/` in the project where you want
to use it. Include `plugin.json`, `.plugin/`, `skills/`, `com.github.copilot/`,
`com.openai/`, and `LICENSE`. Add the Meta entry to that project's
`.agents/plugins/marketplace.json`. Use this catalog if the project is
starting from scratch. [Codex local plugins](https://developers.openai.com/plugins/build/plugins#install-a-local-plugin-manually)

```json
{
  "name": "local-tools",
  "plugins": [
    {
      "name": "meta",
      "source": { "source": "local", "path": "./plugins/meta" },
      "policy": { "installation": "AVAILABLE", "authentication": "ON_INSTALL" }
    }
  ]
}
```

From that project, register the catalog, install Meta, and start a new
Codex session. In the desktop app, you can install it from the project's
marketplace in the Plugins Directory. [Codex CLI plugin commands](https://learn.chatgpt.com/docs/cli/reference#codex-plugin)

```sh
codex plugin marketplace add .
codex plugin add meta@local-tools
```

If you added Meta to an existing catalog, use its name in place of
`local-tools`. Select `meta-build` from the skill picker or ask for it by
name. To enable delegation to the named agent, copy the
[Codex role template](com.openai/agents/meta-builder.toml) into the project's
`.codex/agents/` directory before starting the session. [Codex skills](https://learn.chatgpt.com/docs/build-skills) · [Codex subagents](https://learn.chatgpt.com/docs/agent-configuration/subagents)

## What's included

| Skill | Use it to |
| --- | --- |
| [`meta-build`](skills/meta-build/SKILL.md) | Describe a need and have Meta choose and build the customization. |
| [`meta-agent`](skills/meta-agent/SKILL.md) | Design a focused custom agent with the right instructions and tools. |
| [`meta-skill`](skills/meta-skill/SKILL.md) | Turn a repeatable workflow into a skill with a `SKILL.md` entry point. |
| [`meta-hook`](skills/meta-hook/SKILL.md) | Configure a command to run at a supported agent lifecycle event. |
| [`meta-plugin`](skills/meta-plugin/SKILL.md) | Package customizations for installation and sharing. |

## License

Meta's original material is available under the [Apache License 2.0](LICENSE).
It allows commercial use, modification, and redistribution for individuals
and organizations of any size. When redistributing, include the license,
preserve applicable notices, and mark changes to modified files.
[Apache Software Foundation](https://www.apache.org/licenses/LICENSE-2.0)

The bundled [Agent Skills overview](skills/meta-skill/references/skills-spec.md)
is credited to the Agent Skills project and licensed under
[Creative Commons Attribution 4.0](https://creativecommons.org/licenses/by/4.0/).
