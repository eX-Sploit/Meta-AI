---
name: meta-plugin
description: >
  Create, scaffold, or update plugins for OpenAI Codex and GitHub Copilot.
  Use when packaging skills, agents, hooks, or MCP servers for standalone use
  or distribution through a marketplace.
---

# Create a Plugin

Use the [package layout and manifest templates](references/package-layout.md).
Target both hosts by default. Use the hosts named in the request when specified.

## Workflow

1. Locate the target package directory and read any repository guidance. Use
   the caller's destination or the target repository's established layout.
   For a collection of plugins, default to `plugins/<plugin-id>/`. For a
   standalone plugin, use the root of its dedicated project or create a
   `<plugin-id>/` directory in the requested location. Check the destination
   and any relevant catalogs for an ID collision. Reuse the matching package
   and catalog entries for an update or a resumed scaffold.
2. Collect the requested purpose and components. For new plugins, prefer a
   lowercase, hyphen-separated ID of up to 64 characters and default to
   version `1.0.0`. Preserve valid IDs when updating packages. Use the ID
   consistently in manifests and any catalog entries. Use the author and
   presentation metadata supplied by the caller or established by the
   target project.
3. Create the requested components. Use [meta-skill](../meta-skill/SKILL.md)
   for shared skills, [meta-agent](../meta-agent/SKILL.md) for agents, and
   [meta-hook](../meta-hook/SKILL.md) for hooks. Use the selected host's format
   and the package layout for component paths. Add integrations only when the
   request calls for them.
4. Write the portable `plugin.json`. For Copilot support, include the
   `.plugin/plugin.json` compatibility manifest. Keep the shared workflow in
   one place and the host-specific components in their respective namespaces.
   Use the documented compatibility layout when the target client requires it.
5. For distribution through a marketplace, follow
   [marketplace registration](references/marketplace-registration.md) for the
   target catalogs. For standalone distribution, deliver the package directory
   and document how to use it with the selected hosts.

## Validate and hand off

- Parse the edited JSON files and check each manifest against its host format.
  Verify that declared paths exist and bundled asset paths stay inside the
  package. Check any edited catalog entries against their source paths.
- Check skill frontmatter and links, parse any TOML roles, and syntax-check any
  scripts. Run `git diff --check` in a Git checkout and inspect your changes.
- Check discovery on the target hosts with disposable local settings when
  available. Report the package path, any catalog entries edited, the checks
  performed, and any client-specific setup such as enabling Codex role templates.
