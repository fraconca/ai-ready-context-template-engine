# ⚡ AI-Ready Context Template Engine

<img src="./ai-ready-context-template-engine.png" width="100%" alt="AI-Ready Context Template Engine" />

<div align="center">

[![MIT License](https://img.shields.io/github/license/fraconca/ai-ready-context-template-engine?style=for-the-badge&color=5D3FD3)](LICENSE)
[![Latest Release](https://img.shields.io/github/v/release/fraconca/ai-ready-context-template-engine?style=for-the-badge&color=00c853)](https://github.com/fraconca/ai-ready-context-template-engine/releases)
[![GitHub PRs](https://img.shields.io/github/issues-pr/fraconca/ai-ready-context-template-engine?style=for-the-badge&color=FFD700)](https://github.com/fraconca/ai-ready-context-template-engine/pulls)
[![GitHub Stars](https://img.shields.io/github/stars/fraconca/ai-ready-context-template-engine?style=for-the-badge&color=00BFFF)](https://github.com/fraconca/ai-ready-context-template-engine/stargazers)
![AGENTS.md + MCP](https://img.shields.io/badge/AGENTS.md_%2B_MCP-Ready-7C3AED?style=for-the-badge&logo=anthropic&logoColor=white)
![12 Tech Stacks](https://img.shields.io/badge/Stacks-12_Templates-F59E0B?style=for-the-badge&logo=gnubash&logoColor=white)

</div>

A standardized, production-ready project workspace structure optimized for **AI-Assisted Development**. This template establishes an architecture-first documentation approach, making it universally compatible with advanced AI agents, autonomous coders, and AI-powered IDEs (such as Cursor, Windsurf, Claude Projects, and OpenAI GPTs). By enforcing an English-first, LLM-indexed folder structure (`llms.txt` + `.ai/`), any AI agent can instantly ingest the repository, understand its constraints, track the changelog, and start coding immediately without hallucinating or losing context.


## How to Run, Initialize and Alias (`ai-init`) Your Workspace


Run the interactive setup wizard directly from any project directory:

<img src="./ai-ready-context-template-engine-play.gif" width="100%" alt="AI-Ready Context Template Engine" />

For frequent use, save a permanent alias in your shell config (`~/.zshrc` on macOS or `~/.bashrc` on Linux):

```bash
echo "alias ai-init='bash <(curl -sSL https://raw.githubusercontent.com/fraconca/ai-ready-context-template-engine/main/setup.sh)'" >> ~/.zshrc && source ~/.zshrc
```

*(Replace `~/.zshrc` with `~/.bashrc` if you use Bash.)*

Then simply run `ai-init` in any folder, even after restarting your terminal!

> [!TIP]
> **Windows Users:** Run this command inside **Git Bash** (installed automatically with Git for Windows) or **WSL** (Windows Subsystem for Linux). Standard Windows CMD and PowerShell do not support Bash scripts natively.

### Non-interactive mode (scripts and CI)

Passing any option switches the wizard to a scripted run: no prompts, no update check and no extra tool download.

```bash
bash setup.sh --name my-project --stack 4 --no-git
bash setup.sh --help      # all options, including --ext-mode for stack 11
bash setup.sh --version
```

`--stack` takes the stack number from the list below (1-12). Repository checks, including generation of representative stacks in a temporary folder, run with `bash tests/check.sh`.

### Verify an existing workspace

`--check` audits a workspace without changing anything: it reports missing or empty AI context files (`AGENTS.md`, `llms.txt`, `.ai/`, `.mcp.json`, `CHANGELOG.md` and the rest of the generated structure), an `AGENTS.md` that no longer points at `.ai/`, an invalid `.mcp.json`, and template placeholders still waiting for real content (warnings, not failures). It exits `0` when the structure is complete, `1` when something is missing, empty or broken, and `2` on usage errors, so it can gate CI.

```bash
bash setup.sh --check my-project   # or no argument for the current directory
```


## Supported Technology Stacks

The generator script comes pre-configured with optimized context files (`system-prompt.md`, `development.md`, `.gitignore`) and boilerplate files for the following stacks:

1. **Standard / Static HTML, CSS, JS** — General-purpose, static site skeleton.
2. **TypeScript / Next.js** — Next.js (App Router), React, Tailwind CSS, TypeScript, and developer tools.
3. **Python (AI/Agent/Data Science)** — FastAPI, Uvicorn, LangGraph, PydanticAI, Google ADK, `uv`, and `.venv` templates.
4. **Go (Golang)** — Basic HTTP server, routing, and `go.mod` module setup.
5. **Node.js (Backend / Express / Fastify)** — Express.js server, dotenv setup, and Nodemon for fast hot-reload.
6. **PHP (Laravel / Vanilla)** — Composer project file, public index router, and PSR-4 App namespaces.
7. **Java (Spring Boot / Maven)** — Maven standard structure, Spring Web, and parent Pom configurations.
8. **.NET (C# / Web API)** — .NET 9.0+ / LTS Minimal APIs, Web SDK, and C# compilation configurations.
9. **Ruby (Rails / Sinatra)** — Sinatra Web API, Gemfile, and Bundler configuration.
10. **Liquid (Shopify Storefront)** — Shopify Theme structure with Skeleton Theme.
11. **Chrome Extension (Manifest V3)** — Strict MV3 CSP & security defaults with sub-options for **Pure Vanilla JS (zero-build)** or **React + TypeScript + Vite (`dist/` + `zip` build)**.
12. **`[NEW]` WordPress Plugin (PHP)** — Plugin header, Settings API page with capability checks and sanitization, activation/uninstall hooks, `readme.txt` for WordPress.org and a `.distignore` that keeps the `.ai/` context out of the distribution zip. The plugin slug, function prefix and text domain are derived from the project name.


## Workspace Architecture

```text
.
├── .env.example             # Standardized environment variables blueprint
├── .mcp.json                # Model Context Protocol (MCP) server configuration
├── AGENTS.md                # Universal entry point for coding agents (Codex, Cursor, Copilot, etc.)
├── README.md                # Human-centric project documentation
├── .agents/
│   └── skills/              # Modular, on-demand Agent Skills (SKILL.md)
├── .claude/
│   └── settings.json        # Claude Code permissions & settings
├── .*ignore                 # Context boundaries (.cursorignore, .geminiignore, .antigravityignore, etc.)
└── .ai/                     # Centralized AI Knowledge Engine
    ├── changelog.md         # Project ledger, version history, and active Todo state
    ├── development.md       # Environment setup, build instructions, and testing protocols
    ├── objectives.md        # Product vision, core features, and out-of-scope boundaries
    └── system-prompt.md     # AI Engineer persona, full tech stack, and coding constraints
```


## How to Prompt the AI Agent

Modern coding agents (Codex, Cursor, Copilot, Gemini CLI, Claude Code) automatically read `AGENTS.md` at the root. If you are using a chat-only LLM or web interface, paste the baseline instruction below:

> 💡 "Please read `AGENTS.md` in the root directory to understand the project map, and strictly follow the operational guidelines inside `.ai/`. Maintain `.ai/changelog.md` whenever a feature is completed or goals shift."

## Customization Workflow

Before starting your development cycle, update these files with your specific project details:
1. **`.ai/system-prompt.md`**: Define your exact tech stack and style guidelines.
2. **`.ai/objectives.md`**: Outline your business logic, app features, and scope limits.
3. **`.ai/changelog.md`**: Set your initial task under `### Immediate Next Steps`.

> [!IMPORTANT]
> **Clean Up & Modify:** The script generates basic boilerplate skeleton files in the `src/` folder (such as `main.py`, `main.go`, or Next.js route files) to help verify your setup. Feel free to modify, rewrite, or delete any of these initial code files to fit your project's specific architecture.


## FAQ (Frequently Asked Questions)

#### Why use `AGENTS.md` instead of `llms.txt` or `.cursorrules`?
`AGENTS.md` is the open industry standard for **coding agents** (Codex, Cursor, Copilot, Gemini CLI, Claude Code). By keeping `.ai/` as the single source of truth and pointing `AGENTS.md` to it, your repository works seamlessly across every tool without duplicating rules or maintaining fragmented files.

#### What is the difference between using this vs. `.cursorrules`, `claude.md`, or one giant prompt?
* **No Redundancy:** We consolidate persona and stack rules under `.ai/system-prompt.md` (replacing the need for a separate `agent.md` or multiple fragmented prompt files) to keep context concise.
* **Universal Compatibility:** IDE-specific files like `.cursorrules` or `claude.md` only work inside their respective tools. This structure works across **any** LLM platform, custom GPT, or autonomous agent via the `llms.txt` index.
* **Higher Context Attention:** Giant prompts suffer from "lost in the middle" attention degradation and bloat token costs. Splitting context into single-responsibility markdown files ensures agents only digest what is relevant to the active task.

#### Don't modern autonomous agents already manage context automatically?
While agents are getting better at codebase retrieval (RAG), they still lack business intent, product vision, and engineering boundaries. They cannot guess *why* a feature is out of scope or *how* you prefer to structure testing. This template provides **deterministic guidance** that overrides RAG guessing, drastically reducing hallucinations.

#### Does this scale to large codebases (e.g., monorepos or dozens of libraries)?
Yes! For monorepos or multi-project structures, you can host a main `llms.txt` at the root that maps to subfolders, and each sub-project can have its own `.ai/` context folder. This maintains a clean, modular hierarchy that agents can traverse on-demand without overloading their context window.


## 📄 License
This template is open-source and available under the [MIT License](LICENSE).

---

## 📬 Contact & Questions

[![X](https://img.shields.io/badge/X-@FraConca-000000?style=for-the-badge&logo=x&logoColor=white)](https://x.com/FraConca)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-Flavio%20Conca-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/flavio-conca/)