---
name: meta-skill
description: Create or update shared agent skills for GitHub Copilot and Codex with specialized knowledge, workflows, scripts, and references. Use when authoring or revising a SKILL.md-based agent skill.
license: Apache-2.0
---

# Create a Skill

Use the [OpenAI Skill Creator](https://github.com/openai/skills/blob/main/skills/.system/skill-creator/SKILL.md) for skill design, resource layout, naming, and progressive disclosure. Apply the local workflow below for skills shared across GitHub Copilot and Codex.

See the [Agent Skills format overview](references/skills-spec.md) for layout
and metadata. For Codex layout and workflow conversions, see
[Codex skill authoring](references/skills.md).

## Host and repository layout

- Use `.agents/skills/<skill-name>/` for project skills shared by both hosts. Package marketplace skills under `plugins/<plugin>/skills/<skill-name>/`. For personal skills, use the location supported by the selected host.
- Use skill metadata supported by the target host.
- Keep reusable instructions in `SKILL.md` with required `name` and `description` fields. Resolve bundled references, scripts, and assets relative to the skill. Keep checkout-specific plans and checkpoints in the target checkout. Store logs and generated run workspaces under `$PLUGIN_DATA/logs/` or, when `PLUGIN_DATA` is unavailable, the OS per-user log directory for `ai-marketplace/<plugin>`.
- Markdown references can use YAML frontmatter with `name` and `description`, like `SKILL.md`. Describe when to load each reference. Keep the main skill concise by directing readers to relevant files or to the descriptions under `references/`.

## Author and validate

1. Identify the user requests that should trigger the skill, the expected outcome, and the resources needed to complete it.
2. For a new skill, choose a name of up to 64 characters using lowercase
   ASCII letters and digits separated by single hyphens. Create the directory
   at the appropriate location above and copy the [Markdown template](templates/skill.md)
   into it as `SKILL.md`. Match the frontmatter `name` to the directory name.
   When revising a skill, edit its existing files in place.
3. Replace the template placeholders with concrete instructions. Adapt the
   headings to the task and add `references/`, `scripts/`, or `assets/` only
   when needed. Keep the entry point concise and link resources where used.
4. Check that `SKILL.md` starts with valid YAML frontmatter, its `name`
   matches the directory, and its `description` is a non-empty string of up
   to 1024 characters. Verify that the target host supports any optional
   fields and that relative links resolve. Test changed scripts in a scratch
   checkout with realistic inputs. Review behavior in both hosts when a
   change depends on host features.
5. Apply the repository’s delegation guidance when evaluating skills. Keep source materials and expected results separate when preparing an independent evaluation.
