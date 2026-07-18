<#
.SYNOPSIS
    Install Boss Mode agents into an OpenCode project.
.DESCRIPTION
    Copies agent files to .opencode/agents/, creates AGENTS.md,
    docs/plans/ directory, and updates opencode.json.
#>

$ErrorActionPreference = 'Stop'
$RepoUrl = 'https://raw.githubusercontent.com/baseredge/opencode-boss-mode/main'

Write-Host "🔧 Installing Boss Mode for OpenCode..." -ForegroundColor Cyan

# 1. Create directories
$agentDir = '.opencode/agents'
$planDir = 'docs/plans'
$templateDir = '.opencode/templates'  # temp download cache

if (-not (Test-Path $agentDir)) {
    New-Item -ItemType Directory -Path $agentDir -Force | Out-Null
    Write-Host "  ✓ Created $agentDir"
}
if (-not (Test-Path $planDir)) {
    New-Item -ItemType Directory -Path $planDir -Force | Out-Null
    Write-Host "  ✓ Created $planDir"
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

# 3. Create AGENTS.md if not exists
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

# 4. Update opencode.json (add instructions field if needed)
$configPath = 'opencode.json'
$configPathc = 'opencode.jsonc'
if (Test-Path $configPath) {
    $config = Get-Content $configPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if (-not $config.instructions) {
        $config | Add-Member -NotePropertyName 'instructions' -NotePropertyValue @('AGENTS.md')
        $config | ConvertTo-Json -Depth 10 | Set-Content $configPath -Encoding UTF8
        Write-Host "  ✓ Updated opencode.json with instructions"
    } else {
        Write-Host '  - opencode.json already has instructions, skipped'
    }
} elseif (Test-Path $configPathc) {
    Write-Host '  - opencode.jsonc found, please manually add "instructions": ["AGENTS.md"]'
} else {
    # Create default opencode.json
    $default = @{
        '$schema' = 'https://opencode.ai/config.json'
        instructions = @('AGENTS.md')
        default_agent = 'build'
    }
    $default | ConvertTo-Json -Depth 10 | Set-Content $configPath -Encoding UTF8
    Write-Host "  ✓ Created opencode.json with instructions"
}

Write-Host "`n✅ Boss Mode installed!" -ForegroundColor Green
Write-Host "Next steps:"
Write-Host "  1. Restart OpenCode to load new agents"
Write-Host "  2. Start a task: @boss [your feature description]"
Write-Host "  3. Or set boss as default_agent in opencode.json"
