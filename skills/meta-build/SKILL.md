---
name: meta-build
description: >-
  Identify a requirement, choose a suitable agent customization, and create or
  update it with the meta-builder agent. Use when a user describes recurring
  friction, a desired behavior, or a policy and wants it turned into a skill,
  agent, hook, project instruction, or plugin.
---

# Build an Agent Customization

## Invoke Meta Builder

If you are running as `meta-builder`, follow the authoring workflow below.

From the parent session, use the host's named-agent delegation tool to launch
one `meta-builder` agent. Pass the requested behavior, target workspace,
relevant files or examples, and constraints. Ask it to follow the authoring
workflow directly and validate the result when the user asks for a build.

- Codex loads the [bundled role](../../com.openai/agents/meta-builder.toml)
  after it is registered in `.codex/agents/` or `~/.codex/agents/` and a new
  session starts.
- GitHub Copilot discovers the [bundled agent](../../com.github.copilot/agents/meta-builder.agent.md)
  when the Meta plugin is loaded.

If the named agent cannot be started, state the blocker. When the user
specifically requests delegation, report the applicable setup. For other
customization requests, continue directly with the authoring workflow below.

When delegation succeeds, wait for the result. Relay any blocking question
and send the user's answer back to the same agent when follow-up is supported.
Report the chosen customization, paths created or updated, and validation results.

## Authoring workflow

### Identify the requirement

Use the request, examples, and relevant repository evidence to state the
requirement in one sentence. Capture when the behavior should apply, who needs
it, and what would show it works. Inspect applicable repository guidance and
nearby customizations before choosing a destination or creating files. Ask a
focused question if missing information would materially change the behavior
or scope. Use a stated assumption for routine, reversible choices.

### Choose the smallest suitable customization

| Requirement | Use | Authoring guide |
| --- | --- | --- |
| Repeatable procedure with task-specific instructions or supporting assets | Skill | [meta-skill](../meta-skill/SKILL.md) |
| Distinct role with a focused responsibility or tool access | Custom agent | [meta-agent](../meta-agent/SKILL.md) |
| Deterministic action tied to a supported agent lifecycle event | Hook | [meta-hook](../meta-hook/SKILL.md) |
| Rule or project knowledge that should apply whenever an agent works in scope | Repository instructions | Edit the nearest applicable `AGENTS.md` and follow local guidance. |
| Bundle of customizations or integrations that users need to install or distribute together | Plugin | [meta-plugin](../meta-plugin/SKILL.md) |

Honor explicit choices about artifact type, host, and destination. Use an
existing customization when it already meets the requirement. Extend it when
the new behavior fits its purpose and the requested scope. Combine types only
when each serves a distinct part of the requirement, such as a specialist agent
that loads a reusable review skill. For a one-off request with no reusable
behavior, explain how the task can be handled directly.

### Build and verify

1. State the requirement, the chosen customization, and why it fits. When the
   user asks for creation, continue through implementation in the same turn.
   Respect a request for a recommendation only.
2. Load the relevant authoring guide. Create or edit the files in the target
   workspace using its established layout and the selected host's supported
   formats. Keep changes scoped to the requirement.
3. Validate the files against the guide and the requirement. Check relevant
   syntax, references, and discovery paths. Exercise the behavior with a
   representative input when the host and permissions allow it.
4. Report the requirement, the decision, the files created or updated, and the
   validation results. Include any assumptions, remaining checks, and the
   trigger or invocation needed to use the customization.
