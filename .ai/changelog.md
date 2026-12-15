# Project Ledger & Changelog

## [2.2.0] - 2026-12-15

### Added
- Non-interactive CLI for `setup.sh`: `--help`, `--version`, `--name`, `--stack`, `--ext-mode`, `--git`/`--no-git` and `--non-interactive`. Scripted runs skip prompts, the update check and the gum download.
- `tests/check.sh`: syntax and ShellCheck (when available), CLI surface checks, and generation of representative stacks (static, Go, Chrome Extension vanilla and React) in a temporary folder with structure assertions.

### Changed
- `safe_read` assigns input with `printf -v` instead of `eval`.

### Removed
- Duplicated, unreachable Chrome Extension generation block inside the stack-selection `case` in `setup.sh` (the live copy is the one in the boilerplate-generation `case`).

## [2.0.0] - 2026-12-09

### Added
- `AGENTS.md` at repository root and in `setup.sh` as the universal entry point for coding agents.
- `.mcp.json` template for Model Context Protocol (MCP) server configuration.
- `.agents/skills/code-review/SKILL.md` modular Agent Skill example.

### Changed
- Modernized Python stack in `setup.sh` (`uv`, `LangGraph`, `PydanticAI`, `Google ADK`) and .NET stack (`.NET 9.0+ / LTS`).
- Updated `README.md` architecture tree, stack descriptions, and FAQ to reflect `AGENTS.md` + `llms.txt` + `.agents/skills/` + `.ignore` files.

## [1.1.0] - 2026-12-09

### Added
- Tool-specific ignore files (`.antigravityignore`, `.codeiumignore`, `.cursorignore`, `.geminiignore`, `.windsurfignore`) and `.claude/settings.json`.

## [1.0.0] - Initial Release

### Added
- Initial AI context architecture (`llms.txt`, `.ai/` schema).
- Basic project configuration templates.
