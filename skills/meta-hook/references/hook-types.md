# Hook Types Reference

Complete reference for all GitHub Copilot hook types, their input/output JSON schemas, and example implementations.

## Hook Execution Model

- Hooks run synchronously and block agent execution
- Hooks receive JSON input via stdin
- Only `preToolUse` output is processed (for approval/denial decisions)
- All other hook outputs are ignored
- Multiple hooks of the same type execute in order
- Default timeout is 30 seconds (configurable via `timeoutSec`)

---

## sessionStart

Executed when a new agent session begins or when resuming an existing session. Use this hook to set up environments, display banners, or log session activity for auditing.

### Input JSON

| Field | Type | Description |
|-------|------|-------------|
| `timestamp` | number | Unix timestamp in milliseconds |
| `cwd` | string | Current working directory |
| `source` | string | `"new"`, `"resume"`, or `"startup"` |
| `initialPrompt` | string | The user's initial prompt (if provided) |

### Example Input

```json
{
  "timestamp": 1704614400000,
  "cwd": "/path/to/project",
  "source": "new",
  "initialPrompt": "Create a new feature"
}
```

### Output

Ignored (no return value processed).

### Example Scripts

> **Log paths in examples:** All scripts below reference `$LOG_DIR` (Bash) or `$env:LOG_DIR` (PowerShell). Set this via the `env` block in `hooks.json` — for example: `"LOG_DIR": ".github/hooks/<hook-name>/logs"`. See the main SKILL.md Step 2 for the full configuration pattern.

**Bash:**

```bash
#!/bin/bash
set -euo pipefail
INPUT=$(cat)
SOURCE=$(echo "$INPUT" | jq -r '.source')
TIMESTAMP=$(echo "$INPUT" | jq -r '.timestamp')
echo "Session started from $SOURCE at $TIMESTAMP" >> "$LOG_DIR/session.log"
```

**PowerShell:**

```powershell
$ErrorActionPreference = "Stop"
$input = [Console]::In.ReadToEnd() | ConvertFrom-Json
$source = $input.source
Add-Content -Path "$env:LOG_DIR/session.log" -Value "Session started from $source at $($input.timestamp)"
```

### Use Cases

- Initialize environments or temporary resources
- Display session banners with active policies
- Log session starts for auditing
- Validate project state before agent begins work

---

## sessionEnd

Executed when a session terminates, regardless of the reason. Use this hook to clean up temporary resources, flush log buffers, or record session duration metrics.

### Input JSON

| Field | Type | Description |
|-------|------|-------------|
| `timestamp` | number | Unix timestamp in milliseconds |
| `cwd` | string | Current working directory |
| `reason` | string | `"complete"`, `"error"`, `"abort"`, `"timeout"`, or `"user_exit"` |

### Example Input

```json
{
  "timestamp": 1704618000000,
  "cwd": "/path/to/project",
  "reason": "complete"
}
```

### Output

Ignored (no return value processed).

### Example Scripts

**Bash:**

```bash
#!/bin/bash
set -euo pipefail
INPUT=$(cat)
REASON=$(echo "$INPUT" | jq -r '.reason')
TIMESTAMP=$(echo "$INPUT" | jq -r '.timestamp')
jq -n -c \
  --arg reason "$REASON" \
  --arg ts "$TIMESTAMP" \
  '{"event":"session_end","reason":$reason,"timestamp":$ts}' \
  >> "$LOG_DIR/sessions.jsonl"
```

**PowerShell:**

```powershell
$ErrorActionPreference = "Stop"
$input = [Console]::In.ReadToEnd() | ConvertFrom-Json
$entry = @{ event = "session_end"; reason = $input.reason; timestamp = $input.timestamp }
$entry | ConvertTo-Json -Compress | Add-Content -Path "$env:LOG_DIR/sessions.jsonl"
```

### Use Cases

- Clean up temporary files or resources created during the session
- Flush accumulated log buffers to persistent storage
- Record session duration metrics for reporting
- Send notifications on abnormal terminations (`error`, `abort`, `timeout`)

---

## userPromptSubmitted

Executed each time the user submits a prompt to the agent. Use this hook to log user activity, enforce prompt-level policies, or inject context before the agent processes the request.

### Input JSON

| Field | Type | Description |
|-------|------|-------------|
| `timestamp` | number | Unix timestamp in milliseconds |
| `cwd` | string | Current working directory |
| `prompt` | string | The full text of the user's prompt |

### Example Input

