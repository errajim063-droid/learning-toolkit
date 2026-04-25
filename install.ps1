#Requires -Version 5.1
<#
.SYNOPSIS
    Installs learning-toolkit into Claude Code (Windows).
.DESCRIPTION
    Copies skill files to ~/.claude/commands/ and merges
    the jargon PostToolUse hook into ~/.claude/settings.json.
#>

$ErrorActionPreference = "Stop"

$claudeDir    = "$env:USERPROFILE\.claude"
$commandsDir  = "$claudeDir\commands"
$settingsFile = "$claudeDir\settings.json"
$scriptDir    = $PSScriptRoot

Write-Host ""
Write-Host "==============================" -ForegroundColor Cyan
Write-Host "  learning-toolkit installer  " -ForegroundColor Cyan
Write-Host "==============================" -ForegroundColor Cyan
Write-Host ""

# ── 1. Ensure ~/.claude/commands exists ───────────────────────────────────────
if (-not (Test-Path $commandsDir)) {
    New-Item -ItemType Directory -Path $commandsDir -Force | Out-Null
}

# ── 2. Copy skill files ───────────────────────────────────────────────────────
Write-Host "Installing skills to $commandsDir ..." -ForegroundColor White
$skills = @("explain-concept.md", "daily-review-card.md", "check-jargon.md")
foreach ($skill in $skills) {
    $src = Join-Path $scriptDir "commands\$skill"
    if (-not (Test-Path $src)) {
        Write-Host "  [MISSING] $src — skipped." -ForegroundColor Red
        continue
    }
    Copy-Item -Path $src -Destination $commandsDir -Force
    Write-Host "  [OK] $skill" -ForegroundColor Green
}

# ── 3. Merge jargon hook into settings.json ───────────────────────────────────
Write-Host ""
Write-Host "Configuring PostToolUse hook in settings.json ..." -ForegroundColor White

# Load or create settings object
if (Test-Path $settingsFile) {
    $raw = Get-Content $settingsFile -Raw -Encoding UTF8
    if ([string]::IsNullOrWhiteSpace($raw)) { $raw = '{}' }
    $settings = $raw | ConvertFrom-Json
} else {
    $settings = [PSCustomObject]@{}
}

# Ensure hooks.PostToolUse path exists
if (-not $settings.PSObject.Properties['hooks']) {
    $settings | Add-Member -NotePropertyName 'hooks' -NotePropertyValue ([PSCustomObject]@{})
}
if (-not $settings.hooks.PSObject.Properties['PostToolUse']) {
    $settings.hooks | Add-Member -NotePropertyName 'PostToolUse' -NotePropertyValue @()
}

# Skip if a Write hook already exists
$existing = $settings.hooks.PostToolUse | Where-Object { $_.matcher -eq 'Write' }
if ($existing) {
    Write-Host "  [SKIP] Write hook already present — not overwritten." -ForegroundColor Yellow
} else {
    # Build prompt string (single-quoted to keep $ARGUMENTS literal)
    $promptText = 'You are a NOTIFY-only technical jargon detector. Never block — always return continue: true.' `
        + "`n`nThe assistant just wrote a file. Here is the hook input:`n" `
        + '$ARGUMENTS' `
        + "`n`nExtract file content from tool_input.content. Scan for technical terms. Check if each term is explained nearby in plain language." `
        + "`n`nReturn valid JSON:`n{`n  " + '"continue": true,' `
        + "`n  " + '"hookSpecificOutput": {' `
        + "`n    " + '"hookEventName": "PostToolUse",' `
        + "`n    " + '"additionalContext": "JARGON SCAN COMPLETE:\n✅ Terms well explained: [list or none]\n⚠️ Terms needing clarification: [term — plain-language definition, or none]"' `
        + "`n  }`n}`n`nAlways set continue: true. Never block."

    $hookEntry = [PSCustomObject]@{
        matcher = 'Write'
        hooks   = @(
            [PSCustomObject]@{
                type          = 'prompt'
                prompt        = $promptText
                timeout       = 45
                statusMessage = 'Scanning for unexplained jargon...'
            }
        )
    }

    # Append to array (PSCustomObject arrays need this approach)
    $list = [System.Collections.Generic.List[object]]::new()
    foreach ($item in $settings.hooks.PostToolUse) { $list.Add($item) }
    $list.Add($hookEntry)
    $settings.hooks.PostToolUse = $list.ToArray()

    $settings | ConvertTo-Json -Depth 10 | Set-Content $settingsFile -Encoding UTF8
    Write-Host "  [OK] Jargon hook added to settings.json." -ForegroundColor Green
}

# ── 4. Done ───────────────────────────────────────────────────────────────────
Write-Host ""
Write-Host "Installation complete!" -ForegroundColor Green
Write-Host ""
Write-Host "Slash commands now available:" -ForegroundColor Cyan
Write-Host "  /explain-concept    — explain any technical concept step by step"
Write-Host "  /daily-review-card  — end-of-day revision card with colour coding"
Write-Host "  /check-jargon       — manual scan for unexplained technical terms"
Write-Host ""
Write-Host "Restart Claude Code (or open /hooks) to activate the jargon hook." -ForegroundColor DarkGray
Write-Host ""
