# Project Ledger & Changelog

## [2.3.0] - 2026-12-17

### Added
- Stack 12, WordPress Plugin (PHP): plugin header with `ABSPATH` guard, Settings API page (capability check, sanitization, escaping), activation and uninstall hooks, admin CSS enqueued only on the plugin screen, WordPress.org `readme.txt` and a `.distignore` that keeps the `.ai/` context out of the distribution zip. Slug, function prefix and text domain are derived from the project name.
- `tests/check.sh` generates stack 12 from a name with spaces and punctuation and asserts the slug-derived files, guards, `.distignore` and clean context files; generated PHP is linted with `php -l` when PHP is available.

### Fixed
- Generated `.ai/system-prompt.md` and `.ai/development.md` printed literal `\n` sequences for multi-line stack fields; they are now expanded like prerequisites and build steps already were.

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
