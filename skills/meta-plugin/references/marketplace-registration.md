# Marketplace registration

Use this guide when distributing a plugin through a marketplace, including a
collection whose existing catalogs list its packages. Check for an existing
entry for the plugin ID. Preserve catalog metadata, policies, and unrelated
entries. Use a local source for a package stored in the marketplace checkout.
For a plugin in another repository, use the target host's supported remote
source format and follow the marketplace's version-pinning convention.

## Codex catalog

In `.agents/plugins/marketplace.json`, append or update the entry in the
`plugins` array. Resolve local `source.path` relative to the marketplace root.
Match `category` to the package's interface category if used. The policy below
matches the on-demand local plugins in AI Marketplace. Apply the target
catalog's policies when editing another marketplace.
[OpenAI packaging guide](https://developers.openai.com/plugins/build/plugins)

```json
{
  "name": "example-plugin",
  "source": {
    "source": "local",
    "path": "./plugins/example-plugin"
  },
  "policy": {
    "installation": "AVAILABLE",
    "authentication": "ON_INSTALL"
  },
  "category": "Developer Tools"
}
```

## Copilot catalog

Append or update the entry in the target marketplace's `plugins` array.
AI Marketplace uses `.github/plugin/marketplace.json`. Use the existing
location in other checkouts. Resolve the local source path relative to the
marketplace root.
[Copilot CLI plugin reference](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-plugin-reference)

```json
{
  "name": "example-plugin",
  "source": "./plugins/example-plugin"
}
```

When adding a marketplace, initialize each selected host's catalog with its
documented root metadata and a `plugins` array. When adding a package to a
marketplace that documents its catalog in a README, add or update the entry
there. For AI Marketplace, update both catalogs and the root README table.
