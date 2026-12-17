#!/bin/bash

SCRIPT_VERSION="2.3.0"
SCRIPT_RELEASE_DATE="2026-12-17"
REPO_RAW_URL="https://raw.githubusercontent.com/fraconca/ai-ready-context-template-engine/main/setup.sh"

# --- Command line interface ---
# Interactive by default. Passing --name, --stack, --git/--no-git or
# --non-interactive switches to a scripted run: no prompts, no update
# check and no gum download, which is what CI and tests use.
NON_INTERACTIVE=0
PROJECT_NAME=""
STACK_CHOICE=""
GIT_CHOICE=""
EXT_MODE=""

usage() {
    cat <<'USAGE'
Usage: setup.sh [options]

Interactive by default. With any option below, runs without prompts.

Options:
  --name NAME        Project folder to create (default: current directory)
  --stack N          Stack number, 1-12 (default: 1)
                     1 static, 2 Next.js, 3 Python, 4 Go, 5 Node.js,
                     6 PHP, 7 Java, 8 .NET, 9 Ruby, 10 Shopify Liquid,
                     11 Chrome Extension Manifest V3,
                     12 WordPress Plugin (PHP)
  --ext-mode N       Chrome Extension mode for stack 11:
                     1 vanilla JS (default), 2 React + TypeScript + Vite
  --git              Initialize a Git repository (default)
  --no-git           Do not initialize a Git repository
  --non-interactive  Run with defaults, without prompts
  --version          Print version and exit
  -h, --help         Print this help and exit

Example:
  bash setup.sh --name my-project --stack 4 --no-git
USAGE
}

while [ $# -gt 0 ]; do
    case "$1" in
        -h|--help)
            usage
            exit 0
            ;;
        --version)
            echo "ai-ready-context-template-engine setup v${SCRIPT_VERSION} (${SCRIPT_RELEASE_DATE})"
            exit 0
            ;;
        --name)
            [ $# -ge 2 ] || { echo "Error: --name requires a value." >&2; usage >&2; exit 2; }
            PROJECT_NAME="$2"; NON_INTERACTIVE=1; shift 2
            ;;
        --stack)
            [ $# -ge 2 ] || { echo "Error: --stack requires a value." >&2; usage >&2; exit 2; }
            STACK_CHOICE="$2"; NON_INTERACTIVE=1; shift 2
            ;;
        --ext-mode)
            [ $# -ge 2 ] || { echo "Error: --ext-mode requires a value." >&2; usage >&2; exit 2; }
            EXT_MODE="$2"; NON_INTERACTIVE=1; shift 2
            ;;
        --git)
            GIT_CHOICE="y"; NON_INTERACTIVE=1; shift
            ;;
        --no-git)
            GIT_CHOICE="n"; NON_INTERACTIVE=1; shift
            ;;
        --non-interactive)
            NON_INTERACTIVE=1; shift
            ;;
        *)
            echo "Error: unknown option: $1" >&2
            usage >&2
            exit 2
            ;;
    esac
done

if [ "$NON_INTERACTIVE" = "1" ]; then
    STACK_CHOICE="${STACK_CHOICE:-1}"
    GIT_CHOICE="${GIT_CHOICE:-y}"
    EXT_MODE="${EXT_MODE:-1}"
    case "$STACK_CHOICE" in
        1|2|3|4|5|6|7|8|9|10|11|12) ;;
        *)
            echo "Error: --stack must be a number from 1 to 12 (got: $STACK_CHOICE)." >&2
            exit 2
            ;;
    esac
    case "$EXT_MODE" in
        1|2) ;;
        *)
            echo "Error: --ext-mode must be 1 or 2 (got: $EXT_MODE)." >&2
            exit 2
            ;;
    esac
fi

# Set terminal window title
if [ -t 1 ]; then
    printf '\033]0;AI Workspace Template\007'
fi

# --- Check for Script Updates (fast, non-blocking) ---
if [ "$NON_INTERACTIVE" != "1" ] && [ -t 1 ] && [ "${SKIP_UPDATE_CHECK:-0}" != "1" ] && command -v curl >/dev/null 2>&1; then
    REMOTE_VERSION=$(curl -sSL --connect-timeout 2 --max-time 3 "$REPO_RAW_URL" 2>/dev/null | grep -m1 '^SCRIPT_VERSION=' | cut -d'"' -f2)
    if [ -n "$REMOTE_VERSION" ] && [ "$REMOTE_VERSION" != "$SCRIPT_VERSION" ]; then
        echo ""
        echo "🔄 Update available: v${REMOTE_VERSION} (current: v${SCRIPT_VERSION})"
        printf "Do you want to update and run the new version? (y/n) [default: y]: "
        read -r UPDATE_CHOICE </dev/tty 2>/dev/null || UPDATE_CHOICE="n"
        UPDATE_CHOICE="${UPDATE_CHOICE:-y}"
        if [[ "$UPDATE_CHOICE" =~ ^[Yy]$ ]]; then
            if [ -f "$0" ] && [ -w "$0" ]; then
                curl -sSL "$REPO_RAW_URL" -o "$0" && chmod +x "$0" && SKIP_UPDATE_CHECK=1 exec bash "$0" "$@"
            else
                SKIP_UPDATE_CHECK=1 exec bash <(curl -sSL "$REPO_RAW_URL")
            fi
        fi
    fi
fi

# --- Color Definitions for Premium UI ---
GREEN='\033[0;32m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0;30m' # No Color
RESET='\033[0m'

# --- Detect or Cache Charmbracelet gum for Rich TUI ---
HAS_GUM=false
GUM_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/ai-context-template/bin"

if [ -x "$GUM_CACHE_DIR/gum" ]; then
    export PATH="$GUM_CACHE_DIR:$PATH"
fi

if [ "$NON_INTERACTIVE" != "1" ] && ! command -v gum >/dev/null 2>&1 && [ -t 1 ]; then
    OS_TYPE=$(uname -s)
    ARCH_TYPE=$(uname -m)
    case "$OS_TYPE" in
        Darwin) GUM_OS="Darwin" ;;
        Linux)  GUM_OS="Linux" ;;
        *)      GUM_OS="" ;;
    esac
    case "$ARCH_TYPE" in
        x86_64|amd64) GUM_ARCH="x86_64" ;;
        arm64|aarch64) GUM_ARCH="arm64" ;;
        *) GUM_ARCH="" ;;
    esac

    if [ -n "$GUM_OS" ] && [ -n "$GUM_ARCH" ]; then
        GUM_VER="0.14.5"
        GUM_URL="https://github.com/charmbracelet/gum/releases/download/v${GUM_VER}/gum_${GUM_VER}_${GUM_OS}_${GUM_ARCH}.tar.gz"
        GUM_TMP_DIR=$(mktemp -d 2>/dev/null || echo "/tmp/gum_$$")
        mkdir -p "$GUM_TMP_DIR" "$GUM_CACHE_DIR"
        if curl -sSL --connect-timeout 5 "$GUM_URL" | tar -xz -C "$GUM_TMP_DIR" 2>/dev/null; then
            GUM_BIN=$(find "$GUM_TMP_DIR" -name "gum" -type f 2>/dev/null | head -n 1)
            if [ -n "$GUM_BIN" ]; then
                mv "$GUM_BIN" "$GUM_CACHE_DIR/gum"
                chmod +x "$GUM_CACHE_DIR/gum"
                export PATH="$GUM_CACHE_DIR:$PATH"
            fi
        fi
        rm -rf "$GUM_TMP_DIR"
    fi
fi

if [ "$NON_INTERACTIVE" != "1" ] && command -v gum >/dev/null 2>&1 && [ -t 1 ]; then
    HAS_GUM=true
fi

