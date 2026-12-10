# Common Hook Patterns

Ready-to-use patterns for the most frequent hook use cases. Each pattern includes a `hooks.json` configuration snippet and a Bash implementation script. Pattern 1 (Session Logging) also shows inline PowerShell.

> **Log paths:** All scripts below reference `$LOG_DIR` (Bash) or `$env:LOG_DIR` (PowerShell). Set this via the `env` block in `hooks.json` — for example: `"LOG_DIR": ".github/hooks/<hook-name>/logs"`. See the main SKILL.md Step 2 for the full configuration pattern.

> **PowerShell equivalents:** Patterns 2–6 show Bash scripts only. For PowerShell, follow the same logic using `[Console]::In.ReadToEnd() | ConvertFrom-Json` for input and `ConvertTo-Json -Compress` for output. See `../templates/example-hook.ps1` for the full PowerShell pattern, and `hook-types.md` for Bash and PowerShell examples of every hook type.

---

## Session Logging

Log session lifecycle events for monitoring:

```json
{
  "version": 1,
  "hooks": {
    "sessionStart": [
      {
        "type": "command",
        "bash": "INPUT=$(cat); mkdir -p \"$LOG_DIR\" && echo \"$INPUT\" | jq -c '{event:\"session_start\"} + .' >> \"$LOG_DIR/audit.jsonl\"",
        "powershell": "New-Item -ItemType Directory -Force -Path $env:LOG_DIR | Out-Null; $i=[Console]::In.ReadToEnd()|ConvertFrom-Json; $i|Add-Member -NotePropertyName event -NotePropertyValue session_start; $i|ConvertTo-Json -Compress|Add-Content \"$env:LOG_DIR/audit.jsonl\"",
        "env": { "LOG_DIR": ".github/hooks/<hook-name>/logs" }
      }
    ],
    "sessionEnd": [
      {
        "type": "command",
        "bash": "INPUT=$(cat); mkdir -p \"$LOG_DIR\" && echo \"$INPUT\" | jq -c '{event:\"session_end\"} + .' >> \"$LOG_DIR/audit.jsonl\"",
        "powershell": "New-Item -ItemType Directory -Force -Path $env:LOG_DIR | Out-Null; $i=[Console]::In.ReadToEnd()|ConvertFrom-Json; $i|Add-Member -NotePropertyName event -NotePropertyValue session_end; $i|ConvertTo-Json -Compress|Add-Content \"$env:LOG_DIR/audit.jsonl\"",
        "env": { "LOG_DIR": ".github/hooks/<hook-name>/logs" }
      }
    ]
  }
}
```

---

## Security Policy Enforcement

Block dangerous tool operations via `preToolUse`:

```json
{
  "version": 1,
  "hooks": {
    "preToolUse": [
      {
        "type": "command",
        "bash": ".github/hooks/security-policy/scripts/pre-tool-check.sh",
        "timeoutSec": 10
      }
    ]
  }
}
```

```bash
#!/bin/bash
set -euo pipefail

INPUT=$(cat)
TOOL_NAME=$(echo "$INPUT" | jq -r '.toolName')

BLOCKED_TOOLS=("curl" "wget" "ssh" "scp")
for blocked in "${BLOCKED_TOOLS[@]}"; do
  if [[ "$TOOL_NAME" == "$blocked" ]]; then
    jq -nc '{permissionDecision:"deny",permissionDecisionReason:"Network access tools are blocked by security policy"}'
    exit 0
  fi
done

if [[ "$TOOL_NAME" == "bash" ]]; then
  COMMAND=$(echo "$INPUT" | jq -r '.toolArgs // "{}" | fromjson | .command // empty')
  if echo "$COMMAND" | grep -qiE '(sudo|chmod\s+777|eval\s)'; then
    jq -nc '{permissionDecision:"deny",permissionDecisionReason:"Privileged or unsafe command blocked"}'
    exit 0
  fi
fi

exit 0
```

---

## Governance Audit Trail

Record all tool usage as a JSON Lines audit log:

```json
{
  "version": 1,
  "hooks": {
    "postToolUse": [
      {
        "type": "command",
        "bash": ".github/hooks/governance/scripts/audit-log.sh",
        "env": { "LOG_DIR": ".github/hooks/governance/logs" },
        "timeoutSec": 5
      }
    ]
  }
}
```

