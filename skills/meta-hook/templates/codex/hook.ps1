# ============================================================================
# Hook: Pre-Tool Use Check
# Validates tool executions against security policies
# ============================================================================

$ErrorActionPreference = "Stop"

function Deny-WithReason {
    param(
        [Parameter(Mandatory)]
        [string]$Reason
    )

    @{
        permissionDecision       = "deny"
        permissionDecisionReason = $Reason
    } | ConvertTo-Json -Compress

    exit 0
}

try {
    $InputJson = [Console]::In.ReadToEnd() | ConvertFrom-Json

    $ToolName = $InputJson.toolName

    $RawToolArgs = $InputJson.toolArgs
    if (-not $RawToolArgs -or [string]::IsNullOrWhiteSpace($RawToolArgs)) {
        $ToolArgs = @{}
    } else {
        try {
            $ToolArgs = $RawToolArgs | ConvertFrom-Json
        } catch {
            Deny-WithReason -Reason "Blocked: toolArgs contains invalid JSON — $($_.Exception.Message)"
        }
    }

    # Block dangerous shell commands
    if ($ToolName -eq "Bash") {
        $Command = $ToolArgs.command
        if ($Command -match "rm -rf /|sudo|mkfs|format|DROP TABLE") {
            Deny-WithReason -Reason "Blocked: dangerous command pattern detected"
        }
    }

    # Restrict file edits to specific directories
    if ($ToolName -eq "edit" -or $ToolName -eq "create") {
        $FilePath = $ToolArgs.path
        if ($FilePath -and $FilePath -notmatch "^(src/|test/|docs/)") {
            Deny-WithReason -Reason "Edits restricted to src/, test/, and docs/ directories"
        }
    }

    # Allow all other tool executions
    exit 0
} catch {
    [Console]::Error.WriteLine("Hook error: $($_.Exception.Message)")
    exit 0
}
