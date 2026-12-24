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
    for f in AGENTS.md llms.txt README.md CHANGELOG.md .mcp.json .env.example .gitignore \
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

# Stack 12 derives the plugin slug from a messy project name.
if generate "My WP Plugin!" --stack 12; then
    WP_DIR="$WORK_DIR/My WP Plugin!"
    check_common "$WP_DIR" "stack 12 (WordPress plugin)"
    for f in my-wp-plugin.php includes/settings.php uninstall.php \
             assets/admin.css readme.txt .distignore; do
        [ -f "$WP_DIR/$f" ] \
            && pass "stack 12 generates $f" \
            || fail "stack 12 generates $f"
    done
    grep -q 'Plugin Name:.*My WP Plugin!' "$WP_DIR/my-wp-plugin.php" \
        && grep -q 'Text Domain:.*my-wp-plugin' "$WP_DIR/my-wp-plugin.php" \
        && grep -q "defined('ABSPATH')" "$WP_DIR/my-wp-plugin.php" \
        && pass "stack 12 main file has header, text domain and ABSPATH guard" \
        || fail "stack 12 main file has header, text domain and ABSPATH guard"
    grep -q "defined('WP_UNINSTALL_PLUGIN')" "$WP_DIR/uninstall.php" \
        && grep -q "delete_option('my_wp_plugin_settings')" "$WP_DIR/uninstall.php" \
        && pass "stack 12 uninstall removes the plugin option" \
        || fail "stack 12 uninstall removes the plugin option"
    grep -q '^\.ai/$' "$WP_DIR/.distignore" \
        && pass "stack 12 .distignore keeps .ai/ out of the zip" \
        || fail "stack 12 .distignore keeps .ai/ out of the zip"
    grep -q 'WordPress 6.0' "$WP_DIR/.ai/system-prompt.md" \
        && ! grep -q '\\n' "$WP_DIR/.ai/system-prompt.md" "$WP_DIR/.ai/development.md" \
        && pass "stack 12 context files name WordPress without literal \\n" \
        || fail "stack 12 context files name WordPress without literal \\n"
    if command -v php >/dev/null 2>&1; then
        php_ok=1
        for f in "$WP_DIR/my-wp-plugin.php" "$WP_DIR/includes/settings.php" "$WP_DIR/uninstall.php"; do
            php -l "$f" >/dev/null 2>&1 || php_ok=0
        done
        [ "$php_ok" = "1" ] \
            && pass "stack 12 generated PHP passes php -l" \
            || fail "stack 12 generated PHP passes php -l"
    else
        printf 'warn php not installed, skipping php -l on generated plugin\n'
    fi
else
    fail "stack 12 generation runs"
fi

# 5. --check verifies an existing workspace, read-only
if bash "$SETUP" --check "$WORK_DIR/static" >"$WORK_DIR/check-ok.txt" 2>&1; then
    grep -q 'Check passed' "$WORK_DIR/check-ok.txt" \
        && grep -q 'ok       llms.txt' "$WORK_DIR/check-ok.txt" \
        && pass "--check passes on a generated workspace" \
        || fail "--check passes on a generated workspace"
else
    fail "--check passes on a generated workspace"
fi

grep -q 'still has the template' "$WORK_DIR/check-ok.txt" \
    && pass "--check warns about unfilled template placeholders" \
    || fail "--check warns about unfilled template placeholders"

cp -R "$WORK_DIR/static" "$WORK_DIR/broken"
rm "$WORK_DIR/broken/.ai/objectives.md"
: > "$WORK_DIR/broken/llms.txt"
echo 'not json' > "$WORK_DIR/broken/.mcp.json"
bash "$SETUP" --check "$WORK_DIR/broken" >"$WORK_DIR/check-broken.txt" 2>&1
if [ $? -eq 1 ]; then
    grep -q 'MISSING  .ai/objectives.md' "$WORK_DIR/check-broken.txt" \
        && grep -q 'EMPTY    llms.txt' "$WORK_DIR/check-broken.txt" \
        && grep -q 'INVALID  .mcp.json' "$WORK_DIR/check-broken.txt" \
        && pass "--check exits 1 naming missing, empty and invalid files" \
        || fail "--check exits 1 naming missing, empty and invalid files"
else
    fail "--check exits 1 naming missing, empty and invalid files"
fi

bash "$SETUP" --check "$WORK_DIR/does-not-exist" >/dev/null 2>&1
[ $? -eq 2 ] && pass "--check on a missing directory exits 2" \
             || fail "--check on a missing directory exits 2"

bash "$SETUP" --check "$WORK_DIR/static" --stack 4 >/dev/null 2>&1
[ $? -eq 2 ] && pass "--check combined with generation options exits 2" \
             || fail "--check combined with generation options exits 2"

if [ "$FAILURES" -gt 0 ]; then
    printf '\n%d check(s) failed.\n' "$FAILURES"
    exit 1
fi
printf '\nAll checks passed.\n'