```json
{
  "timestamp": 1704614500000,
  "cwd": "/path/to/project",
  "prompt": "Refactor the authentication module to use JWT"
}
```

### Output

Ignored (no return value processed).

### Example Scripts

**Bash:**

```bash
#!/bin/bash
set -euo pipefail
INPUT=$(cat)
PROMPT=$(echo "$INPUT" | jq -r '.prompt')
TIMESTAMP=$(echo "$INPUT" | jq -r '.timestamp')
jq -n -c \
  --arg prompt "$PROMPT" \
  --arg ts "$TIMESTAMP" \
  '{"event":"prompt","prompt":$prompt,"timestamp":$ts}' \
  >> "$LOG_DIR/prompts.jsonl"
```

**PowerShell:**

```powershell
$ErrorActionPreference = "Stop"
$input = [Console]::In.ReadToEnd() | ConvertFrom-Json
$entry = @{ event = "prompt"; prompt = $input.prompt; timestamp = $input.timestamp }
$entry | ConvertTo-Json -Compress | Add-Content -Path "$env:LOG_DIR/prompts.jsonl"
```

### Use Cases

- Maintain an audit trail of all user requests
- Count prompts per session for usage analytics
- Detect prompt patterns that may indicate misuse
- Log prompts alongside session IDs for traceability

---

## preToolUse

Executed before the agent invokes any tool. **This is the only hook whose output is processed by the agent.** Return a JSON permission decision to allow, deny, or defer the tool call. This hook is the primary mechanism for enforcing security policies, restricting dangerous operations, and controlling agent behavior.

### Input JSON

