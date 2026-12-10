# GitHub Copilot Custom Agents

Create GitHub Copilot custom agents as `.agent.md` profiles with YAML
frontmatter and a Markdown body.

## When to Use

- Create or update a specialized agent for a repository or plugin.
- Convert an existing role into a Copilot profile with focused instructions.
- Define a named helper intended for delegation in the target Copilot client.

## Agent Shape

| Scope | Location |
| --- | --- |
| Repository | `.github/agents/<agent-id>.agent.md` |
| Personal Copilot CLI | `~/.copilot/agents/<agent-id>.agent.md` |
| Agent Plugins 1.0 package | `com.github.copilot/agents/<agent-id>.agent.md` |

For a profile directly inside an `agents/` directory, Copilot CLI derives the
ID from the filename without `.agent.md`. Use a lowercase, hyphenated ID.
Follow the [plugin package layout](../../../meta-plugin/references/package-layout.md)
when bundling a profile. [Copilot CLI custom agents](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/create-custom-agents-for-cli) · [Copilot CLI plugin reference](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-plugin-reference#components)

Use the [Copilot agent template](../../templates/github/example.agent.md) when
scaffolding a profile. Give it a non-empty `description` that explains the
role and when to use it. `name` is an optional display name. Write the role's
instructions in the Markdown body. [Custom agent configuration](https://docs.github.com/en/copilot/reference/custom-agents-configuration#yaml-frontmatter-properties)

```markdown
---
name: documentation-reviewer
description: Reviews repository documentation for broken links and outdated setup instructions.
tools: [read, search]
---

You review repository documentation. Check links and setup instructions
against the files they refer to. Report findings with file paths and suggested
corrections. Return findings for the author to apply.
```

## Guidance

- Define the role, responsibilities, and expected output. Put reusable
  procedures in skills and durable project rules in the applicable `AGENTS.md`.
- List the tools needed for the role using aliases supported by the target
  client, such as `read`, `search`, `edit`, or `execute`. Check the effective
  tool set in that client. [Copilot tool aliases](https://docs.github.com/en/copilot/reference/custom-agents-configuration#tool-aliases)
- Let the client select its default model unless the role needs a specific one.
- Use `user-invocable: false` for a helper that should stay out of the picker.
  Keep `disable-model-invocation` unset or `false` when the model should be able
  to delegate to it. Use the selected client's supported fields for features
  such as handoffs and tool selection. [VS Code custom agent file reference](https://code.visualstudio.com/docs/agents/reference/custom-agent-file-reference)

## Behavioral Validation

1. Parse the YAML frontmatter. Check that the profile has a non-empty description
   and a focused Markdown body.
1. Check discovery in the target client. For a user-selectable CLI profile, use
   `/agent`. For a packaged profile, launch Copilot with
   `copilot --plugin-dir <plugin-root>` before checking discovery.
1. When testing behavior, try one request within the role and one outside its
   scope. Check the actual tool use, the response, and any file changes.
1. For a helper intended for delegation, verify that the parent selects the
   named profile and that its result contains the requested evidence and any
   blockers. Report any checks that remain unverified.
