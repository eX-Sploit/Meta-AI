# Hooks

Codex hooks are configured in `.codex/hooks.json`. Hook scripts live under `.codex/hooks/`.

## When To Use

- The user asks to create or update hooks.
- A script should run during a Codex lifecycle event.
- The repository needs prompt checks, session logging, compact preparation, tool-use checks, or subagent bookkeeping.

## Config Shape

Use this structure in `.codex/hooks.json`:

```json
{
  "hooks": {
    "UserPromptSubmit": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "pwsh -NoProfile -NonInteractive -ExecutionPolicy Bypass -File \"$(git rev-parse --show-toplevel)/.codex/hooks/example.ps1\"",
            "commandWindows": "pwsh -NoProfile -NonInteractive -ExecutionPolicy Bypass -File \"$(git rev-parse --show-toplevel)/.codex/hooks/example.ps1\"",
            "timeout": 30,
            "statusMessage": "Running example hook"
          }
        ]
      }
    ]
  }
}
```

## Events

- `SessionStart`: startup, resume, clear, or compact.
- `UserPromptSubmit`: every submitted user prompt.
- `PreToolUse` and `PostToolUse`: around tool calls. Use `matcher` for specific tool names when needed.
- `PreCompact` and `PostCompact`: manual or automatic compaction.
- `SubagentStart` and `SubagentStop`: subagent lifecycle.
- `Stop`: end of a turn.

## Rules

- Prefer git-root-based paths using `$(git rev-parse --show-toplevel)`.
- Use `.codex/hooks/` for hook scripts and support files.
- Keep related hook families in clearly named subdirectories under `.codex/hooks/`.
- Prefer PowerShell hook scripts so the same `.ps1` implementation runs on Linux and Windows.
- Keep `command` and `commandWindows` pointed at the same `.ps1` hook when cross-platform behavior is required.
- Keep timeouts explicit with `timeout`.
- Register hooks only in `.codex/hooks.json`; keep hook scripts under `.codex/hooks/`.
- Validate `.codex/hooks.json` after editing.
- Avoid undocumented or legacy event names such as `sessionStart`, `sessionEnd`, `userPromptSubmitted`, `agentStop`, or `errorOccurred`.

Use the [Codex hook configuration](../../templates/codex/hooks.json) and
[PowerShell script template](../../templates/codex/hook.ps1) when scaffolding.

## Validation

- Parse hook JSON and verify that configured events and fields are supported.
- Confirm referenced scripts exist and commands resolve from the repository root.
- Parse PowerShell scripts and pipe representative JSON input through them.
- Exercise allow, deny, malformed-input, and failure paths for policy hooks.
- Confirm stdout contains only the host's expected response and diagnostics do
  not expose credentials, tokens, environment contents, or full tool arguments.
- Verify explicit timeouts and test on supported operating systems when practical.
- Report checks that cannot run rather than claiming the hook works.

See [hook-patterns.md](hook-patterns.md) for logging, governance, notifications,
cost tracking, and explicitly opted-in automation patterns.
