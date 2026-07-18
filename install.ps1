<#
.SYNOPSIS
    Install Boss Mode agents into OpenCode.
.DESCRIPTION
    Copies agent files and sets up AGENTS.md + opencode.json.
    Use -Global to install to ~/.config/opencode/agents/ (all projects).
    By default installs to .opencode/agents/ (current project only).
    Sets default_agent to "boss" so you see Boss Mode in the mode selector.
.PARAMETER Global
    Install to global agent directory (~/.config/opencode/agents/).
    All OpenCode projects will see the boss mode.
.PARAMETER DefaultAgent
    Set the default_agent in opencode.json (default: "boss").
    Use "build" or "plan" to keep the original default.
#>

param(
    [switch]$Global,
    [string]$DefaultAgent = "boss"
)

$ErrorActionPreference = 'Stop'
$RepoUrl = 'https://raw.githubusercontent.com/baseredge/opencode-boss-mode/main'

Write-Host "🔧 Installing Boss Mode for OpenCode..." -ForegroundColor Cyan

# Determine install targets
if ($Global) {
    $agentDir = "$env:USERPROFILE\.config\opencode\agents"
    Write-Host "  📍 Installing to GLOBAL directory: $agentDir" -ForegroundColor Yellow
} else {
    $agentDir = '.opencode/agents'
    Write-Host "  📍 Installing to PROJECT directory: $agentDir" -ForegroundColor Yellow
}

# 1. Create agent directory
if (-not (Test-Path $agentDir)) {
    New-Item -ItemType Directory -Path $agentDir -Force | Out-Null
    Write-Host "  ✓ Created $agentDir"
}

# 2. Download and install agents
$agents = @(
    'boss.md',
    'api-clone.md',
    'api-server.md',
    'reverse.md',
    'db.md',
    'browser.md',
    'frontend.md',
    'test.md',
    'review.md',
    'docs.md',
    'ops.md'
)

foreach ($agent in $agents) {
    $url = "$RepoUrl/agents/$agent"
    $dest = Join-Path $agentDir $agent
    try {
        Invoke-WebRequest -Uri $url -OutFile $dest -ErrorAction Stop
        Write-Host "  ✓ Copied $agent"
    } catch {
        Write-Warning "  ⚠ Failed to download $agent : $_"
    }
}

# 3. AGENTS.md — only for project install (global doesn't need it)
if (-not $Global) {
    $planDir = 'docs/plans'
    if (-not (Test-Path $planDir)) {
        New-Item -ItemType Directory -Path $planDir -Force | Out-Null
        Write-Host "  ✓ Created $planDir"
    }

    if (-not (Test-Path 'AGENTS.md')) {
        try {
            Invoke-WebRequest -Uri "$RepoUrl/templates/AGENTS.md" -OutFile 'AGENTS.md' -ErrorAction Stop
            Write-Host '  ✓ Created AGENTS.md'
        } catch {
            Write-Warning "  ⚠ Failed to download AGENTS.md : $_"
        }
    } else {
        Write-Host '  - AGENTS.md already exists, skipped'
    }
} else {
    Write-Host '  - Skipped AGENTS.md (global install, no project root)'
}

# 4. Update opencode.json (set instructions + default_agent)
$configPath = 'opencode.json'
$configPathc = 'opencode.jsonc'

if (Test-Path $configPath) {
    $config = Get-Content $configPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $changed = $false

    if (-not $Global -and (-not $config.instructions)) {
        $config | Add-Member -NotePropertyName 'instructions' -NotePropertyValue @('AGENTS.md') -Force
        $changed = $true
        Write-Host '  ✓ Added instructions to opencode.json'
    }

    if ($config.default_agent -ne $DefaultAgent) {
        $config | Add-Member -NotePropertyName 'default_agent' -NotePropertyValue $DefaultAgent -Force
        $changed = $true
        Write-Host "  ✓ Set default_agent to '$DefaultAgent' in opencode.json"
    }

    if ($changed) {
        $config | ConvertTo-Json -Depth 10 | Set-Content $configPath -Encoding UTF8
    } else {
        Write-Host '  - opencode.json already configured, skipped'
    }
} elseif (Test-Path $configPathc) {
    Write-Host "  ⚠ Found opencode.jsonc — please manually add these fields:"
    if (-not $Global) {
        Write-Host '      "instructions": ["AGENTS.md"]'
    }
    Write-Host "      "default_agent": "$DefaultAgent""
} else {
    # Create default opencode.json
    $default = @{
        '$schema' = 'https://opencode.ai/config.json'
        instructions = @('AGENTS.md')
        default_agent = $DefaultAgent
    }
    $default | ConvertTo-Json -Depth 10 | Set-Content $configPath -Encoding UTF8
    Write-Host "  ✓ Created opencode.json (default_agent: $DefaultAgent)"
}

Write-Host "`n✅ Boss Mode installed!" -ForegroundColor Green

if ($Global) {
    Write-Host "  → Boss Mode is now available in ALL your OpenCode projects"
    Write-Host "  → Restart OpenCode, then select 'boss' from the mode selector"
} else {
    Write-Host "  → Boss Mode is available in this project"
    Write-Host "  → Restart OpenCode, then select 'boss' from the mode selector"
}
Write-Host "`n💡 Tip: To switch between modes, click the mode name in the status bar"
Write-Host "   or use the Ctrl+K , Ctrl+M shortcut"
