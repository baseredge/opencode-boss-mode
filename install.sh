#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://raw.githubusercontent.com/baseredge/opencode-boss-mode/main"

echo "🔧 Installing Boss Mode for OpenCode..."

# 1. Create directories
mkdir -p .opencode/agents
mkdir -p docs/plans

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
    dest=".opencode/agents/$agent"
    if curl -sfL "$url" -o "$dest"; then
        echo "  ✓ Copied $agent"
    else
        echo "  ⚠ Failed to download $agent" >&2
    fi
done

# 3. Create AGENTS.md if not exists
if [ ! -f AGENTS.md ]; then
    if curl -sfL "$REPO_URL/templates/AGENTS.md" -o AGENTS.md; then
        echo '  ✓ Created AGENTS.md'
    else
        echo '  ⚠ Failed to download AGENTS.md' >&2
    fi
else
    echo '  - AGENTS.md already exists, skipped'
fi

# 4. Update opencode.json
if [ -f opencode.json ]; then
    # Check if instructions already has AGENTS.md
    if grep -q '"AGENTS.md"' opencode.json 2>/dev/null; then
        echo '  - opencode.json already has instructions, skipped'
    else
        echo '  ⚠ Please manually add "instructions": ["AGENTS.md"] to opencode.json'
    fi
elif [ -f opencode.jsonc ]; then
    echo '  ⚠ Please manually add "instructions": ["AGENTS.md"] to opencode.jsonc'
else
    cat > opencode.json << EOF
{
  "\$schema": "https://opencode.ai/config.json",
  "instructions": ["AGENTS.md"],
  "default_agent": "build"
}
EOF
    echo '  ✓ Created opencode.json'
fi

echo ""
echo "✅ Boss Mode installed!"
echo "Next steps:"
echo "  1. Restart OpenCode to load new agents"
echo "  2. Start a task: @boss [your feature description]"
echo "  3. Or set boss as default_agent in opencode.json"