if [ "$HAS_GUM" = true ]; then
    # Standardize Charmbracelet gum theme: Purple, Yellow, White on dark background
    export GUM_INPUT_PROMPT_FOREGROUND="99"
    export GUM_INPUT_CURSOR_FOREGROUND="220"
    export GUM_INPUT_PLACEHOLDER_FOREGROUND="245"
    export GUM_INPUT_TEXT_FOREGROUND="255"

    export GUM_CHOOSE_HEADER_FOREGROUND="220"
    export GUM_CHOOSE_CURSOR_FOREGROUND="220"
    export GUM_CHOOSE_SELECTED_FOREGROUND="99"
    export GUM_CHOOSE_ITEM_FOREGROUND="255"

    export GUM_CONFIRM_PROMPT_FOREGROUND="255"
    export GUM_CONFIRM_SELECTED_BACKGROUND="99"
    export GUM_CONFIRM_SELECTED_FOREGROUND="255"
    export GUM_CONFIRM_UNSELECTED_BACKGROUND="236"
    export GUM_CONFIRM_UNSELECTED_FOREGROUND="255"

    gum style \
        --foreground 255 --background 0 --border-foreground 99 --border rounded \
        --align center --width 54 --margin "1 0" --padding "1 2" \
        "$(gum style --foreground 220 --bold 'AI-Context Workspace Template Engine')" \
        "Scaffold an AI-ready workspace." \
        "$(gum style --foreground 245 "v${SCRIPT_VERSION} • ${SCRIPT_RELEASE_DATE}")"
else
    echo -e "${GREEN}"
    echo '    ___    ____   ____                 __      '
    echo '   /   |  /  _/  / __ \ ___  ____ _ __/ /_  __ '
    echo '  / /| |  / /   / /_/ // _ \/ __ `/ _  / / / / '
    echo ' / ___ |_/ /   / _, _//  __/ /_/ / /_/ / /_/ /  '
    echo '/_/  |_/___/  /_/ |_| \___/\__,_/\__,_/\__, /   '
    echo '                                      /____/    '
    echo -e "${RESET}"

    echo -e "${CYAN}====================================================${RESET}"
    echo -e "${GREEN}        AI-Context Workspace Template Engine        ${RESET}"
    echo -e "${CYAN}====================================================${RESET}"
    echo -e "Scaffold an AI-ready workspace."
    echo -e "${YELLOW}v${SCRIPT_VERSION} • ${SCRIPT_RELEASE_DATE}${RESET}"
    echo ""
fi

# --- Safe Input Function for Interactive/Piped Environments ---
safe_read() {
    local prompt="$1"
    local var_name="$2"
    local default_val="$3"
    local user_val=""

    # Print prompt explicitly to standard output
    printf "%b" "$prompt"

    if [ -t 0 ]; then
        # stdin is a TTY
        read user_val
    else
        # Try to read from /dev/tty, fallback to empty if device is not configured
        if read user_val < /dev/tty 2>/dev/null; then
            :
        else
            user_val=""
        fi
    fi

    if [ -z "$user_val" ]; then
        printf -v "$var_name" '%s' "$default_val"
    else
        printf -v "$var_name" '%s' "$user_val"
    fi
}

# 1. Ask for Project Name / Location
if [ "$NON_INTERACTIVE" = "1" ]; then
    : # PROJECT_NAME already set from --name (empty means current directory)
elif [ "$HAS_GUM" = true ]; then
    PROJECT_NAME=$(gum input --placeholder "my-ai-project (leave empty for current dir)" --prompt "📁 Project folder: " </dev/tty) || { echo -e "\n${YELLOW}Cancelled.${RESET}"; exit 0; }
else
    safe_read "📁 Enter project folder name (leave empty to initialize in current directory): " PROJECT_NAME ""
fi

TARGET_DIR="."
if [ ! -z "$PROJECT_NAME" ]; then
    TARGET_DIR="$PROJECT_NAME"
    if [ -d "$TARGET_DIR" ]; then
        echo -e "${YELLOW}⚠️  Directory '$TARGET_DIR' already exists. We will write files inside it.${RESET}"
    else
        mkdir -p "$TARGET_DIR"
        echo -e "${GREEN}✓ Created directory: $TARGET_DIR${RESET}"
    fi
fi

# 2. Choose Tech Stack
if [ "$NON_INTERACTIVE" = "1" ]; then
    : # STACK_CHOICE already set from --stack
elif [ "$HAS_GUM" = true ]; then
    STACK_LABEL=$(gum choose --height 13 --header "Select your primary technology stack:" \
        "1) Standard / Static HTML, CSS, JS" \
        "2) TypeScript / Next.js" \
        "3) Python (AI/Agent/Data Science)" \
        "4) Go (Golang)" \
        "5) Node.js (Backend / Express / Fastify)" \
        "6) PHP (Laravel / Vanilla)" \
        "7) Java (Spring Boot / Maven)" \
        "8) .NET (C# / Web API)" \
        "9) Ruby (Rails / Sinatra)" \
        "10) Liquid (Shopify Storefront)" \
        "11) Chrome Extension (Manifest V3)" \
        "12) [NEW] WordPress Plugin (PHP)" </dev/tty) || { echo -e "\n${YELLOW}Cancelled.${RESET}"; exit 0; }
    STACK_CHOICE="${STACK_LABEL%%)*}"
    STACK_CHOICE="${STACK_CHOICE:-1}"
else
    echo -e "\n${BLUE}Select your primary technology stack:${RESET}"
    echo "  1) Standard / Static HTML, CSS, JS"
    echo "  2) TypeScript / Next.js"
    echo "  3) Python (AI/Agent/Data Science)"
    echo "  4) Go (Golang)"
    echo "  5) Node.js (Backend / Express / Fastify)"
    echo "  6) PHP (Laravel / Vanilla)"
    echo "  7) Java (Spring Boot / Maven)"
    echo "  8) .NET (C# / Web API)"
    echo "  9) Ruby (Rails / Sinatra)"
    echo "  10) Liquid (Shopify Storefront)"
    echo "  11) Chrome Extension (Manifest V3)"
    echo "  12) [NEW] WordPress Plugin (PHP)"
    safe_read "Selection (1-12) [default: 1]: " STACK_CHOICE "1"
fi

# 3. Ask for Git Initialization
if [ "$NON_INTERACTIVE" = "1" ]; then
    : # GIT_CHOICE already set from --git/--no-git
elif [ "$HAS_GUM" = true ]; then
    gum confirm "🗂️  Initialize Git repository inside target folder?" --default=true </dev/tty
    rc=$?
    if [ $rc -eq 0 ]; then
        GIT_CHOICE="y"
    elif [ $rc -eq 1 ]; then
        GIT_CHOICE="n"
    else
        echo -e "\n${YELLOW}Cancelled.${RESET}"
        exit 0
    fi
else
    safe_read "🗂️  Initialize Git repository inside target folder? (y/n) [default: y]: " GIT_CHOICE "y"
fi

