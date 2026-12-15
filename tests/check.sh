#!/usr/bin/env bash
# Repository checks: syntax, CLI surface and non-interactive generation.
#
# Usage: bash tests/check.sh
# Set REQUIRE_SHELLCHECK=1 to fail when ShellCheck is not installed.
set -u

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SETUP="$ROOT_DIR/setup.sh"
FAILURES=0

pass() { printf 'ok   %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1"; FAILURES=$((FAILURES + 1)); }

# 1. Syntax
if bash -n "$SETUP"; then
    pass "bash -n setup.sh"
else
    fail "bash -n setup.sh"
fi

# 2. ShellCheck, when available
if command -v shellcheck >/dev/null 2>&1; then
    if shellcheck "$SETUP" "$ROOT_DIR/tests/check.sh"; then
        pass "shellcheck"
    else
        fail "shellcheck"
    fi
elif [ "${REQUIRE_SHELLCHECK:-0}" = "1" ]; then
    fail "shellcheck not installed and REQUIRE_SHELLCHECK=1"
else
    printf 'warn shellcheck not installed, skipping (REQUIRE_SHELLCHECK=1 makes it mandatory)\n'
fi

# 3. CLI surface
if bash "$SETUP" --help | grep -q '^Usage: setup.sh'; then
    pass "--help prints usage"
else
    fail "--help prints usage"
fi

if bash "$SETUP" --version | grep -q '^ai-ready-context-template-engine setup v'; then
    pass "--version prints version"
else
    fail "--version prints version"
fi

bash "$SETUP" --unknown-option >/dev/null 2>&1
if [ $? -eq 2 ]; then
    pass "unknown option exits 2"
else
    fail "unknown option exits 2"
fi

bash "$SETUP" --stack 99 --no-git >/dev/null 2>&1
if [ $? -eq 2 ]; then
    pass "invalid --stack exits 2"
else
    fail "invalid --stack exits 2"
fi

# 4. Non-interactive generation, one representative stack per family
WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT
export HOME="$WORK_DIR/home"
mkdir -p "$HOME"

check_common() {
    local dir="$1" label="$2" f
    for f in AGENTS.md README.md .mcp.json .env.example .gitignore \
             .ai/objectives.md .ai/system-prompt.md .ai/development.md \
             .ai/changelog.md .agents/skills/code-review/SKILL.md; do
        if [ ! -f "$dir/$f" ]; then
            fail "$label generates $f"
            return
        fi
    done
    if [ -d "$dir/.git" ]; then
        fail "$label respects --no-git"
        return
    fi
    pass "$label generates the AI context structure without Git"
}

generate() {
    local name="$1"; shift
    (cd "$WORK_DIR" && bash "$SETUP" --name "$name" --no-git "$@" >/dev/null)
}

if generate static --stack 1; then
    check_common "$WORK_DIR/static" "stack 1 (static)"
    [ -f "$WORK_DIR/static/src/index.html" ] \
        && pass "stack 1 generates src/index.html" \
        || fail "stack 1 generates src/index.html"
else
    fail "stack 1 generation runs"
fi

if generate go-app --stack 4; then
    check_common "$WORK_DIR/go-app" "stack 4 (Go)"
    grep -q 'module go-app' "$WORK_DIR/go-app/go.mod" \
        && pass "stack 4 names the Go module after the project" \
        || fail "stack 4 names the Go module after the project"
else
    fail "stack 4 generation runs"
fi

if generate ext-vanilla --stack 11 --ext-mode 1; then
    check_common "$WORK_DIR/ext-vanilla" "stack 11 (extension, vanilla)"
    grep -q '"manifest_version": 3' "$WORK_DIR/ext-vanilla/src/manifest.json" \
        && pass "stack 11 vanilla generates an MV3 manifest" \
        || fail "stack 11 vanilla generates an MV3 manifest"
else
    fail "stack 11 vanilla generation runs"
fi

if generate ext-react --stack 11 --ext-mode 2; then
    check_common "$WORK_DIR/ext-react" "stack 11 (extension, React)"
    grep -q '"manifest_version": 3' "$WORK_DIR/ext-react/public/manifest.json" \
        && pass "stack 11 React generates an MV3 manifest" \
        || fail "stack 11 React generates an MV3 manifest"
else
    fail "stack 11 React generation runs"
fi

if [ "$FAILURES" -gt 0 ]; then
    printf '\n%d check(s) failed.\n' "$FAILURES"
    exit 1
fi
printf '\nAll checks passed.\n'
