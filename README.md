# OpenCode Boss Mode 🧠

> **7-stage workflow pipeline for OpenCode: plan → reuse → dispatch → test → review → docs → deliver with directory standards**

Boss Mode turns OpenCode into a disciplined engineering workflow. Instead of jumping straight into coding, it forces a structured pipeline that catches mistakes early and keeps your project clean.

## Features

- **7-Stage Pipeline** — necessity check → directory blueprint → write plan → check reuse → dispatch subagents → test loop → forced review → auto-docs → delivery
- **11 Specialized Agents** — boss (orchestrator) + api-clone, api-server, reverse (API work), db, browser, frontend (implementation), review (code review), test (test execution), docs (documentation), ops (deployment)
- **Directory Standards** — keeps your project root clean with 10 iron rules for file placement
- **Quality Gates** — no skipping: plan must be written, reuse must be checked, review must pass, docs must be updated

## Installation

### Option 1: Global (recommended — all projects)

```powershell
# Windows (PowerShell 5.1+)
irm https://raw.githubusercontent.com/baseredge/opencode-boss-mode/main/install.ps1 | iex
```

```bash
# Mac / Linux
curl -fsSL https://raw.githubusercontent.com/baseredge/opencode-boss-mode/main/install.sh | bash
```

After restarting OpenCode, **boss** will appear in the mode selector alongside **build** and **plan**.

### Option 2: Per-project only

```powershell
# Windows — install to current project only
irm https://raw.githubusercontent.com/baseredge/opencode-boss-mode/main/install.ps1 | iex
```

```bash
# Mac / Linux — install to current project only
curl -fsSL https://raw.githubusercontent.com/baseredge/opencode-boss-mode/main/install.sh | bash
```

### Option 3: Manual

1. Copy `agents/*.md` to `~/.config/opencode/agents/` (global) or `.opencode/agents/` (project)
2. Copy `templates/AGENTS.md` to your project root
3. Add to `opencode.json`:
   ```json
   {
     "instructions": ["AGENTS.md"],
     "default_agent": "boss"
   }
   ```

### Option 4: With custom default agent

```powershell
# Keep build as the default, but boss is still available in the mode selector
irm https://.../install.ps1 | iex     # then manually keep default_agent: "build"
```

## Usage

After installing, restart OpenCode. You'll see **boss** in the mode selector (bottom of the window or via `Ctrl+K, Ctrl+M`).

Select **boss** when starting a non-trivial feature:

```
@boss I need to add a user registration API with database storage
```

The boss will:
1. Check if this is trivial (typo fix → skip plan)
2. Plan directory layout for new files
3. Write a plan to `docs/plans/`
4. Ask you to confirm → then dispatch subagents
5. Force testing + review before delivery

### Subagents

Type `@` in the chat to see all available subagents:
- `@api-clone` — External API client (requires packet capture)
- `@api-server` — Internal API endpoints
- `@reverse` — JS reverse engineering / signature cracking
- `@db` — Database schema & queries
- `@browser` — Browser automation (DrissionPage, Playwright, CDP)
- `@frontend` — Frontend UI/UX
- `@test` — Run tests (auto-dispatched by boss)
- `@review` — Code review (auto-dispatched by boss)
- `@docs` — Documentation (auto-dispatched by boss)
- `@ops` — Build & deploy scripts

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

- [OpenCode](https://opencode.ai) — Desktop or CLI, any version with agent support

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

- **AGENTS.md** in your project root is the single source of truth for directory standards. Edit it to match your project's conventions.
- Each agent prompt can be customized by editing the `.md` files in `~/.config/opencode/agents/` or `.opencode/agents/`.
- When standards change, `@docs` can propagate updates across all agent prompts.

## License

MIT