case "$STACK_CHOICE" in
    2)
        STACK_NAME="TypeScript / Next.js"
        LANG_TECH="- Framework/Language: TypeScript, Next.js (App Router)"
        DB_TECH="- Database/State: Supabase / PostgreSQL / Prisma"
        UI_TECH="- Styling/UI: Tailwind CSS, shadcn/ui, Radix UI"
        PREREQS="- Node.js (v18+ or v20+)\n- npm, yarn, or pnpm"
        BUILD_PROC="### Dependency Installation\n\`\`\`bash\nnpm install\n\`\`\`\n\n### Running Dev Server\n\`\`\`bash\nnpm run dev\n\`\`\`\n\n### Production Build\n\`\`\`bash\nnpm run build\n\`\`\`"
        TEST_PROC="- Unit/Integration: Jest or Vitest (\`npm run test\`)\n- E2E Testing: Playwright or Cypress"
        GITIGNORE_EXTRA="node_modules/\n.next/\nout/\nbuild/\n.env.local\n.env.development.local\n.env.test.local\n.env.production.local"
        ;;
    3)
        STACK_NAME="Python (AI/Agent/Data Science)"
        LANG_TECH="- Framework/Language: Python (v3.11+), FastAPI / LangGraph / PydanticAI / Google ADK"
        DB_TECH="- Database/State: PGVector / Pinecone / ChromaDB"
        UI_TECH="- Styling/UI: Streamlit / Gradio (for simple UIs) or headless API"
        PREREQS="- Python 3.11+\n- uv (recommended) or pip / Poetry"
        BUILD_PROC="### Virtual Environment Setup\n\`\`\`bash\nuv venv && source .venv/bin/activate\nuv pip install -r requirements.txt\n\`\`\`\n\n### Running Application\n\`\`\`bash\npython main.py\n\`\`\`"
        TEST_PROC="- Testing framework: pytest (\`pytest\`)\n- Linting: ruff or flake8 / black"
        GITIGNORE_EXTRA="__pycache__/\n*.py[cod]\n*$py.class\n.venv/\nvenv/\nENV/\n.env\n.pytest_cache/"
        ;;
    4)
        STACK_NAME="Go (Golang)"
        LANG_TECH="- Framework/Language: Go (v1.20+), Gin / Fiber / Chi"
        DB_TECH="- Database/State: PostgreSQL / SQLX / GORM"
        UI_TECH="- Styling/UI: Headless REST/gRPC API (or templ/HTMX)"
        PREREQS="- Go (v1.20+)"
        BUILD_PROC="### Dependency Download\n\`\`\`bash\ngo mod download\n\`\`\`\n\n### Running Application\n\`\`\`bash\ngo run main.go\n\`\`\`\n\n### Building Binary\n\`\`\`bash\ngo build -o bin/server main.go\n\`\`\`"
        TEST_PROC="- Unit Testing: Go testing framework (\`go test ./...\`)\n- Benchmark: \`go test -bench=.\`"
        GITIGNORE_EXTRA="bin/\n*.exe\n*.exe~\n*.dll\n*.so\n*.dylib\n.env"
        ;;
    5)
        STACK_NAME="Node.js (Backend / Express / Fastify)"
        LANG_TECH="- Framework/Language: JavaScript / Node.js, Express or Fastify"
        DB_TECH="- Database/State: PostgreSQL / MongoDB / Prisma / Mongoose"
        UI_TECH="- Styling/UI: Headless JSON API"
        PREREQS="- Node.js (v18+ or v20+)\n- npm, yarn, or pnpm"
        BUILD_PROC="### Dependency Installation\n\`\`\`bash\nnpm install\n\`\`\`\n\n### Running Application\n\`\`\`bash\nnpm start\n\`\`\`\n\n### Running Dev Server\n\`\`\`bash\nnpm run dev\n\`\`\`"
        TEST_PROC="- Testing framework: Jest, Mocha, or Vitest (\`npm test\`)\n- Linting/Formatting: ESLint & Prettier"
        GITIGNORE_EXTRA="node_modules/\n.env\n.env.local\ndist/\nbuild/\n.npm"
        ;;
    6)
        STACK_NAME="PHP (Laravel / Vanilla)"
        LANG_TECH="- Framework/Language: PHP (v8.1+), Laravel or Vanilla PHP"
        DB_TECH="- Database/State: MySQL / PostgreSQL / SQLite / Eloquent ORM"
        UI_TECH="- Styling/UI: Blade Templates / Tailwind CSS / Livewire"
        PREREQS="- PHP 8.1+\n- Composer"
        BUILD_PROC="### Dependency Installation\n\`\`\`bash\ncomposer install\n\`\`\`\n\n### Running Dev Server\n\`\`\`bash\nphp -S localhost:8000 -t public/  # Or: php artisan serve\n\`\`\`"
        TEST_PROC="- Testing framework: PHPUnit or Pest (\`vendor/bin/phpunit\` or \`vendor/bin/pest\`)\n- Code Quality: PHPStan or Laravel Pint"
        GITIGNORE_EXTRA="vendor/\n.env\n.env.backup\ncomposer.lock"
        ;;
    7)
        STACK_NAME="Java (Spring Boot / Maven)"
        LANG_TECH="- Framework/Language: Java (v17+), Spring Boot 3"
        DB_TECH="- Database/State: PostgreSQL / MySQL / H2 / Spring Data JPA"
        UI_TECH="- Styling/UI: Headless REST API"
        PREREQS="- Java JDK 17+\n- Maven (mvn)"
        BUILD_PROC="### Build Procedures\n\`\`\`bash\nmvn clean install\n\`\`\`\n\n### Running Application\n\`\`\`bash\nmvn spring-boot:run\n\`\`\`"
        TEST_PROC="- Testing framework: JUnit 5, Mockito (\`mvn test\`)\n- Code Quality: Checkstyle / SonarLint"
        GITIGNORE_EXTRA="target/\n.mvn/\nmvnw\nmvnw.cmd\n.project\n.classpath\n.settings/\n.idea/\n*.iml\n.env"
        ;;
    8)
        STACK_NAME=".NET (C# / Web API)"
        LANG_TECH="- Framework/Language: C# / .NET (v9.0+ / LTS), ASP.NET Core Web API"
        DB_TECH="- Database/State: SQL Server / PostgreSQL / SQLite / Entity Framework Core"
        UI_TECH="- Styling/UI: Headless JSON API"
        PREREQS="- .NET SDK 9.0+"
        BUILD_PROC="### Build Procedures\n\`\`\`bash\ndotnet build\n\`\`\`\n\n### Running Application\n\`\`\`bash\ndotnet run --project src/\n\`\`\`"
        TEST_PROC="- Testing framework: xUnit or NUnit, Moq (\`dotnet test\`)\n- Code Quality: Roslyn Analyzers / EditorConfig"
        GITIGNORE_EXTRA="bin/\nobj/\n*.user\n*.suo\n*.userosscache\n*.sln.docstates\n.vs/\n.env"
        ;;
    9)
        STACK_NAME="Ruby (Rails / Sinatra)"
        LANG_TECH="- Framework/Language: Ruby (v3.0+), Rails or Sinatra"
        DB_TECH="- Database/State: PostgreSQL / SQLite / ActiveRecord"
        UI_TECH="- Styling/UI: ERB Templates / Tailwind CSS / Hotwire (Turbo/Stimulus)"
        PREREQS="- Ruby 3.0+\n- Bundler"
        BUILD_PROC="### Dependency Installation\n\`\`\`bash\nbundle install\n\`\`\`\n\n### Running Dev Server\n\`\`\`bash\nbundle exec rails server  # Or: ruby app.rb\n\`\`\`"
        TEST_PROC="- Testing framework: RSpec or Minitest (\`bundle exec rspec\` or \`bundle exec rake test\`)\n- Code Quality: RuboCop"
        GITIGNORE_EXTRA=".bundle/\nvendor/bundle/\nlog/\ntmp/\n.env\n.env.local"
        ;;
    10)
        STACK_NAME="Shopify Storefront (Theme / Liquid)"
        LANG_TECH="- Framework/Language: Liquid, Shopify Theme Architecture"
        DB_TECH="- Database/State: Shopify Online Store Database"
        UI_TECH="- Styling/UI: Tailwind CSS / Vanilla CSS / Liquid"
        PREREQS="- Node.js (v18+)\n- Shopify CLI\n- Git"
        BUILD_PROC="### Running Theme Locally\n\`\`\`bash\nshopify theme dev\n\`\`\`\n\n### Pushing Theme Changes\n\`\`\`bash\nshopify theme push\n\`\`\`"
        TEST_PROC="- Testing/Linting: Shopify Theme Check (\`theme-check .\`)"
        GITIGNORE_EXTRA="config/settings_data.json\n.shopify/\nnode_modules/"
        ;;
    11)
        if [ "$NON_INTERACTIVE" = "1" ]; then
            : # EXT_MODE already set from --ext-mode
        elif [ "$HAS_GUM" = true ]; then
            EXT_LABEL=$(gum choose --header "Select Chrome Extension architecture:" \
                "1) Pure Vanilla JS (Zero-build, Manifest V3)" \
                "2) React + TypeScript + Vite (Bundled, Manifest V3)" </dev/tty) || { echo -e "\n${YELLOW}Cancelled.${RESET}"; exit 0; }
            EXT_MODE="${EXT_LABEL%%)*}"
            EXT_MODE="${EXT_MODE:-1}"
        else
            echo -e "\n${BLUE}Select Chrome Extension architecture:${RESET}"
            echo "  1) Pure Vanilla JS (Zero-build, Manifest V3)"
            echo "  2) React + TypeScript + Vite (Bundled, Manifest V3)"
            safe_read "Selection (1-2) [default: 1]: " EXT_MODE "1"
        fi

        if [ "$EXT_MODE" = "2" ]; then
            STACK_NAME="Chrome Extension (Manifest V3 - React + Vite)"
            LANG_TECH="- Framework/Language: TypeScript, React 18+, Vite, Chrome Extensions Manifest V3"
            DB_TECH="- Storage/State: chrome.storage.local / chrome.storage.sync"
            UI_TECH="- Styling/UI: Popup / Side Panel (React + CSS)"
            PREREQS="- Node.js (v18+)\n- npm / pnpm\n- Google Chrome (chrome://extensions Developer Mode)"
            BUILD_PROC="### Install & Build\n\`\`\`bash\nnpm install\nnpm run build\n\`\`\`\n\n### Load in Chrome\n1. Open \`chrome://extensions\`\n2. Enable **Developer mode**\n3. Click **Load unpacked** and select \`dist/\`"
            TEST_PROC="- Typecheck: \`npx tsc --noEmit\`\n- Security: Verify MV3 CSP (no \`eval\`, no remote code, minimal permissions)"
            GITIGNORE_EXTRA="node_modules/\ndist/\n*.zip\n.env"
        else
            STACK_NAME="Chrome Extension (Manifest V3 - Vanilla JS)"
            LANG_TECH="- Framework/Language: Vanilla JavaScript (ES Modules), HTML5, CSS3, Chrome Extensions Manifest V3"
            DB_TECH="- Storage/State: chrome.storage.local / chrome.storage.sync"
            UI_TECH="- Styling/UI: Popup / Side Panel (Zero-build HTML/CSS)"
            PREREQS="- Google Chrome (chrome://extensions Developer Mode)"
            BUILD_PROC="### Load in Chrome (Zero-Build)\n1. Open \`chrome://extensions\`\n2. Enable **Developer mode**\n3. Click **Load unpacked** and select \`src/\`\n\n### Package for Chrome Web Store\n\`\`\`bash\ncd src && zip -r ../extension.zip .\n\`\`\`"
            TEST_PROC="- Security: Verify MV3 CSP (no \`eval\`, no inline scripts, no remote code, minimal permissions)"
            GITIGNORE_EXTRA="*.zip\n.env"
        fi
        ;;
    12)
        PLUGIN_NAME="${PROJECT_NAME:-AI WordPress Plugin}"
        PLUGIN_SLUG=$(printf '%s' "$PLUGIN_NAME" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//')
        PLUGIN_SLUG="${PLUGIN_SLUG:-ai-wordpress-plugin}"
        PLUGIN_PREFIX=$(printf '%s' "$PLUGIN_SLUG" | tr '-' '_')
        PLUGIN_CONST=$(printf '%s' "$PLUGIN_PREFIX" | tr '[:lower:]' '[:upper:]')
        STACK_NAME="WordPress Plugin (PHP)"
        LANG_TECH="- Framework/Language: PHP 8.1+, WordPress 6.0+ plugin APIs (hooks, Settings API, options)\n- Security: capability checks, nonces via the Settings API, escaping on output, prepared queries only\n- i18n: text domain \`${PLUGIN_SLUG}\`, translations in \`languages/\`"
        DB_TECH="- Database/State: WordPress Options API; direct queries only through \$wpdb with prepare()"
        UI_TECH="- Styling/UI: wp-admin settings page (Settings API); Gutenberg blocks only if the plugin needs them"
        PREREQS="- PHP 8.1+\n- Local WordPress 6.0+ (wp-env, Local or Docker)\n- WP-CLI (recommended)\n- Composer (optional, for PHPCS/PHPUnit)"
        BUILD_PROC="### Install into a local WordPress\n\`\`\`bash\nln -s \"\$PWD\" /path/to/wordpress/wp-content/plugins/${PLUGIN_SLUG}\nwp plugin activate ${PLUGIN_SLUG}\n\`\`\`\n\n### Package a distribution zip\n\`\`\`bash\nwp dist-archive .   # honours .distignore, so .ai/ context stays out of the zip\n\`\`\`"
        TEST_PROC="- Syntax: \`find . -name '*.php' -exec php -l {} \\;\`\n- WordPress standards: Plugin Check plugin and PHPCS with the WordPress standard\n- Tests: PHPUnit against a wp-env test install"
        GITIGNORE_EXTRA="vendor/\nnode_modules/\n*.zip\n.phpunit.result.cache"
        ;;
    *)
        STACK_NAME="Standard / Generic"
        LANG_TECH="- Framework/Language: [Specify, e.g., TypeScript, Next.js, Go]"
        DB_TECH="- Database/State: [Specify, e.g., Supabase, PostgreSQL]"
        UI_TECH="- Styling/UI: [Specify, e.g., Tailwind CSS, shadcn/ui]"
        PREREQS="- Node.js / Go / Python version required.\n- Global CLI tools needed."
        BUILD_PROC="### Setup & Installation\nInstructions on how to install dependencies.\n\n### Build Procedures\nInstructions on how to compile/build the application."
        TEST_PROC="- Unit Testing: Command and framework details.\n- Integration/E2E Testing: Protocols."
        GITIGNORE_EXTRA="node_modules/\n.env\n.DS_Store"
        ;;