```bash
#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOOK_DIR="$(dirname "$SCRIPT_DIR")"

INPUT=$(cat)
LOG_FILE="${LOG_DIR:-$HOOK_DIR/logs}/audit.jsonl"
mkdir -p "$(dirname "$LOG_FILE")"

echo "$INPUT" | jq -c '{
  event: "tool_used",
  timestamp: .timestamp,
  tool: .toolName,
  args: (.toolArgs // "{}" | fromjson)
}' >> "$LOG_FILE"

exit 0
```

---

## Auto-Commit on Session End

Automatically create a WIP commit when a session ends:

```json
{
  "version": 1,
  "hooks": {
    "sessionEnd": [
      {
        "type": "command",
        "bash": ".github/hooks/auto-commit/scripts/session-end.sh",
        "timeoutSec": 15
      }
    ]
  }
}
```

```bash
#!/bin/bash
set -euo pipefail

if [[ -n $(git status --porcelain 2>/dev/null) ]]; then
  git add -A
  git commit -m "WIP: auto-commit from Copilot session end" --no-verify
fi

exit 0
```

---

## Notifications

Send a Slack notification on session events:

```json
{
  "version": 1,
  "hooks": {
    "sessionStart": [
      {
        "type": "command",
        "bash": ".github/hooks/notifications/scripts/slack-notify.sh",
        "env": { "SLACK_WEBHOOK_URL": "" },
        "timeoutSec": 10
      }
    ]
  }
}
```

```bash
#!/bin/bash
set -euo pipefail

INPUT=$(cat)
PROMPT=$(echo "$INPUT" | jq -r '.initialPrompt // "No prompt"')
WEBHOOK_URL="${SLACK_WEBHOOK_URL:-}"

if [[ -n "$WEBHOOK_URL" ]]; then
  curl -s -X POST "$WEBHOOK_URL" \
    -H 'Content-Type: application/json' \
    -d "{\"text\":\"Copilot session started: $PROMPT\"}" > /dev/null
fi

exit 0
```

---

## Cost Tracking

Track tool usage counts in a CSV for cost analysis:

```json
{
  "version": 1,
  "hooks": {
    "postToolUse": [
      {
        "type": "command",
        "bash": ".github/hooks/cost-tracking/scripts/track-usage.sh",
        "env": { "LOG_DIR": ".github/hooks/cost-tracking/logs" },
        "timeoutSec": 5
      }
    ]
  }
}
```

```bash
#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOOK_DIR="$(dirname "$SCRIPT_DIR")"

INPUT=$(cat)
TOOL_NAME=$(echo "$INPUT" | jq -r '.toolName')
CSV_FILE="${LOG_DIR:-$HOOK_DIR/logs}/tool-usage.csv"
mkdir -p "$(dirname "$CSV_FILE")"

if [[ ! -f "$CSV_FILE" ]]; then
  echo "timestamp,tool" > "$CSV_FILE"
fi

echo "$(date -u +%Y-%m-%dT%H:%M:%SZ),$TOOL_NAME" >> "$CSV_FILE"

exit 0
```

---

## Complete Hook Structure Example

A full example of a security-policy hook with all files:

```
.github/hooks/security-policy/
├── hooks.json
├── scripts/
│   ├── session-start.sh
│   ├── session-start.ps1
│   ├── pre-tool-check.sh
│   ├── pre-tool-check.ps1
│   ├── session-end.sh
│   └── session-end.ps1
└── logs/                    # Add to .gitignore
    └── audit.jsonl
```

### hooks.json

```json
{
  "version": 1,
  "hooks": {
    "sessionStart": [
      {
        "type": "command",
        "bash": ".github/hooks/security-policy/scripts/session-start.sh",
        "powershell": ".github/hooks/security-policy/scripts/session-start.ps1",
        "env": { "LOG_DIR": ".github/hooks/security-policy/logs" },
        "timeoutSec": 5
      }
    ],
    "preToolUse": [
      {
        "type": "command",
        "bash": ".github/hooks/security-policy/scripts/pre-tool-check.sh",
        "powershell": ".github/hooks/security-policy/scripts/pre-tool-check.ps1",
        "env": { "LOG_DIR": ".github/hooks/security-policy/logs" },
        "timeoutSec": 10
      }
    ],
    "sessionEnd": [
      {
        "type": "command",
        "bash": ".github/hooks/security-policy/scripts/session-end.sh",
        "powershell": ".github/hooks/security-policy/scripts/session-end.ps1",
        "env": { "LOG_DIR": ".github/hooks/security-policy/logs" },
        "timeoutSec": 5
      }
    ]
  }
}
```
