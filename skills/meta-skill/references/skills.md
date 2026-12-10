# Skills

Create reusable Codex skills in `.agents/skills/<skill-name>/`.

## When To Use

- The user asks to create or update a skill.
- A workflow should be reusable across sessions.
- A prompt-style workflow or existing skill should become Codex-native.

## Required Layout

```text
.agents/skills/<skill-name>/
└── SKILL.md
```

Optional folders:

```text
.agents/skills/<skill-name>/references/
.agents/skills/<skill-name>/scripts/
.agents/skills/<skill-name>/assets/
```

## SKILL.md Format

Copy the [Markdown template](../templates/skill.md) into the skill directory
as `SKILL.md`. Use a `description` that says what the skill does and which
requests should trigger it.

Keep skills focused. Put long examples in `references/`, deterministic helpers in `scripts`, and reusable media/templates in `assets/`.

## Reference Frontmatter

Markdown files under `references/` can begin with YAML metadata such as the
following. Use `description` to tell the parent skill when the reference is useful.

```yaml
---
name: jira-comments
description: Use when drafting, posting, or verifying a Jira comment.
---
```

The parent `SKILL.md` can point to `references/` and use the descriptions to
select which files to read. Skill discovery uses the `SKILL.md` entry point.

## Authoring Workflow

For the full skill-authoring procedure, use [meta-skill](../SKILL.md).
Keep the Codex layout and conversion rules in this reference when adapting
guidance from another host.

1. Establish concrete user requests, required inputs, outputs, and trigger phrases.
2. Plan only the scripts, references, and assets needed for those requests.
3. For a new skill, start from the [Markdown template](../templates/skill.md).
   When updating or porting an existing skill directory, edit it in place.
4. Replace placeholders, keep the entrypoint concise, and link supporting files.
5. Use the validation checks in the authoring guide to verify frontmatter,
   the skill name, and relative links.
6. Exercise bundled scripts and validate the workflow on realistic tasks.

For independent evaluations, provide raw prompts and artifacts rather than the
expected answer or your diagnosis. Use subagents only when the user explicitly
requests delegation, and never let a skill evaluation modify live systems
without permission.

## Converting Prompt-Style Workflows

Convert reusable prompt workflows into skills.

Use this path when:

- The user asks for a reusable prompt or slash-command style workflow.
- The user has a prompt-style Markdown workflow that should be reusable.
- The workflow has explicit inputs, steps, outputs, or validation gates.

Conversion rules:

- Convert prompt variables into an `Inputs` section.
- Convert tool lists into plain workflow prerequisites.
- Remove host-specific prompt metadata such as `agent`, `mode`, and `tools`.
- Replace instructions to shell out to another assistant CLI with direct Codex instructions.
- Keep output formats and validation gates when they are still useful.
