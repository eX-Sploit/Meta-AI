---
name: meta-hook
description: Create, configure, or update lifecycle hooks for Codex and GitHub Copilot. Use when asked to create or scaffold a hook, register a lifecycle event, or write a script that runs during an agent session.
---

# Create Hook

Use the [Codex hook guide](references/codex/hooks.md) for Codex events and
configuration. Follow the workflow below for GitHub Copilot hooks.

Create event-driven shell commands that execute at key points during GitHub Copilot agent sessions for security enforcement, audit logging, and workflow automation.

## When to Use This Skill

- User asks to "create a hook", "make a hook", or "new hook file"
- User wants to add custom behavior at agent execution points
- User needs to enforce security policies on tool execution
- User wants audit logging for agent sessions
- User wants to automate actions at session start or end

## Prerequisites

- Understanding of what the hook should accomplish
- Shell scripting basics (Bash or PowerShell)
- `jq` installed for JSON processing (Bash hooks)

## Hook Philosophy

**Hooks are event-driven shell commands, not agents, project standards, or reusable procedures.** They define WHAT happens at agent execution boundaries.

| Belongs in Hook | Belongs in Agent | Belongs in Repository Guidance or a Skill |
|-----------------|------------------|-------------------------------------------|
| Security policy enforcement | Identity and expertise area | Coding standards and conventions |
| Audit logging and telemetry | Communication style | Language-specific rules |
| Session lifecycle automation | Domain knowledge | Architecture patterns |
| Tool execution gating | Boundaries and limitations | Testing requirements |
| External notifications | Tool proficiency | Documentation formats |

## Creating a Hook

### Step 1: Create the Directory Structure

```
.github/hooks/<hook-name>/
├── hooks.json              # Hook configuration (required)
├── scripts/                # Hook scripts (optional, for complex logic)
│   ├── <script>.sh
│   └── <script>.ps1
├── logs/                   # Runtime logs (add to .gitignore)
└── README.md               # Documentation (optional)
```

Hooks must be committed to the default branch for the coding agent. For Copilot CLI, hooks are loaded from the current working directory.

### Step 2: Create the Hook Configuration File

Create a `hooks.json` file in `.github/hooks/<hook-name>/` with the following structure. Each hook type contains an array of command objects:

```json
{
  "version": 1,
  "hooks": {
    "preToolUse": [
      {
        "type": "command",
        "bash": ".github/hooks/<hook-name>/scripts/pre-tool-check.sh",
        "powershell": ".github/hooks/<hook-name>/scripts/pre-tool-check.ps1",
        "cwd": ".",
        "env": { "LOG_DIR": ".github/hooks/<hook-name>/logs" },
        "timeoutSec": 10
      }
    ]
  }
}
```

| Property | Required | Description |
|----------|----------|-------------|
| `type` | Yes | Must be `"command"` |
| `bash` | Yes (Unix) | Bash command or path to script |
| `powershell` | Yes (Windows) | PowerShell command or path to script |
| `cwd` | No | Working directory (relative to repository root) |
| `env` | No | Additional environment variables as key-value pairs |
| `timeoutSec` | No | Maximum execution time in seconds (default: 30) |

### Step 3: Write Hook Scripts

Hooks receive JSON input via stdin. Only `preToolUse` output is processed (for approval/denial). Resolve paths relative to the script location for portability:

```bash
#!/bin/bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOOK_DIR="$(dirname "$SCRIPT_DIR")"
LOG_DIR="${LOG_DIR:-$HOOK_DIR/logs}"

INPUT=$(cat)
TIMESTAMP=$(echo "$INPUT" | jq -r '.timestamp')
mkdir -p "$LOG_DIR"
echo "Event at $TIMESTAMP" >> "$LOG_DIR/session.log"
exit 0
```

```powershell
$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$HookDir = Split-Path -Parent $ScriptDir
$LogDir = if ($env:LOG_DIR) { $env:LOG_DIR } else { Join-Path $HookDir "logs" }

$input = [Console]::In.ReadToEnd() | ConvertFrom-Json
if (-not (Test-Path $LogDir)) { New-Item -ItemType Directory -Force -Path $LogDir | Out-Null }
Add-Content -Path (Join-Path $LogDir "session.log") -Value "Event at $($input.timestamp)"
exit 0
```

### Step 4: Test and Debug

Test scripts locally by piping JSON input:

```bash
echo '{"timestamp":1704614400000,"cwd":"/tmp/repo","toolName":"bash","toolArgs":"{\"command\":\"ls\"}"}' \
  | bash .github/hooks/<hook-name>/scripts/pre-tool-check.sh
```

### Step 5: Commit to Default Branch

The hook configuration must be on the default branch for the coding agent to discover it. Verify the JSON is valid before pushing.

## Hook Types Quick Reference

| Hook Type | Trigger | Controls Execution | Key Input Fields |
|-----------|---------|-------------------|------------------|
| `sessionStart` | New or resumed session | No | `source`, `initialPrompt` |
| `sessionEnd` | Session terminates | No | `reason` |
| `userPromptSubmitted` | User submits a prompt | No | `prompt` |
| `preToolUse` | Before tool execution | **Yes** (allow/deny/ask) | `toolName`, `toolArgs` |
| `postToolUse` | After tool execution | No | `toolName`, `toolArgs`, `toolResult` |
| `agentStop` | Main agent finishes | No | `timestamp`, `cwd` |
| `subagentStop` | Subagent completes | No | `timestamp`, `cwd` |
| `errorOccurred` | Unhandled error | No | `error` (message, name, stack) |

