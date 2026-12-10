#!/bin/bash

# ============================================================================
# Hook: Pre-Tool Use Check
# Validates tool executions against security policies
# ============================================================================

set -euo pipefail

# Requires: jq for JSON processing
if ! command -v jq &>/dev/null; then
    echo "Error: jq is required but not installed" >&2
    exit 1
fi

INPUT=$(cat)

TOOL_NAME=$(echo "$INPUT" | jq -r '.toolName // empty')
TOOL_ARGS=$(echo "$INPUT" | jq -c '.toolArgs // {}')

deny_with_reason() {
    local reason="$1"
    jq -nc --arg reason "$reason" \
        '{permissionDecision: "deny", permissionDecisionReason: $reason}'
    exit 0
}

# Block dangerous bash commands
if [[ "$TOOL_NAME" == "bash" ]]; then
    COMMAND=$(echo "$TOOL_ARGS" | jq -r '.command // empty')

    if echo "$COMMAND" | grep -qE "rm -rf /|sudo|mkfs|format|DROP TABLE"; then
        deny_with_reason "Blocked: dangerous command pattern detected"
    fi
fi

# Restrict file edits to specific directories
if [[ "$TOOL_NAME" == "edit" || "$TOOL_NAME" == "create" ]]; then
    FILE_PATH=$(echo "$TOOL_ARGS" | jq -r '.path // empty')

    if [[ -n "$FILE_PATH" && ! "$FILE_PATH" =~ ^(src/|test/|docs/) ]]; then
        deny_with_reason "Edits restricted to src/, test/, and docs/ directories"
    fi
fi

# Allow all other tool executions
exit 0
