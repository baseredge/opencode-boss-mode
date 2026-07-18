#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://raw.githubusercontent.com/baseredge/opencode-boss-mode/main"

# Parse args
GLOBAL=false
DEFAULT_AGENT="boss"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --global|-g)
            GLOBAL=true
            shift
            ;;
        --default-agent)
            DEFAULT_AGENT="$2"
            shift 2
            ;;
        --help|-h)
            echo "Usage: install.sh [--global] [--default-agent <name>]"
            echo ""
            echo "  --global, -g        Install to ~/.config/opencode/agents/ (all projects)"
            echo "  --default-agent     Set default_agent (default: boss)"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: install.sh [--global] [--default-agent <name>]"
            exit 1
            ;;
    esac
done

echo "🔧 Installing Boss Mode for OpenCode..."

if [ "$GLOBAL" = true ]; then
    AGENT_DIR="${HOME}/.config/opencode/agents"
    echo "  📍 Installing to GLOBAL directory: $AGENT_DIR"
else
    AGENT_DIR=".opencode/agents"
    echo "  📍 Installing to PROJECT directory: $AGENT_DIR"
fi

# 1. Create agent directory
mkdir -p "$AGENT_DIR"

# 2. Download agents
AGENTS=(
    boss.md
    api-clone.md
    api-server.md
    reverse.md
    db.md
    browser.md
    frontend.md
    test.md
    review.md
    docs.md
    ops.md
)

for agent in "${AGENTS[@]}"; do
    url="$REPO_URL/agents/$agent"
    dest="$AGENT_DIR/$agent"
    if curl -sfL "$url" -o "$dest"; then
        echo "  ✓ Copied $agent"
    else
        echo "  ⚠ Failed to download $agent" >&2
    fi
done

# 3. AGENTS.md + docs/plans — only for project install
if [ "$GLOBAL" = false ]; then
    mkdir -p docs/plans

    if [ ! -f AGENTS.md ]; then
        if curl -sfL "$REPO_URL/templates/AGENTS.md" -o AGENTS.md; then
            echo '  ✓ Created AGENTS.md'
        else
            echo '  ⚠ Failed to download AGENTS.md' >&2
        fi
    else
        echo '  - AGENTS.md already exists, skipped'
    fi
else
    echo '  - Skipped AGENTS.md (global install, no project root)'
fi

# 4. Update opencode.json
JSON_UPDATED=false

if [ -f opencode.json ]; then
    # Use python3 to safely modify JSON
    if command -v python3 &>/dev/null; then
        python3 -c "
import json, sys
with open('opencode.json', 'r', encoding='utf-8') as f:
    cfg = json.load(f)
changed = False
if not $GLOBAL and 'instructions' not in cfg:
    cfg['instructions'] = ['AGENTS.md']
    changed = True
if cfg.get('default_agent') != '$DEFAULT_AGENT':
    cfg['default_agent'] = '$DEFAULT_AGENT'
    changed = True
if changed:
    with open('opencode.json', 'w', encoding='utf-8') as f:
        json.dump(cfg, f, indent=2, ensure_ascii=False)
    print('UPDATED')
else:
    print('SKIPPED')
" && {
        result=$(python3 -c "
import json
with open('opencode.json', 'r', encoding='utf-8') as f:
    cfg = json.load(f)
print(f\"  ✓ default_agent: {cfg.get('default_agent', '?')}, instructions: {cfg.get('instructions', '?')}\")
")
        echo "$result"
    } || echo "  ⚠ Failed to update opencode.json"
else
    echo '  ⚠ opencode.json exists but python3 not found. Manually add:'
    echo "     \"default_agent\": \"$DEFAULT_AGENT\""
    [ "$GLOBAL" = false ] && echo '     "instructions": ["AGENTS.md"]'
fi

elif [ -f opencode.jsonc ]; then
    echo "  ⚠ Found opencode.jsonc — manually add:"
    [ "$GLOBAL" = false ] && echo '     "instructions": ["AGENTS.md"]'
    echo "     \"default_agent\": \"$DEFAULT_AGENT\""
else
    # Create default opencode.json
    cat > opencode.json << EOF
{
  "\$schema": "https://opencode.ai/config.json",
  "instructions": ["AGENTS.md"],
  "default_agent": "$DEFAULT_AGENT"
}
EOF
    echo "  ✓ Created opencode.json (default_agent: $DEFAULT_AGENT)"
fi

echo ""
echo "✅ Boss Mode installed!"
if [ "$GLOBAL" = true ]; then
    echo "  → Boss Mode is now available in ALL your OpenCode projects"
else
    echo "  → Boss Mode is available in this project"
fi
echo "  → Restart OpenCode, then select 'boss' from the mode selector"
echo ""
echo "💡 Tip: Switch modes via Ctrl+K , Ctrl+M or click the mode name in the status bar"
