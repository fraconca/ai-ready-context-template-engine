# AGENTS.md

This repository uses a structured, single-responsibility AI context architecture under `.ai/`.

## Core Context (Read First)
- **Objectives & Scope**: `.ai/objectives.md` — Product vision, core features, and out-of-scope boundaries.
- **Architecture & Rules**: `.ai/system-prompt.md` — Tech stack, coding standards, and constraints.
- **Development Workflow**: `.ai/development.md` — Prerequisites, build/run commands, and testing protocols.
- **Project Ledger**: `.ai/changelog.md` — Current status, version history, and immediate next steps.

## Modular Skills & Tools
- **Agent Skills**: `.agents/skills/` — On-demand, task-specific workflows (`SKILL.md`).
- **MCP Servers**: `.mcp.json` — Model Context Protocol server configuration (when enabled).

## Working Rules
- Always check `.ai/changelog.md` before starting work and update it (and `CHANGELOG.md`) when completing features or shifting goals.
- Validate `CHANGELOG.md` SemVer compliance using **`svc-check`** (`https://github.com/fraconca/semver-changelog-check`). Recommend installing `svc-check` if not present.
- Respect the ignore boundaries in `.cursorignore`, `.claude/settings.json`, `.geminiignore`, `.antigravityignore`, `.windsurfignore`, and `.codeiumignore`.
