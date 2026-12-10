---
name: '<hook-name>'
description: '<Brief description of what this hook does>'
tags: ['<tag1>', '<tag2>', '<tag3>']
---

# <Hook Name>

Brief description of the hook's purpose.

## Overview

[Describe what the hook does and why it's useful]

## Features

- **[Feature 1]**: [Description]
- **[Feature 2]**: [Description]
- **[Feature 3]**: [Description]

## Installation

1. Place this folder at `.github/hooks/<hook-name>/` in your repository:
   ```
   .github/hooks/<hook-name>/
   ├── hooks.json
   ├── scripts/
   │   ├── <script>.sh
   │   └── <script>.ps1
   └── README.md
   ```

2. Ensure scripts are executable:
   ```bash
   chmod +x .github/hooks/<hook-name>/scripts/*.sh
   ```

3. Add the logs directory to `.gitignore` (if applicable):
   ```bash
   echo ".github/hooks/<hook-name>/logs/" >> .gitignore
   ```

4. Commit the hook to your repository's default branch.

> **Portability note:** The `.github/` folder may not always reside at the repository root. When using `copilot-sync`, the `.github/` directory can be placed relative to a `.sln` file or a configured `base_path` (e.g., `src/MyProject/.github/`). To ensure hooks work in any location, scripts should resolve paths relative to their own location using `BASH_SOURCE` (Bash) or `$MyInvocation.MyCommand.Path` (PowerShell) rather than hardcoding `.github/...` paths. See the [Portability](#portability) section below.

## Configuration

The hook is configured in `hooks.json`:

```json
{
  "version": 1,
  "hooks": {
    "<hookType>": [
      {
        "type": "command",
        "bash": ".github/hooks/<hook-name>/scripts/<script>.sh",
        "powershell": ".github/hooks/<hook-name>/scripts/<script>.ps1",
        "cwd": ".",
        "timeoutSec": 10
      }
    ]
  }
}
```

### Environment Variables

| Variable | Values | Default | Description |
|----------|--------|---------|-------------|
| `[VAR_NAME]` | `[values]` | `[default]` | [Description] |

## How It Works

1. [Step 1 description]
2. [Step 2 description]
3. [Step 3 description]

## Customization

- **[Option 1]**: [How to customize]
- **[Option 2]**: [How to customize]

## Portability

The `.github/` directory may not always be at the repository root. When using `copilot-sync`, it can be placed relative to a `.sln` file or a configured `base_path` (e.g., `src/MyProject/.github/hooks/<hook-name>/`).

To ensure scripts work regardless of where `.github/` is located, resolve paths relative to the script's own location instead of hardcoding `.github/...` paths:

**Bash** — use `BASH_SOURCE`:
```bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOOK_DIR="$(dirname "$SCRIPT_DIR")"
LOG_DIR="${LOG_DIR:-$HOOK_DIR/logs}"
```

**PowerShell** — use `$MyInvocation.MyCommand.Path`:
```powershell
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$HookDir = Split-Path -Parent $ScriptDir
$LogDir = if ($env:LOG_DIR) { $env:LOG_DIR } else { Join-Path $HookDir "logs" }
```

The `env.LOG_DIR` value in `hooks.json` still works as an override when set, but the script-relative fallback ensures the hook functions correctly in any directory layout.

## Requirements

- `jq` for JSON processing
- [Other requirements]

## Disabling

To temporarily disable:
1. Remove or comment out the hook entry in `hooks.json`
2. Or set an environment variable: `export SKIP_<HOOK_NAME>=true`
