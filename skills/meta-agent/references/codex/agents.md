# Custom Agents

Create project-scoped Codex custom agents as standalone TOML files in `.codex/agents/`.

## When To Use

- The user asks to create or update a specialized agent.
- The user wants to create a Codex custom agent from an existing role or workflow definition.
- The user needs a custom subagent for explicit parallel delegation.

## Agent Shape

Codex custom agents are TOML files:

```text
.codex/agents/<agent-name>.toml
```

Required fields:

```toml
name = "security-reviewer"
description = "Reviews code for security risks, regressions, and missing tests."
developer_instructions = """
Review like a security-focused maintainer.
Prioritize exploitable behavior, credential exposure, unsafe defaults, and missing tests.
Return findings with file references and severity.
"""
```

Optional fields can include `nickname_candidates`, `model`, `model_reasoning_effort`, `sandbox_mode`, `mcp_servers`, and `skills.config`. Omit model settings unless the user asks for a specific Codex model.

Use the [Codex agent template](../../templates/codex/agent.toml) when scaffolding a new agent.

## Guidance

- Agents define who does the work and how they report back.
- Put reusable workflows in `.agents/skills/<skill-name>/SKILL.md`.
- Put durable repository rules in the nearest applicable `AGENTS.md`.
- Keep agent names lowercase and hyphenated.
- Keep `name`, `description`, and `developer_instructions` present and non-empty.
- Add optional config only when it is necessary for the agent's purpose; inherited parent-session settings are usually enough.
- Avoid unsupported frontmatter or host-specific fields such as `tools`, `handoffs`, `agent`, `argument-hint`, and `user-invocable`.
- Validate generated files with a TOML parser before finishing.

## Behavioral Validation

1. Confirm the role, expertise, communication style, and boundaries are clear.
2. Test a representative request within the agent's specialization.
3. Test an out-of-scope request to verify that the agent respects its boundaries.
4. Verify that the handoff reports findings, evidence, uncertainty, and blockers
	in the required format without inventing results.
5. Check that the agent stays focused on role behavior rather than duplicating
	repository standards or reusable skill procedures.
6. Run agent-based evaluations only when the user explicitly requests subagents
	or parallel work. Otherwise report which behavioral checks remain unverified.
