# OpenCode Boss Mode 🧠

> **7-stage workflow pipeline for OpenCode: plan → reuse → dispatch → test → review → docs → deliver with directory standards**

Boss Mode turns OpenCode into a disciplined engineering workflow. Instead of jumping straight into coding, it forces a structured pipeline that catches mistakes early and keeps your project clean.

## Features

- **7-Stage Pipeline** — necessity check → directory blueprint → write plan → check reuse → dispatch subagents → test loop → forced review → auto-docs → delivery
- **11 Specialized Agents** — boss (orchestrator) + api-clone, api-server, reverse (API work), db, browser, frontend (implementation), review (code review), test (test execution), docs (documentation), ops (deployment)
- **Directory Standards** — keeps your project root clean with 10 iron rules for file placement
- **Quality Gates** — no skipping: plan must be written, reuse must be checked, review must pass, docs must be updated

## Installation

### Windows (PowerShell)

```powershell
# In your OpenCode project root:
irm https://raw.githubusercontent.com/baseredge/opencode-boss-mode/main/install.ps1 | iex
```

### Mac / Linux

```bash
# In your OpenCode project root:
curl -fsSL https://raw.githubusercontent.com/baseredge/opencode-boss-mode/main/install.sh | bash
```

### Manual

1. Copy `agents/*.md` to your project `.opencode/agents/`
2. Copy `templates/AGENTS.md` to your project root
3. Add `"instructions": ["AGENTS.md"]` to your `opencode.json`
4. Create `docs/plans/` directory

## Usage

Switch to **Boss Mode** when starting a non-trivial feature:

```
@boss I need to add a user registration API with database storage
```

The boss will:
1. Check if this is trivial (typo fix → skip plan)
2. Plan directory layout for new files
3. Write a plan to `docs/plans/`
4. Ask you to confirm → then dispatch subagents
5. Force testing + review before delivery

## Architecture

```
opencode-boss-mode/
├── agents/                          # 11 agent definitions
│   ├── boss.md          (primary)   # Workflow orchestrator
│   ├── api-clone.md     (subagent)  # External API client cloning
│   ├── api-server.md    (subagent)  # Internal API endpoints
│   ├── reverse.md       (subagent)  # JS reverse engineering
│   ├── db.md            (subagent)  # Database schema & queries
│   ├── browser.md       (subagent)  # Browser automation
│   ├── frontend.md      (subagent)  # Frontend UI/UX
│   ├── test.md          (subagent)  # Test execution
│   ├── review.md        (subagent)  # Code review
│   ├── docs.md          (subagent)  # Documentation
│   └── ops.md           (subagent)  # Build & deploy
├── templates/                       # Project bootstrap templates
│   ├── AGENTS.md                    # Project-level AI instructions
│   └── opencode.json                # Base OpenCode config
├── install.ps1                      # Windows install script
├── install.sh                       # Mac/Linux install script
└── README.md                        # This file
```

## Requirements

- [OpenCode](https://opencode.ai) — the only supported platform

## How It's Different

Other AI coding assistants jump straight to code. Boss Mode enforces:

| Aspect | Default AI | Boss Mode |
|--------|-----------|-----------|
| **Before coding** | Starts writing | Writes a plan first |
| **Code reuse** | May rewrite existing code | Searches project first |
| **Testing** | Optional | Mandatory loop |
| **Code review** | None | Forced per delivery |
| **Directory** | Files scattered | Standards enforced |
| **Documentation** | None | Auto-maintained |

## Customization

The `AGENTS.md` template in your project root is the single source of truth for directory standards. Edit it to match your project's conventions. When standards change, `@docs` can propagate updates across all agent prompts.

## License

MIT