All hooks receive `timestamp` (Unix ms) and `cwd` in every input. For complete schemas and examples per hook type, load `references/hook-types.md`.

## preToolUse Decision Output

The `preToolUse` hook is the only hook whose output is processed. Return JSON to stdout:

```json
{ "permissionDecision": "deny", "permissionDecisionReason": "Destructive operations require approval" }
```

| Decision | Behavior |
|----------|----------|
| `allow` | Approve tool execution (bypasses user confirmation) |
| `deny` | Block the tool execution with the provided reason |
| `ask` | Prompt the user for confirmation before proceeding |

Omitting output permits execution with default behavior (equivalent to `allow`). For detailed `preToolUse` examples, see `references/hook-types.md` and `references/common-patterns.md`.

> **Note:** `toolArgs` is a JSON **string**, not a parsed object. Parse it separately — in Bash: `TOOL_ARGS=$(echo "$INPUT" | jq -r '.toolArgs // "{}"')` then access fields. In PowerShell: `$ToolArgs = $input.toolArgs | ConvertFrom-Json`.

## Reference Index

| File | Contains |
|------|----------|
| `references/hook-types.md` | Complete hook types reference — input/output JSON schemas, Bash and PowerShell examples for all 8 hook types, common tool names |
| `references/common-patterns.md` | Ready-to-use patterns — session logging, security policy enforcement, governance audit trail, auto-commit, notifications, cost tracking, complete hook structure example |
| `templates/hooks.json` | Starter hooks.json with all hook types pre-configured |
| `templates/example-hook.sh` | Bash preToolUse template with security policy checks |
| `templates/example-hook.ps1` | PowerShell preToolUse template with security policy checks |
| `templates/README.md` | Hook README template for documenting your hook |

> Load the appropriate reference file when you need detailed schemas, examples, or patterns.

## Best Practices

- **Security**: Validate all JSON input; use proper shell escaping; never log secrets or credentials; set `chmod 700` on scripts
- **Performance**: Keep execution under 5 seconds; use async file append for logging; background expensive operations
- **Error handling**: Use `set -euo pipefail` (Bash) / `$ErrorActionPreference = "Stop"` (PowerShell); always `exit 0` on success — non-zero exits may disrupt agent execution
- **Cross-platform**: Always provide both `bash` and `powershell` commands; test on both Unix and Windows
- **Portability**: Never hardcode `.github/hooks/...` paths — use `BASH_SOURCE` (Bash) or `$MyInvocation.MyCommand.Path` (PowerShell) for script-relative resolution; the `env.LOG_DIR` in hooks.json serves as an override, scripts should fall back to `$HOOK_DIR/logs`
- **Logging**: Use JSON Lines (`.jsonl`) format; add `logs/` to `.gitignore`; include timestamps in every entry; rotate logs to prevent unbounded growth

## Validation Checklist

- [ ] Hook configuration file has `"version": 1`
- [ ] All referenced scripts exist and are executable (`chmod +x`)
- [ ] Scripts have proper shebangs (`#!/bin/bash`)
- [ ] JSON output is compact single-line (use `jq -c`)
- [ ] Both `bash` and `powershell` paths provided for cross-platform support
- [ ] `cwd` paths are relative to repository root
- [ ] Scripts resolve paths via `BASH_SOURCE` / `$MyInvocation.MyCommand.Path`, not hardcoded `.github/` paths
- [ ] `timeoutSec` is appropriate (default 30s, aim for < 5s)
- [ ] No secrets or credentials in hook scripts or logs
- [ ] `logs/` directory added to `.gitignore`
- [ ] Configuration committed to default branch

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Hooks not executing | Verify `hooks.json` is in `.github/hooks/<hook-name>/`, check valid JSON syntax, ensure `version: 1` |
| Hooks timing out | Increase `timeoutSec`, optimize script performance |
| Invalid JSON output | Ensure single-line output, use `jq -c` (Bash) or `ConvertTo-Json -Compress` (PowerShell) |
| Script permission denied | Run `chmod +x script.sh`, verify proper shebang |
| preToolUse not blocking | Verify output format matches `permissionDecision`/`permissionDecisionReason` fields |
| Hooks not found by CLI | Ensure `hooks.json` is in `.github/hooks/<hook-name>/` within the current working directory |
| LLM ignores patterns | Load `references/common-patterns.md` explicitly for detailed examples |

## References

- [Using hooks with GitHub Copilot agents](https://docs.github.com/en/copilot/how-tos/use-copilot-agents/coding-agent/use-hooks)
- [Hooks configuration reference](https://docs.github.com/en/copilot/reference/hooks-configuration)
- [About hooks](https://docs.github.com/en/copilot/concepts/agents/coding-agent/about-hooks)
- [awesome-copilot hooks examples](https://github.com/github/awesome-copilot/tree/main/hooks)
