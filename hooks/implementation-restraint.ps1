#!/usr/bin/env pwsh

$ErrorActionPreference = 'Stop'
# Windows PowerShell 5.1 reads this UTF-8 BOM file; hook I/O remains UTF-8.
[Console]::InputEncoding = [Text.UTF8Encoding]::new($false)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$restraintInput = [Console]::In.ReadToEnd() | ConvertFrom-Json
$restraintEvent = $restraintInput.hook_event_name
if ($restraintEvent -ne 'SessionStart') {
    throw 'Unsupported hook event.'
}

$restraintContext = 'Use ~/.claude/CLAUDE.md in the OS user home (not the workspace or CLAUDE_CONFIG_DIR) for permissions and task-specific routes. Use WithMate Session/Subagent tools instead of provider-native subagents. Before editing, inspect shared mechanisms, sibling call sites, and the existing design baseline in code; align related places consistently without inventing ad-hoc patterns or silently substituting explicit user instructions; do not add unrequested guards, restrictions, repo doc prose, or extra UI copy, and trim them from git diff before committing.'

$restraintResponse = @{
    hookSpecificOutput = @{
        hookEventName = $restraintEvent
        additionalContext = $restraintContext
    }
} | ConvertTo-Json -Depth 3 -Compress
[Console]::Out.WriteLine($restraintResponse)