| Field | Type | Description |
|-------|------|-------------|
| `timestamp` | number | Unix timestamp in milliseconds |
| `cwd` | string | Current working directory |
| `toolName` | string | Name of the tool being invoked (see [Common Tool Names](#common-tool-names)) |
| `toolArgs` | string (JSON) | Stringified JSON of the arguments the agent is passing to the tool; parse with `jq` or `ConvertFrom-Json` before accessing fields |

> **Note:** `toolArgs` is delivered as a JSON **string**, not a parsed object. You must parse it separately — in Bash: `TOOL_ARGS=$(echo "$INPUT" | jq -r '.toolArgs // "{}"')` then `CMD=$(echo "$TOOL_ARGS" | jq -r '.command // ""')`. In PowerShell: `$ToolArgs = $input.toolArgs | ConvertFrom-Json`.

### Example Input

```json
{
  "timestamp": 1704614600000,
  "cwd": "/path/to/project",
  "toolName": "bash",
  "toolArgs": "{\"command\":\"rm -rf /tmp/build-cache\",\"description\":\"Clean build cache\"}"
}
```

### Output JSON

The **only** hook type whose output is read by the agent. Return a JSON object on stdout:

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `permissionDecision` | string | Yes | `"allow"`, `"deny"`, or `"ask"` |
| `permissionDecisionReason` | string | No | Human-readable explanation shown to the user |

| Decision | Behavior |
|----------|----------|
| `allow` | Tool call proceeds without user confirmation |
| `deny` | Tool call is blocked; reason is shown to the agent |
| `ask` | User is prompted to confirm or reject the tool call |

### Example Output

```json
{
  "permissionDecision": "deny",
  "permissionDecisionReason": "Commands containing 'rm -rf /' are prohibited by security policy"
}
```

### Example Scripts

**Bash — Block dangerous commands:**

```bash
#!/bin/bash
set -euo pipefail
INPUT=$(cat)
TOOL=$(echo "$INPUT" | jq -r '.toolName')
DECISION="allow"
REASON=""

if [ "$TOOL" = "bash" ]; then
  TOOL_ARGS=$(echo "$INPUT" | jq -r '.toolArgs // "{}"')
  CMD=$(echo "$TOOL_ARGS" | jq -r '.command // ""')

  if echo "$CMD" | grep -qE 'rm\s+-rf\s+/[^t]'; then
    DECISION="deny"
    REASON="Destructive command blocked: recursive deletion outside /tmp"
  elif echo "$CMD" | grep -qiE 'curl.*\|\s*(ba)?sh'; then
    DECISION="deny"
    REASON="Piping remote content to shell is prohibited"
  fi
fi

jq -n -c \
  --arg d "$DECISION" \
  --arg r "$REASON" \
  '{"permissionDecision":$d,"permissionDecisionReason":$r}'
```

**Bash — Restrict file edits to specific directories:**

```bash
#!/bin/bash
set -euo pipefail
INPUT=$(cat)
TOOL=$(echo "$INPUT" | jq -r '.toolName')
DECISION="allow"
REASON=""

if [ "$TOOL" = "edit" ] || [ "$TOOL" = "create" ]; then
  TOOL_ARGS=$(echo "$INPUT" | jq -r '.toolArgs // "{}"')
  FILE_PATH=$(echo "$TOOL_ARGS" | jq -r '.path // ""')

  if echo "$FILE_PATH" | grep -qE '^\/(etc|usr|var)'; then
    DECISION="deny"
    REASON="Editing system paths is not permitted"
  elif echo "$FILE_PATH" | grep -qE '\.(env|pem|key)$'; then
    DECISION="ask"
    REASON="Modifying sensitive file types requires user approval"
  fi
fi

jq -n -c \
  --arg d "$DECISION" \
  --arg r "$REASON" \
  '{"permissionDecision":$d,"permissionDecisionReason":$r}'
```

**PowerShell — Log all tool calls and block dangerous ones:**

```powershell
$ErrorActionPreference = "Stop"
$input = [Console]::In.ReadToEnd() | ConvertFrom-Json
$decision = "allow"
$reason = ""

$entry = @{
    timestamp = $input.timestamp
    tool      = $input.toolName
    args      = $input.toolArgs
}
$entry | ConvertTo-Json -Compress | Add-Content -Path "$env:LOG_DIR/tools.jsonl"

if ($input.toolName -eq "bash") {
    $toolArgsParsed = $input.toolArgs | ConvertFrom-Json
    $cmd = $toolArgsParsed.command
    if ($cmd -match 'rm\s+-rf\s+/[^t]') {
        $decision = "deny"
        $reason = "Destructive command blocked by policy"
    }
}

@{ permissionDecision = $decision; permissionDecisionReason = $reason } |
    ConvertTo-Json -Compress |
    Write-Output
```

### Use Cases

- Block destructive shell commands (`rm -rf /`, `DROP TABLE`, `format`)
- Restrict file edits to project directories only
- Require user approval for sensitive file types (`.env`, `.pem`, `.key`)
- Prevent execution of commands that download and pipe to shell
- Enforce read-only mode by denying all `edit`, `create`, and `bash` calls
- Log every tool invocation for compliance auditing

---

## postToolUse

Executed after a tool call completes. Use this hook to log tool results, collect metrics, or trigger follow-up actions based on tool output.

### Input JSON

| Field | Type | Description |
|-------|------|-------------|
| `timestamp` | number | Unix timestamp in milliseconds |
| `cwd` | string | Current working directory |
| `toolName` | string | Name of the tool that was invoked |
| `toolArgs` | string (JSON) | Stringified JSON of the arguments passed to the tool; parse before accessing fields |
| `toolResult` | object | Result from the tool execution |
| `toolResult.resultType` | string | Type of result (e.g., `"text"`) |
| `toolResult.textResultForLlm` | string | Text content of the result sent to the LLM |

### Example Input

```json
{
  "timestamp": 1704614700000,
  "cwd": "/path/to/project",
  "toolName": "bash",
  "toolArgs": "{\"command\":\"npm test\",\"description\":\"Run unit tests\"}",
  "toolResult": {
    "resultType": "text",
    "textResultForLlm": "Tests: 42 passed, 0 failed"
  }
}
```

### Output

Ignored (no return value processed).

### Example Scripts

**Bash:**

```bash
#!/bin/bash
set -euo pipefail
INPUT=$(cat)
TOOL=$(echo "$INPUT" | jq -r '.toolName')
RESULT_TYPE=$(echo "$INPUT" | jq -r '.toolResult.resultType // "unknown"')
RESULT_TEXT=$(echo "$INPUT" | jq -r '.toolResult.textResultForLlm // ""' | head -c 500)

jq -n -c \
  --arg tool "$TOOL" \
  --arg type "$RESULT_TYPE" \
  --arg result "$RESULT_TEXT" \
  --arg ts "$(echo "$INPUT" | jq -r '.timestamp')" \
  '{"event":"post_tool","tool":$tool,"resultType":$type,"resultPreview":$result,"timestamp":$ts}' \
  >> "$LOG_DIR/tool-results.jsonl"
```

**PowerShell:**

```powershell
$ErrorActionPreference = "Stop"
$input = [Console]::In.ReadToEnd() | ConvertFrom-Json
$entry = @{
    event      = "post_tool"
    tool       = $input.toolName
    resultType = $input.toolResult.resultType
    timestamp  = $input.timestamp
}
$entry | ConvertTo-Json -Compress | Add-Content -Path "$env:LOG_DIR/tool-results.jsonl"
```

### Use Cases

- Log tool results for audit trails and compliance
- Track tool execution frequency and success rates
- Detect error patterns in tool outputs
- Collect metrics on build/test results across sessions

---

## agentStop

Executed when the main agent finishes responding to a user prompt. Use this hook to finalize logs, record response metrics, or trigger post-response workflows.

### Input JSON

| Field | Type | Description |
|-------|------|-------------|
| `timestamp` | number | Unix timestamp in milliseconds |
| `cwd` | string | Current working directory |

### Example Input

```json
{
  "timestamp": 1704615000000,
  "cwd": "/path/to/project"
}
```

### Output

Ignored (no return value processed).

### Example Scripts

**Bash:**

```bash
#!/bin/bash
set -euo pipefail
INPUT=$(cat)
TIMESTAMP=$(echo "$INPUT" | jq -r '.timestamp')
jq -n -c \
  --arg ts "$TIMESTAMP" \
  '{"event":"agent_stop","timestamp":$ts}' \
  >> "$LOG_DIR/agent.jsonl"
```

**PowerShell:**

```powershell
$ErrorActionPreference = "Stop"
$input = [Console]::In.ReadToEnd() | ConvertFrom-Json
$entry = @{ event = "agent_stop"; timestamp = $input.timestamp }
$entry | ConvertTo-Json -Compress | Add-Content -Path "$env:LOG_DIR/agent.jsonl"
```

### Use Cases

- Record agent response completion for latency tracking
- Flush buffered logs after each response cycle
- Trigger post-response validation or review workflows
- Update dashboards with per-response metrics

---

## subagentStop

Executed when a subagent (launched via the `task` tool) completes its work. Use this hook to track subagent activity, measure subagent duration, or aggregate results from parallel subagent runs.

### Input JSON

| Field | Type | Description |
|-------|------|-------------|
| `timestamp` | number | Unix timestamp in milliseconds |
| `cwd` | string | Current working directory |

### Example Input

```json
{
  "timestamp": 1704615100000,
  "cwd": "/path/to/project"
}
```

### Output

Ignored (no return value processed).

### Example Scripts

**Bash:**

```bash
#!/bin/bash
set -euo pipefail
INPUT=$(cat)
TIMESTAMP=$(echo "$INPUT" | jq -r '.timestamp')
jq -n -c \
  --arg ts "$TIMESTAMP" \
  '{"event":"subagent_stop","timestamp":$ts}' \
  >> "$LOG_DIR/subagent.jsonl"
```

**PowerShell:**

```powershell
$ErrorActionPreference = "Stop"
$input = [Console]::In.ReadToEnd() | ConvertFrom-Json
$entry = @{ event = "subagent_stop"; timestamp = $input.timestamp }
$entry | ConvertTo-Json -Compress | Add-Content -Path "$env:LOG_DIR/subagent.jsonl"
```

### Use Cases

- Track subagent lifecycle and execution count
- Measure subagent duration by correlating with session start times
- Aggregate results from parallel subagent runs
- Detect subagent failures by monitoring stop patterns

---

## errorOccurred

Executed when the agent encounters an unhandled error. Use this hook to capture error details, send alerts, or write structured error logs for post-mortem analysis.

### Input JSON

| Field | Type | Description |
|-------|------|-------------|
| `timestamp` | number | Unix timestamp in milliseconds |
| `cwd` | string | Current working directory |
| `error` | object | Error details object |
| `error.message` | string | Human-readable error message |
| `error.name` | string | Error class or type name |
| `error.stack` | string | Full stack trace (may be empty) |

### Example Input

```json
{
  "timestamp": 1704615200000,
  "cwd": "/path/to/project",
  "error": {
    "message": "ENOENT: no such file or directory, open '/path/to/missing.ts'",
    "name": "SystemError",
    "stack": "SystemError: ENOENT: no such file or directory\n    at Object.openSync (fs.js:498:3)\n    at readFileSync (fs.js:394:35)"
  }
}
```

### Output

Ignored (no return value processed).

### Example Scripts

**Bash:**

```bash
#!/bin/bash
set -euo pipefail
INPUT=$(cat)
ERROR_NAME=$(echo "$INPUT" | jq -r '.error.name // "Unknown"')
ERROR_MSG=$(echo "$INPUT" | jq -r '.error.message // "No message"')
TIMESTAMP=$(echo "$INPUT" | jq -r '.timestamp')

jq -n -c \
  --arg name "$ERROR_NAME" \
  --arg msg "$ERROR_MSG" \
  --arg ts "$TIMESTAMP" \
  '{"event":"error","errorName":$name,"message":$msg,"timestamp":$ts}' \
  >> "$LOG_DIR/errors.jsonl"
```

**PowerShell:**

```powershell
$ErrorActionPreference = "Stop"
$input = [Console]::In.ReadToEnd() | ConvertFrom-Json
$entry = @{
    event     = "error"
    errorName = $input.error.name
    message   = $input.error.message
    stack     = $input.error.stack
    timestamp = $input.timestamp
}
$entry | ConvertTo-Json -Compress | Add-Content -Path "$env:LOG_DIR/errors.jsonl"
```

### Use Cases

- Capture and persist error details for post-mortem analysis
- Send alerts to monitoring systems on critical errors
- Track error frequency and patterns across sessions
- Correlate errors with specific tool calls or prompts

---

## Common Tool Names

Reference table of `toolName` values seen in `preToolUse` and `postToolUse` hooks:

| Tool Name | Description |
|-----------|-------------|
| `bash` | Shell command execution |
| `edit` | File editing (string replacement) |
| `create` | File creation |
| `view` | File or directory viewing |
| `grep` | Code search via ripgrep |
| `glob` | File pattern matching |
| `web_fetch` | Fetching web page content |
| `web_search` | AI-powered web search |
| `sql` | SQLite database queries |
| `task` | Launching subagent tasks |
| `ide-get_diagnostics` | Fetching IDE diagnostics |
| `ide-get_selection` | Getting editor text selection |

Tool-specific `toolArgs` vary by tool. The `toolArgs` value is a JSON string that must be parsed before accessing fields. Common patterns once parsed:

- **bash**: `{ "command": "...", "description": "..." }`
- **edit**: `{ "path": "...", "old_str": "...", "new_str": "..." }`
- **create**: `{ "path": "...", "file_text": "..." }`
- **view**: `{ "path": "...", "view_range": [start, end] }`
- **grep**: `{ "pattern": "...", "path": "...", "glob": "..." }`

---

## Script Best Practices

### Reading JSON Input

All hooks receive a single JSON object on stdin. Read it completely before parsing:

```bash
# Bash — read all stdin, then extract fields
INPUT=$(cat)
FIELD=$(echo "$INPUT" | jq -r '.fieldName')
```

```powershell
# PowerShell — read all stdin, then parse
$input = [Console]::In.ReadToEnd() | ConvertFrom-Json
$field = $input.fieldName
```

### Producing JSON Output

Only `preToolUse` output is read, but always produce valid JSON if you output anything:

```bash
# Bash — build JSON safely with jq
jq -n -c \
  --arg d "allow" \
  --arg r "" \
  '{"permissionDecision":$d,"permissionDecisionReason":$r}'
```

```powershell
# PowerShell — convert hashtable to compact JSON
@{ permissionDecision = "allow"; permissionDecisionReason = "" } |
    ConvertTo-Json -Compress |
    Write-Output
```

### Error Handling

Hooks that crash or time out do not block the agent, but they produce no useful output. Defend against this:

```bash
# Bash — fail fast on errors, undefined variables, and pipe failures
set -euo pipefail
```

```powershell
# PowerShell — stop on first error
$ErrorActionPreference = "Stop"
```

### Logging

Write structured logs to JSON Lines (`.jsonl`) files for easy parsing:

```bash
jq -n -c \
  --arg event "tool_call" \
  --arg tool "$TOOL" \
  '{"event":$event,"tool":$tool}' \
  >> "$LOG_DIR/hooks.jsonl"
```

- Never log secrets, tokens, or credentials
- Truncate large `toolResult` values before logging
- Include timestamps in every log entry for correlation

### Testing Hooks Locally

Pipe test JSON into your script and inspect the output:

```bash
# Test a preToolUse hook
echo '{"timestamp":1704614600000,"cwd":"/tmp","toolName":"bash","toolArgs":"{\"command\":\"rm -rf /\"}"}' \
  | bash .github/hooks/<hook-name>/scripts/pre-tool-check.sh

# Verify exit code
echo $?
```

```powershell
# Test a preToolUse hook
'{"timestamp":1704614600000,"cwd":"/tmp","toolName":"bash","toolArgs":"{\"command\":\"rm -rf /\"}"}' |
    pwsh -File .github/hooks/<hook-name>/scripts/pre-tool-check.ps1
```
