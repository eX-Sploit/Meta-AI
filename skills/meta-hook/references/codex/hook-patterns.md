# Hook Patterns

Use these patterns as starting points for current Codex hook registrations.
Only enable automation the user requests. Keep runtime logs out of version
control, do not log prompts or tool arguments by default, and use only fields
documented by the active host. The PowerShell examples below follow the bundled
hook template's input convention and run on Linux and Windows.

## Prompt Audit

Run a script on every user prompt:

```json
{
  "hooks": {
    "UserPromptSubmit": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "pwsh -NoProfile -NonInteractive -ExecutionPolicy Bypass -File \"$(git rev-parse --show-toplevel)/.codex/hooks/prompt-audit.ps1\"",
            "commandWindows": "pwsh -NoProfile -NonInteractive -ExecutionPolicy Bypass -File \"$(git rev-parse --show-toplevel)/.codex/hooks/prompt-audit.ps1\"",
            "timeout": 15,
            "statusMessage": "Checking prompt"
          }
        ]
      }
    ]
  }
}
```

## Session Logging

Log session starts and stops:

```json
{
  "hooks": {
    "SessionStart": [
      {
        "matcher": "startup|resume|clear|compact",
        "hooks": [
          {
            "type": "command",
            "command": "pwsh -NoProfile -NonInteractive -ExecutionPolicy Bypass -File \"$(git rev-parse --show-toplevel)/.codex/hooks/session-start.ps1\"",
            "commandWindows": "pwsh -NoProfile -NonInteractive -ExecutionPolicy Bypass -File \"$(git rev-parse --show-toplevel)/.codex/hooks/session-start.ps1\"",
            "timeout": 30,
            "statusMessage": "Recording session start"
          }
        ]
      }
    ],
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "pwsh -NoProfile -NonInteractive -ExecutionPolicy Bypass -File \"$(git rev-parse --show-toplevel)/.codex/hooks/session-stop.ps1\"",
            "commandWindows": "pwsh -NoProfile -NonInteractive -ExecutionPolicy Bypass -File \"$(git rev-parse --show-toplevel)/.codex/hooks/session-stop.ps1\"",
            "timeout": 30,
            "statusMessage": "Recording session stop"
          }
        ]
      }
    ]
  }
}
```

## Tool Policy

Run a policy check before selected tools:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash|apply_patch",
        "hooks": [
          {
            "type": "command",
            "command": "pwsh -NoProfile -NonInteractive -ExecutionPolicy Bypass -File \"$(git rev-parse --show-toplevel)/.codex/hooks/pre-tool-policy.ps1\"",
            "commandWindows": "pwsh -NoProfile -NonInteractive -ExecutionPolicy Bypass -File \"$(git rev-parse --show-toplevel)/.codex/hooks/pre-tool-policy.ps1\"",
            "timeout": 10,
            "statusMessage": "Checking tool policy"
          }
        ]
      }
    ]
  }
}
```

## Governance Audit Trail

Register a `PostToolUse` command using the registration shape above and save
this script under `.codex/hooks/`. Record only approved metadata, not raw tool
arguments or results. Keep logs local unless the user approves an external sink.

```powershell
$ErrorActionPreference = 'Stop'
$Payload = [Console]::In.ReadToEnd() | ConvertFrom-Json
$LogDirectory = if ($env:LOG_DIR) {
  $env:LOG_DIR
} else {
  Join-Path $PSScriptRoot 'logs'
}
New-Item -ItemType Directory -Force -Path $LogDirectory | Out-Null
$Record = [ordered]@{
  event = 'tool_used'
  timestamp = [DateTime]::UtcNow.ToString('o')
  tool = [string]$Payload.toolName
}
$Record | ConvertTo-Json -Compress |
  Add-Content -LiteralPath (Join-Path $LogDirectory 'audit.jsonl') -Encoding utf8
