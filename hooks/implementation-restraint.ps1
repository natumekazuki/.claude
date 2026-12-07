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

$restraintContext = 'Use ~/.claude/CLAUDE.md in the OS user home (not the workspace or CLAUDE_CONFIG_DIR) for permissions and task-specific routes. Use WithMate Session/Subagent tools instead of provider-native subagents. Before editing, read the repo''s design philosophy, implementation/UI rules, and a reference file; digest the philosophy behind user examples instead of taking them literally, apply it across your Session''s owned scope, and accumulate enduring app philosophy in canonical repo docs. Do not add unrequested guards, restrictions, or extra UI copy; trim them from git diff before committing.'

$restraintResponse = @{
    hookSpecificOutput = @{
        hookEventName = $restraintEvent
        additionalContext = $restraintContext
    }
} | ConvertTo-Json -Depth 3 -Compress
[Console]::Out.WriteLine($restraintResponse)