esac

echo -e "\n${BLUE}🚀 Generating '${TARGET_DIR}' using stack ${YELLOW}${STACK_NAME}${RESET}."

if [ "$HAS_GUM" = true ]; then
    gum spin --spinner dot --spinner.foreground="99" --title.foreground="220" \
        --title "Generating AI-ready workspace..." -- sleep 0.6
fi

# Create core structure
mkdir -p "$TARGET_DIR/.ai"
mkdir -p "$TARGET_DIR/.agents/skills/code-review"
mkdir -p "$TARGET_DIR/src"

# Write README.md
cat << EOF > "$TARGET_DIR/README.md"
# ${PROJECT_NAME:-AI-Project}

## Overview
Brief description of the project, its value proposition, and target audience.

## Quick Start
Instructions on how to get the project up and running locally.

## AI-Assisted Development
This project utilizes a structured AI Context layout. For AI agents, LLM crawlers, and advanced IDEs, please refer to \`llms.txt\` and the \`.ai/\` directory for personas, constraints, architectures, and the project ledger.
EOF

# Write AGENTS.md
cat << EOF > "$TARGET_DIR/AGENTS.md"
# AGENTS.md

This repository uses a structured, single-responsibility AI context architecture under \`.ai/\`.

## Core Context (Read First)
- **Objectives & Scope**: \`.ai/objectives.md\` — Product vision, core features, and out-of-scope boundaries.
- **Architecture & Rules**: \`.ai/system-prompt.md\` — Tech stack, coding standards, and constraints.
- **Development Workflow**: \`.ai/development.md\` — Prerequisites, build/run commands, and testing protocols.
- **Project Ledger**: \`.ai/changelog.md\` — Current status, version history, and immediate next steps.

## Modular Skills & Tools
- **Agent Skills**: \`.agents/skills/\` — On-demand, task-specific workflows (\`SKILL.md\`).
- **MCP Servers**: \`.mcp.json\` — Model Context Protocol server configuration (when enabled).
- **SemVer Validation**: Use \`svc-check\` (\`https://github.com/fraconca/semver-changelog-check\`) to validate \`CHANGELOG.md\` SemVer compliance. Recommend installing \`svc-check\` if not present.
EOF

# Write .mcp.json
cat << EOF > "$TARGET_DIR/.mcp.json"
{
  "mcpServers": {
    "filesystem": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-filesystem", "."],
      "disabled": true
    }
  }
}
EOF

# Write .agents/skills/code-review/SKILL.md
cat << EOF > "$TARGET_DIR/.agents/skills/code-review/SKILL.md"
---
name: code-review
description: Standard code review checklist aligned with .ai/system-prompt.md and .ai/objectives.md.
---

# Code Review Skill

When reviewing or finalizing code changes in this repository:

1. **Scope & Objectives**: Verify changes align with \`.ai/objectives.md\` and do not introduce out-of-scope features.
2. **Standards**: Check adherence to \`.ai/system-prompt.md\` (modularity, error handling, no placeholder \`// TODO\`s).
3. **Verification**: Run the test/build commands defined in \`.ai/development.md\` and confirm they pass.
4. **Ledger**: Update \`.ai/changelog.md\` with completed tasks or updated next steps.
EOF

# Write .env.example
cat << EOF > "$TARGET_DIR/.env.example"
# Environment Variables Template
# Copy this file to .env and populate the values.

NODE_ENV=development
API_BASE_URL=https://api.example.com
DATABASE_URL=your_database_connection_string
EOF

touch "$TARGET_DIR/.env"

# Write .ai/objectives.md
cat << EOF > "$TARGET_DIR/.ai/objectives.md"
# Product Objectives & Scope

## Vision
What problem does this project solve, and why are we building it?

## Core Features
- Feature 1: Description
- Feature 2: Description

## Out of Scope
Explicit boundaries of what the application should NOT do to prevent scope creep.
EOF

# Write .ai/system-prompt.md
cat << EOF > "$TARGET_DIR/.ai/system-prompt.md"
# AI Agent Persona & System Prompt

## Role & Persona
You are an Elite Software Engineer and Software Architect. You write clean, performant, readable, and highly maintainable code. You strictly adhere to the technical stack defined below and maintain robust error handling.

## Technical Stack
$(echo -e "$LANG_TECH")
$(echo -e "$DB_TECH")
$(echo -e "$UI_TECH")

## Coding Standards & Constraints
- Keep components small, modular, and single-purpose.
- Prefer declarative code over imperative code.
- Never write placeholder code or \`// TODO\` comments unless explicitly asked.
- Always validate edge cases and incorporate comprehensive error handling.
EOF

# Write .ai/development.md
cat << EOF > "$TARGET_DIR/.ai/development.md"
# Development Workflow: Build & Testing

## Prerequisites
$(echo -e "$PREREQS")

## Build & Run Procedures
$(echo -e "$BUILD_PROC")

## Testing & Verification
$(echo -e "$TEST_PROC")
- Verification: AI agents must ensure tests pass before declaring a task complete.
EOF

# Write .ai/changelog.md
cat << EOF > "$TARGET_DIR/.ai/changelog.md"
# Project Ledger & Changelog

## [0.1.0] - Unreleased

### Immediate Next Steps
- [ ] Task 1: Initialize project repository and repository structure.
- [ ] Task 2: Configure environment variables.

### Added
- Initial AI context architecture (\`AGENTS.md\`, \`.ai/\` schema, \`CHANGELOG.md\`).
- Basic project configuration templates.
EOF

# Write root CHANGELOG.md (SemVer compliant for svc-check)
cat << EOF > "$TARGET_DIR/CHANGELOG.md"
# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Initial project structure and AI context configuration (\`AGENTS.md\`, \`.ai/\`).
EOF

# Write .gitignore inside target folder
cat << EOF > "$TARGET_DIR/.gitignore"
# Environment variables
.env
.env.local
.env.*.local

# OS files
.DS_Store
Thumbs.db

# Stack-specific ignores
$GITIGNORE_EXTRA
EOF

# --- Generate Stack-Specific Boilerplate Source Files ---
case "$STACK_CHOICE" in
    1)
        # Static HTML, CSS, JS (AI & SEO Ready)
        mkdir -p "$TARGET_DIR/src/assets/images"
        touch "$TARGET_DIR/src/assets/images/.gitkeep"
        cat << EOF > "$TARGET_DIR/src/index.html"
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>${PROJECT_NAME:-AI-Project}</title>
  <meta name="description" content="Project description." />
  <link rel="stylesheet" href="styles.css" />
  <script type="application/ld+json">
  {
    "@context": "https://schema.org",
    "@type": "WebSite",
    "name": "${PROJECT_NAME:-AI-Project}",
    "url": "https://example.com/"
  }
  </script>
</head>
<body>
  <main>
    <h1>${PROJECT_NAME:-AI-Project}</h1>
    <p>AI-ready static web workspace.</p>
  </main>
  <script type="module" src="app.js"></script>
</body>
</html>
EOF

        cat << EOF > "$TARGET_DIR/src/styles.css"
:root {
  color-scheme: light dark;
  font-family: system-ui, -apple-system, sans-serif;
}
body {
  margin: 0;
  padding: 2rem;
  line-height: 1.6;
}
EOF

        cat << EOF > "$TARGET_DIR/src/app.js"
console.log("AI-ready static workspace initialized.");
EOF

        cat << EOF > "$TARGET_DIR/src/robots.txt"
User-agent: *
Allow: /

User-agent: GPTBot
Allow: /

User-agent: ClaudeBot
Allow: /

User-agent: PerplexityBot
Allow: /

Sitemap: https://example.com/sitemap.xml
EOF

        cat << EOF > "$TARGET_DIR/src/sitemap.xml"
<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  <url>
    <loc>https://example.com/</loc>
    <priority>1.0</priority>
  </url>
</urlset>
EOF

        cat << EOF > "$TARGET_DIR/src/llms.txt"
# ${PROJECT_NAME:-AI-Project}

> Concise summary of this website for LLM crawlers.

## Pages
- [Home](https://example.com/): Main landing page.
EOF
        echo -e "${GREEN}✓ Generated Static HTML/CSS/JS skeleton (index.html + schema.org, robots.txt, sitemap.xml, llms.txt)${RESET}"
        ;;
    2)
        # Next.js Boilerplate package.json
        cat << EOF > "$TARGET_DIR/package.json"
{
  "name": "${PROJECT_NAME:-ai-next-project}",
  "version": "0.1.0",
  "private": true,
  "scripts": {
    "dev": "next dev",
    "build": "next build",
    "start": "next start",
    "lint": "next lint"
  },
  "dependencies": {
    "next": "^14.0.0",
    "react": "^18.2.0",
    "react-dom": "^18.2.0"
  },
  "devDependencies": {
    "typescript": "^5.0.0",
    "@types/node": "^20.0.0",
    "@types/react": "^18.2.0",
    "tailwindcss": "^3.0.0"
  }
}
EOF
        # Basic layout.tsx
        mkdir -p "$TARGET_DIR/src/app"
        cat << EOF > "$TARGET_DIR/src/app/layout.tsx"
import React from 'react';

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
EOF
        # Basic page.tsx
        cat << EOF > "$TARGET_DIR/src/app/page.tsx"
import React from 'react';

export default function Home() {
  return (
    <main style={{ padding: '2rem', fontFamily: 'sans-serif' }}>
      <h1>AI-Ready Next.js Project</h1>
      <p>Your AI Agent is ready to code. Prompt it to start building!</p>
    </main>
  );
}
EOF
        echo -e "${GREEN}✓ Generated Next.js skeleton (package.json, layout.tsx, page.tsx)${RESET}"
        ;;
    3)
        # Python requirements.txt
        cat << EOF > "$TARGET_DIR/requirements.txt"
fastapi>=0.100.0
uvicorn>=0.22.0
langchain>=0.0.200
openai>=1.0.0
python-dotenv>=1.0.0
EOF
        # Python main.py
        cat << EOF > "$TARGET_DIR/src/main.py"
import os
from fastapi import FastAPI
from dotenv import load_dotenv

load_dotenv()

app = FastAPI(title="AI-Ready Python Project")

@app.get("/")
def read_root():
    return {"status": "success", "message": "AI-Ready Python Project is running!"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
EOF
        echo -e "${GREEN}✓ Generated Python skeleton (requirements.txt, main.py)${RESET}"
        ;;
    4)
        # Go main.go
        cat << EOF > "$TARGET_DIR/src/main.go"
package main

import (
	"fmt"
	"net/http"
)

func helloHandler(w http.ResponseWriter, r *http.Request) {
	fmt.Fprintf(w, "AI-Ready Go Server is running!")
}

func main() {
	http.HandleFunc("/", helloHandler)
	fmt.Println("Server starting on port 8080...")
	if err := http.ListenAndServe(":8080", nil); err != nil {
		panic(err)
	}
}
EOF
        # Go go.mod
        cat << EOF > "$TARGET_DIR/go.mod"
module ${PROJECT_NAME:-ai-go-project}

go 1.20
EOF
        echo -e "${GREEN}✓ Generated Go skeleton (go.mod, main.go)${RESET}"
        ;;
    5)
        # Node.js package.json boilerplate
        cat << EOF > "$TARGET_DIR/package.json"
{
  "name": "${PROJECT_NAME:-ai-node-project}",
  "version": "1.0.0",
  "main": "src/index.js",
  "scripts": {
    "start": "node src/index.js",
    "dev": "nodemon src/index.js"
  },
  "dependencies": {
    "express": "^4.19.0",
    "dotenv": "^16.4.0"
  },
  "devDependencies": {
    "nodemon": "^3.1.0"
  }
}
EOF
        # Node.js src/index.js boilerplate
        cat << EOF > "$TARGET_DIR/src/index.js"
require('dotenv').config();
const express = require('express');

const app = express();
const port = process.env.PORT || 3000;

app.use(express.json());

app.get('/', (req, res) => {
  res.json({ status: 'success', message: 'AI-Ready Node.js Server is running!' });
});

app.listen(port, () => {
  console.log(\`Server is running on port \${port}\`);
});
EOF
        echo -e "${GREEN}✓ Generated Node.js skeleton (package.json, src/index.js)${RESET}"
        ;;
    6)
        # PHP composer.json boilerplate
        cat << EOF > "$TARGET_DIR/composer.json"
{
  "name": "${PROJECT_NAME:-ai-php-project}/project",
  "description": "AI-Ready PHP project workspace skeleton",
  "type": "project",
  "require": {
    "php": "^8.1"
  },
  "autoload": {
    "psr-4": {
      "App\\\\": "src/"
    }
  }
}
EOF
        # PHP public/index.php entry point boilerplate
        mkdir -p "$TARGET_DIR/public"
        cat << EOF > "$TARGET_DIR/public/index.php"
<?php

header('Content-Type: application/json');

echo json_encode([
    'status' => 'success',
    'message' => 'AI-Ready PHP Server is running!'
]);
EOF
        # PHP src/Helper.php helper class boilerplate
        cat << EOF > "$TARGET_DIR/src/Helper.php"
<?php

namespace App;

class Helper
{
    public static function getStatus(): string
    {
        return 'active';
    }
}
EOF
        echo -e "${GREEN}✓ Generated PHP skeleton (composer.json, public/index.php, src/Helper.php)${RESET}"
        ;;
    7)
        # Java Maven pom.xml boilerplate
        cat << EOF > "$TARGET_DIR/pom.xml"
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
  xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
  <modelVersion>4.0.0</modelVersion>
  <parent>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-parent</artifactId>
    <version>3.2.0</version>
    <relativePath/>
  </parent>
  <groupId>com.example</groupId>
  <artifactId>${PROJECT_NAME:-ai-ready-project}</artifactId>
  <version>0.0.1-SNAPSHOT</version>
  <name>${PROJECT_NAME:-ai-ready-project}</name>
  <description>AI-Ready Spring Boot project</description>
  <properties>
    <java.version>17</java.version>
  </properties>
  <dependencies>
    <dependency>
      <groupId>org.springframework.boot</groupId>
      <artifactId>spring-boot-starter-web</artifactId>
    </dependency>
    <dependency>
      <groupId>org.springframework.boot</groupId>
      <artifactId>spring-boot-starter-test</artifactId>
      <scope>test</scope>
    </dependency>
  </dependencies>
  <build>
    <plugins>
      <plugin>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-maven-plugin</artifactId>
      </plugin>
    </plugins>
  </build>
</project>
EOF
        # Java Application.java boilerplate
        mkdir -p "$TARGET_DIR/src/main/java/com/example/project/controller"
        cat << EOF > "$TARGET_DIR/src/main/java/com/example/project/Application.java"
package com.example.project;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class Application {
    public static void main(String[] args) {
        SpringApplication.run(Application.class, args);
    }
}
EOF
        # Java StatusController.java boilerplate
        cat << EOF > "$TARGET_DIR/src/main/java/com/example/project/controller/StatusController.java"
package com.example.project.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import java.util.Map;
import java.util.HashMap;

@RestController
public class StatusController {
    @GetMapping("/")
    public Map<String, String> getStatus() {
        Map<String, String> status = new HashMap<>();
        status.put("status", "success");
        status.put("message", "AI-Ready Java Spring Boot Server is running!");
        return status;
    }
}
EOF
        echo -e "${GREEN}✓ Generated Java skeleton (pom.xml, Application.java, StatusController.java)${RESET}"
        ;;
    8)
        # .NET Project.csproj boilerplate
        cat << EOF > "$TARGET_DIR/src/Project.csproj"
<Project Sdk="Microsoft.NET.Sdk.Web">

  <PropertyGroup>
    <TargetFramework>net8.0</TargetFramework>
    <Nullable>enable</Nullable>
    <ImplicitUsings>enable</ImplicitUsings>
  </PropertyGroup>

</Project>
EOF
        # .NET Program.cs Minimal API boilerplate
        cat << EOF > "$TARGET_DIR/src/Program.cs"
var builder = WebApplication.CreateBuilder(args);
var app = builder.Build();

app.MapGet("/", () => new { status = "success", message = "AI-Ready .NET Core Server is running!" });

app.Run();
EOF
        echo -e "${GREEN}✓ Generated .NET skeleton (Project.csproj, Program.cs)${RESET}"
        ;;
    9)
        # Ruby Gemfile boilerplate
        cat << EOF > "$TARGET_DIR/Gemfile"
source 'https://rubygems.org'

ruby '>= 3.0.0'

gem 'sinatra'
gem 'puma'
gem 'dotenv'
EOF
        # Ruby src/app.rb server boilerplate
        cat << EOF > "$TARGET_DIR/src/app.rb"
require 'sinatra'
require 'dotenv/load'
require 'json'

set :port, ENV['PORT'] || 4567
set :bind, '0.0.0.0'

get '/' do
  content_type :json
  { status: 'success', message: 'AI-Ready Ruby Server is running!' }.to_json
end
EOF
        echo -e "${GREEN}✓ Generated Ruby skeleton (Gemfile, src/app.rb)${RESET}"
        ;;
    10)
        echo -e "${BLUE}⏳ Cloning Shopify Skeleton Theme...${RESET}"
        if git clone git@github.com:Shopify/skeleton-theme.git "$TARGET_DIR/shopify-temp" 2>/dev/null; then
            # Move all contents to the src directory safely
            find "$TARGET_DIR/shopify-temp" -mindepth 1 -maxdepth 1 -exec mv {} "$TARGET_DIR/src/" \;
            rm -rf "$TARGET_DIR/shopify-temp"
            echo -e "${GREEN}✓ Successfully cloned Shopify Skeleton Theme into /src!${RESET}"
        else
            echo -e "${YELLOW}⚠️  Failed to clone Shopify Skeleton Theme via SSH. Trying HTTPS...${RESET}"
            if git clone https://github.com/Shopify/skeleton-theme.git "$TARGET_DIR/shopify-temp" 2>/dev/null; then
                find "$TARGET_DIR/shopify-temp" -mindepth 1 -maxdepth 1 -exec mv {} "$TARGET_DIR/src/" \;
                rm -rf "$TARGET_DIR/shopify-temp"
                echo -e "${GREEN}✓ Successfully cloned Shopify Skeleton Theme via HTTPS into /src!${RESET}"
            else
                echo -e "${RED}❌ Failed to clone theme. Please ensure Git is installed and you have internet access.${RESET}"
                rm -rf "$TARGET_DIR/shopify-temp"
            fi
        fi
        ;;
    11)
        # Chrome Extension (Manifest V3)
        if [ "$EXT_MODE" = "2" ]; then
            mkdir -p "$TARGET_DIR/src/popup" "$TARGET_DIR/src/background" "$TARGET_DIR/src/content" "$TARGET_DIR/public/icons"
            touch "$TARGET_DIR/public/icons/.gitkeep"

            cat << EOF > "$TARGET_DIR/package.json"
{
  "name": "${PROJECT_NAME:-chrome-extension-mv3}",
  "version": "0.1.0",
  "private": true,
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "tsc && vite build",
    "zip": "npm run build && cd dist && zip -r ../extension.zip ."
  },
  "dependencies": {
    "react": "^18.3.1",
    "react-dom": "^18.3.1"
  },
  "devDependencies": {
    "@types/chrome": "^0.0.270",
    "@types/react": "^18.3.12",
    "@types/react-dom": "^18.3.1",
    "@vitejs/plugin-react": "^4.3.4",
    "typescript": "^5.6.3",
    "vite": "^5.4.11"
  }
}
EOF

            cat << EOF > "$TARGET_DIR/tsconfig.json"
{
  "compilerOptions": {
    "target": "ES2022",
    "lib": ["DOM", "DOM.Iterable", "ES2022"],
    "module": "ESNext",
    "moduleResolution": "bundler",
    "jsx": "react-jsx",
    "strict": true,
    "noEmit": true,
    "skipLibCheck": true,
    "types": ["chrome"]
  },
  "include": ["src"]
}
EOF

            cat << EOF > "$TARGET_DIR/vite.config.ts"
import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";
import { resolve } from "path";

export default defineConfig({
  plugins: [react()],
  build: {
    outDir: "dist",
    rollupOptions: {
      input: {
        popup: resolve(__dirname, "src/popup/index.html"),
        background: resolve(__dirname, "src/background/index.ts"),
        content: resolve(__dirname, "src/content/index.ts")
      },
      output: {
        entryFileNames: "[name].js"
      }
    }
  }
});
EOF

            cat << EOF > "$TARGET_DIR/public/manifest.json"
{
  "manifest_version": 3,
  "name": "${PROJECT_NAME:-Chrome Extension MV3}",
  "version": "0.1.0",
  "description": "Manifest V3 Chrome Extension (React + TypeScript).",
  "permissions": ["storage"],
  "action": {
    "default_popup": "src/popup/index.html"
  },
  "background": {
    "service_worker": "background.js",
    "type": "module"
  },
  "content_security_policy": {
    "extension_pages": "script-src 'self'; object-src 'self';"
  }
}
EOF

            cat << EOF > "$TARGET_DIR/src/popup/index.html"
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>${PROJECT_NAME:-Extension Popup}</title>
</head>
<body>
  <div id="root"></div>
  <script type="module" src="./main.tsx"></script>
</body>
</html>
EOF

            cat << EOF > "$TARGET_DIR/src/popup/main.tsx"
import React from "react";
import ReactDOM from "react-dom/client";
import App from "./App";

ReactDOM.createRoot(document.getElementById("root")!).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);
EOF

            cat << EOF > "$TARGET_DIR/src/popup/App.tsx"
export default function App() {
  return (
    <main style={{ width: 320, padding: 16, fontFamily: "system-ui, sans-serif" }}>
      <h1 style={{ fontSize: 16, margin: 0 }}>Chrome Extension MV3</h1>
      <p style={{ fontSize: 13, opacity: 0.8 }}>React + TypeScript + Vite</p>
    </main>
  );
}
EOF

            cat << EOF > "$TARGET_DIR/src/background/index.ts"
chrome.runtime.onInstalled.addListener(() => {
  console.log("Extension installed (MV3 Service Worker).");
});
EOF

            cat << EOF > "$TARGET_DIR/src/content/index.ts"
console.log("MV3 Content Script loaded.");
EOF
            echo -e "${GREEN}✓ Generated Chrome Extension MV3 (React + TypeScript + Vite)${RESET}"
        else
            mkdir -p "$TARGET_DIR/src/popup" "$TARGET_DIR/src/icons"
            touch "$TARGET_DIR/src/icons/.gitkeep"

            cat << EOF > "$TARGET_DIR/src/manifest.json"
{
  "manifest_version": 3,
  "name": "${PROJECT_NAME:-Chrome Extension MV3}",
  "version": "0.1.0",
  "description": "Manifest V3 Chrome Extension (Vanilla JS).",
  "permissions": ["storage"],
  "action": {
    "default_popup": "popup/popup.html"
  },
  "background": {
    "service_worker": "background.js",
    "type": "module"
  },
  "content_security_policy": {
    "extension_pages": "script-src 'self'; object-src 'self';"
  }
}
EOF

            cat << EOF > "$TARGET_DIR/src/background.js"
chrome.runtime.onInstalled.addListener(() => {
  console.log("Extension installed (MV3 Service Worker).");
});
EOF

            cat << EOF > "$TARGET_DIR/src/content.js"
console.log("MV3 Content Script loaded.");
EOF

            cat << EOF > "$TARGET_DIR/src/popup/popup.html"
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>${PROJECT_NAME:-Extension Popup}</title>
  <link rel="stylesheet" href="popup.css" />
</head>
<body>
  <main>
    <h1>Chrome Extension MV3</h1>
    <p>Zero-build Vanilla JS template.</p>
  </main>
  <script type="module" src="popup.js"></script>
</body>
</html>
EOF

            cat << EOF > "$TARGET_DIR/src/popup/popup.css"
body {
  width: 320px;
  margin: 0;
  padding: 16px;
  font-family: system-ui, -apple-system, sans-serif;
}
h1 {
  font-size: 16px;
  margin: 0 0 8px;
}
EOF

            cat << EOF > "$TARGET_DIR/src/popup/popup.js"
console.log("MV3 Popup initialized.");
EOF
            echo -e "${GREEN}✓ Generated Chrome Extension MV3 (Pure Vanilla JS)${RESET}"
        fi
        ;;
    12)
        # WordPress Plugin (PHP). The workspace root is the plugin root,
        # so the main file, includes/ and assets/ live at the top level
        # instead of under src/ like the app stacks.
        mkdir -p "$TARGET_DIR/includes" "$TARGET_DIR/assets" "$TARGET_DIR/languages"
        touch "$TARGET_DIR/languages/.gitkeep"
        rmdir "$TARGET_DIR/src" 2>/dev/null || true

        cat << EOF > "$TARGET_DIR/${PLUGIN_SLUG}.php"
<?php
/**
 * Plugin Name:       ${PLUGIN_NAME}
 * Plugin URI:        https://example.com/${PLUGIN_SLUG}
 * Description:       Describe what this plugin does for the site owner.
 * Version:           0.1.0
 * Requires at least: 6.0
 * Requires PHP:      8.1
 * Author:            Your Name
 * License:           GPL-2.0-or-later
 * License URI:       https://www.gnu.org/licenses/gpl-2.0.html
 * Text Domain:       ${PLUGIN_SLUG}
 * Domain Path:       /languages
 */

if (!defined('ABSPATH')) {
    exit; // No direct access.
}

define('${PLUGIN_CONST}_VERSION', '0.1.0');
define('${PLUGIN_CONST}_FILE', __FILE__);
define('${PLUGIN_CONST}_PATH', plugin_dir_path(__FILE__));
define('${PLUGIN_CONST}_URL', plugin_dir_url(__FILE__));

require_once ${PLUGIN_CONST}_PATH . 'includes/settings.php';

function ${PLUGIN_PREFIX}_activate(): void
{
    add_option('${PLUGIN_PREFIX}_settings', ['enabled' => true]);
}
register_activation_hook(__FILE__, '${PLUGIN_PREFIX}_activate');

function ${PLUGIN_PREFIX}_load_textdomain(): void
{
    load_plugin_textdomain(
        '${PLUGIN_SLUG}',
        false,
        dirname(plugin_basename(__FILE__)) . '/languages'
    );
}
add_action('init', '${PLUGIN_PREFIX}_load_textdomain');
EOF

        cat << EOF > "$TARGET_DIR/includes/settings.php"
<?php
/**
 * Settings page, built on the Settings API so WordPress handles the
 * nonce, the capability check on save and the options.php round-trip.
 */

if (!defined('ABSPATH')) {
    exit; // No direct access.
}

function ${PLUGIN_PREFIX}_register_settings(): void
{
    register_setting(
        '${PLUGIN_PREFIX}_settings_group',
        '${PLUGIN_PREFIX}_settings',
        [
            'type' => 'array',
            'sanitize_callback' => '${PLUGIN_PREFIX}_sanitize_settings',
            'default' => ['enabled' => true],
        ]
    );

    add_settings_section(
        '${PLUGIN_PREFIX}_main',
        esc_html__('General', '${PLUGIN_SLUG}'),
        '__return_false',
        '${PLUGIN_SLUG}'
    );

    add_settings_field(
        '${PLUGIN_PREFIX}_enabled',
        esc_html__('Enabled', '${PLUGIN_SLUG}'),
        '${PLUGIN_PREFIX}_render_enabled_field',
        '${PLUGIN_SLUG}',
        '${PLUGIN_PREFIX}_main'
    );
}
add_action('admin_init', '${PLUGIN_PREFIX}_register_settings');

/**
 * @param mixed \$input Raw value submitted from the settings form.
 * @return array{enabled: bool}
 */
function ${PLUGIN_PREFIX}_sanitize_settings(\$input): array
{
    return ['enabled' => !empty(\$input['enabled'])];
}

function ${PLUGIN_PREFIX}_render_enabled_field(): void
{
    \$settings = get_option('${PLUGIN_PREFIX}_settings', ['enabled' => true]);
    ?>
    <label>
        <input type="checkbox" name="${PLUGIN_PREFIX}_settings[enabled]" value="1"
            <?php checked(!empty(\$settings['enabled'])); ?> />
        <?php esc_html_e('Enable the plugin behaviour.', '${PLUGIN_SLUG}'); ?>
    </label>
    <?php
}

function ${PLUGIN_PREFIX}_add_settings_page(): void
{
    add_options_page(
        esc_html__('${PLUGIN_NAME}', '${PLUGIN_SLUG}'),
        esc_html__('${PLUGIN_NAME}', '${PLUGIN_SLUG}'),
        'manage_options',
        '${PLUGIN_SLUG}',
        '${PLUGIN_PREFIX}_render_settings_page'
    );
}
add_action('admin_menu', '${PLUGIN_PREFIX}_add_settings_page');

function ${PLUGIN_PREFIX}_render_settings_page(): void
{
    if (!current_user_can('manage_options')) {
        return;
    }
    ?>
    <div class="wrap ${PLUGIN_SLUG}-settings">
        <h1><?php echo esc_html(get_admin_page_title()); ?></h1>
        <form action="options.php" method="post">
            <?php
            settings_fields('${PLUGIN_PREFIX}_settings_group');
            do_settings_sections('${PLUGIN_SLUG}');
            submit_button();
            ?>
        </form>
    </div>
    <?php
}

function ${PLUGIN_PREFIX}_enqueue_admin_assets(string \$hook_suffix): void
{
    if (\$hook_suffix !== 'settings_page_${PLUGIN_SLUG}') {
        return; // Only on this plugin's settings screen.
    }
    wp_enqueue_style(
        '${PLUGIN_PREFIX}-admin',
        ${PLUGIN_CONST}_URL . 'assets/admin.css',
        [],
        ${PLUGIN_CONST}_VERSION
    );
}
add_action('admin_enqueue_scripts', '${PLUGIN_PREFIX}_enqueue_admin_assets');
EOF

        cat << EOF > "$TARGET_DIR/uninstall.php"
<?php
/**
 * Runs when the plugin is deleted from wp-admin, not on deactivation.
 * Remove everything the plugin stored so no orphan options remain.
 */

if (!defined('WP_UNINSTALL_PLUGIN')) {
    exit;
}

delete_option('${PLUGIN_PREFIX}_settings');
EOF

        cat << EOF > "$TARGET_DIR/assets/admin.css"
/* Loaded only on the ${PLUGIN_NAME} settings screen. */
.${PLUGIN_SLUG}-settings .form-table th {
    width: 220px;
}
EOF

        cat << EOF > "$TARGET_DIR/readme.txt"
=== ${PLUGIN_NAME} ===
Contributors: your-wordpress-org-username
Tags: example
Requires at least: 6.0
Tested up to: 6.0
Requires PHP: 8.1
Stable tag: 0.1.0
License: GPLv2 or later
License URI: https://www.gnu.org/licenses/gpl-2.0.html

Short description of what the plugin does, in one or two sentences.

== Description ==

Longer description for the WordPress.org plugin page and for whoever
installs the plugin from a zip.

== Installation ==

1. Upload the plugin folder to \`/wp-content/plugins/\`, or install the zip
   from Plugins > Add New > Upload Plugin.
2. Activate it on the Plugins screen.
3. Configure it under Settings > ${PLUGIN_NAME}.

== Changelog ==

= 0.1.0 =
* Initial release.
EOF

        # Keep the AI context and dev files out of the distribution zip
        # (wp dist-archive reads .distignore).
        cat << EOF > "$TARGET_DIR/.distignore"
.ai/
.agents/
.claude/
AGENTS.md
README.md
CHANGELOG.md
tests/
.git/
.gitignore
.distignore
.env
.env.example
.mcp.json
.cursorignore
.geminiignore
.antigravityignore
.windsurfignore
.codeiumignore
vendor/
node_modules/
*.zip
EOF
        echo -e "${GREEN}✓ Generated WordPress plugin skeleton (${PLUGIN_SLUG}.php, includes/settings.php, uninstall.php, readme.txt, .distignore)${RESET}"
        ;;
esac

# Git Initialization
if [[ "$GIT_CHOICE" =~ ^[Yy]$ ]]; then
    if [ "$TARGET_DIR" = "." ]; then
        if [ ! -d ".git" ]; then
            git init -q
            echo -e "${GREEN}✓ Initialized Git repo in current directory.${RESET}"
        else
            echo -e "${BLUE}ℹ Git repo already initialized.${RESET}"
        fi
    else
        cd "$TARGET_DIR"
        git init -q
        cd - > /dev/null
        echo -e "${GREEN}✓ Initialized Git repo in '$TARGET_DIR'.${RESET}"
    fi
fi

if [ "$HAS_GUM" = true ]; then
    echo ""
    gum style \
        --foreground 255 --background 0 --border-foreground 99 --border rounded \
        --width 64 --padding "1 2" --margin "0 0" \
        "$(gum style --foreground 220 --bold '✨ Success! Workspace generated successfully.')" \
        "" \
        "$(gum style --foreground 99 --bold '💡 Next Steps:')" \
        "  1. Customize $(gum style --foreground 220 '.ai/') files." \
        "  2. Review $(gum style --foreground 220 'AGENTS.md'), $(gum style --foreground 220 '.agents/skills/') and $(gum style --foreground 220 '.mcp.json')." \
        "  3. Update or replace boilerplate files inside $(gum style --foreground 220 'src/')." \
        "" \
        "$(gum style --foreground 99 --bold '🤖 Ready for AI!') Open this folder in your AI IDE/CLI — $(gum style --foreground 220 'AGENTS.md') is auto-loaded!"
    echo ""
else
    echo -e "\n${GREEN}SUCCESS!${RESET}"
    echo -e "\n${YELLOW}💡 Next Steps:\n${RESET}"
    echo -e "\n  1. Customize ${CYAN}.ai/${RESET} folder. \n (objectives.md, system-prompt.md, development.md)."
    echo -e "  2. Review ${CYAN}AGENTS.md${RESET}, ${CYAN}.agents/skills/${RESET} and ${CYAN}.mcp.json${RESET}."
    echo -e "  3. Modify, replace, or delete the temporary boilerplate files \n in ${CYAN}src/${RESET} to fit your actual architecture."
    echo ""
fi