```

## Auto-Commit on Stop

Enable this pattern only after an explicit user request and approval of the
repository, staged paths, commit message, and event.
Unlike broad automatic staging, this example commits only an already reviewed
index, never stages unrelated files, and never bypasses Git hooks.

```powershell
$ErrorActionPreference = 'Stop'
if ($env:CODEX_ALLOW_AUTO_COMMIT -ne '1') {
  exit 0
}
if ([string]::IsNullOrWhiteSpace($env:CODEX_AUTO_COMMIT_MESSAGE)) {
  throw 'An approved commit message is required.'
}
git diff --cached --quiet
if ($LASTEXITCODE -eq 0) {
  exit 0
}
if ($LASTEXITCODE -ne 1) {
  throw 'Could not inspect the staged changes.'
}
git commit -m $env:CODEX_AUTO_COMMIT_MESSAGE
if ($LASTEXITCODE -ne 0) {
  throw 'The approved commit failed.'
}
```

## Notifications

Register a `SessionStart` or `Stop` command only after the user approves the
destination and data to send. Supply the webhook URL outside the repository;
never write it into hook JSON or logs. Send a fixed status message rather than
the user prompt, file contents, or tool arguments.

```powershell
$ErrorActionPreference = 'Stop'
if ($env:CODEX_ALLOW_NOTIFICATIONS -ne '1') {
  exit 0
}
if ([string]::IsNullOrWhiteSpace($env:SLACK_WEBHOOK_URL)) {
  throw 'The approved notification destination is not configured.'
}
$Destination = [Uri]$env:SLACK_WEBHOOK_URL
if ($Destination.Scheme -ne 'https') {
  throw 'Notification destinations must use HTTPS.'
}
$Body = @{ text = 'Codex session status changed.' } | ConvertTo-Json -Compress
try {
  Invoke-RestMethod -Uri $Destination -Method Post -ContentType 'application/json' `
    -Body $Body -TimeoutSec 5 | Out-Null
} catch {
  throw 'Notification delivery failed; no destination details were logged.'
}
```

## Cost Tracking

Register a `PostToolUse` command and count usage records per tool. These records
are usage indicators, not token counts or billing estimates. Do not invent
prices or costs when the host does not expose authoritative usage data.

```powershell
$ErrorActionPreference = 'Stop'
$Payload = [Console]::In.ReadToEnd() | ConvertFrom-Json
$LogDirectory = if ($env:LOG_DIR) {
  $env:LOG_DIR
} else {
  Join-Path $PSScriptRoot 'logs'
}
New-Item -ItemType Directory -Force -Path $LogDirectory | Out-Null
$Record = [ordered]@{
  timestamp = [DateTime]::UtcNow.ToString('o')
  tool = [string]$Payload.toolName
  count = 1
}
$Record | ConvertTo-Json -Compress |
  Add-Content -LiteralPath (Join-Path $LogDirectory 'tool-usage.jsonl') -Encoding utf8
```

## Validation

- Keep explicit timeouts in `.codex/hooks.json` and match the actual host's events.
- Parse each script and smoke-test it with representative JSON input.
- Verify logging with a temporary directory, including names with spaces or commas.
- Verify notification and commit examples are no-ops without explicit opt-in.
- Test opted-in network or Git effects only in approved, isolated fixtures.
- Report host-specific or operating-system checks that could not be run.

## Subagent Bookkeeping

Record subagent lifecycle:

```json
{
  "hooks": {
    "SubagentStart": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "pwsh -NoProfile -NonInteractive -ExecutionPolicy Bypass -File \"$(git rev-parse --show-toplevel)/.codex/hooks/subagent-start.ps1\"",
            "commandWindows": "pwsh -NoProfile -NonInteractive -ExecutionPolicy Bypass -File \"$(git rev-parse --show-toplevel)/.codex/hooks/subagent-start.ps1\"",
            "timeout": 30,
            "statusMessage": "Recording subagent start"
          }
        ]
      }
    ],
    "SubagentStop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "pwsh -NoProfile -NonInteractive -ExecutionPolicy Bypass -File \"$(git rev-parse --show-toplevel)/.codex/hooks/subagent-stop.ps1\"",
            "commandWindows": "pwsh -NoProfile -NonInteractive -ExecutionPolicy Bypass -File \"$(git rev-parse --show-toplevel)/.codex/hooks/subagent-stop.ps1\"",
            "timeout": 30,
            "statusMessage": "Recording subagent stop"
          }
        ]
      }
    ]
  }
}
```
