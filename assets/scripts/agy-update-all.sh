set -uo pipefail

# Bootstraps and updates Antigravity plugins, skills, and helpers across hosts.
# Local wrappers/rules live declaratively in ~/.nixdots (home.file).
# Marketplace plugins (cloudflare, chemistry, gdrive) are managed by Antigravity itself.

AGY_NODE="$HOME/.config/Antigravity/bin/agy-node"
if [ ! -x "$AGY_NODE" ]; then
    echo "agy-node not found at $AGY_NODE" >&2
    exit 1
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

UPDATED=()
FAILED=()

gh_latest_tag() {
    curl -fsSL "https://api.github.com/repos/$1/releases/latest" \
        | "$AGY_NODE" -e 'let d="";process.stdin.on("data",c=>d+=c);process.stdin.on("end",()=>{const j=JSON.parse(d);if(j.tag_name)process.stdout.write(String(j.tag_name));});'
}

# 1. agy-fast (bootstrap if missing; otherwise built-in SHA-256 + tag-pinning updater).
AGY_FAST_INSTALL="$HOME/.gemini/config/plugins/agy-fast/scripts/install.mjs"
if [ ! -f "$AGY_FAST_INSTALL" ]; then
    tag="$(gh_latest_tag INK-Q/agy-fast 2>/dev/null || true)"
    if [ -n "$tag" ] && git clone --depth 1 --branch "$tag" https://github.com/INK-Q/agy-fast.git "$TMP/agy-fast" >/dev/null 2>&1; then
        if "$AGY_NODE" "$TMP/agy-fast/scripts/install.mjs" install --no-enable \
            --auto-update notify --rules-profile compact --node-path "$AGY_NODE" >/dev/null 2>&1; then
            UPDATED+=("agy-fast installed ${tag#v}")
        else
            FAILED+=("agy-fast (install)")
        fi
    else
        FAILED+=("agy-fast (clone)")
    fi
elif out="$("$AGY_NODE" "$AGY_FAST_INSTALL" update 2>&1)"; then
    if printf '%s\n' "$out" | grep -q '^Updated agy-fast '; then
        UPDATED+=("$(printf '%s\n' "$out" | grep '^Updated agy-fast ' | head -n 1)")
    fi
else
    echo "agy-fast update failed: $out" >&2
    FAILED+=("agy-fast")
fi

# 2. niri-computer-use (SHA-256 verified release tarball + writable skill sync).
# plugin.json, mcp_config.json, rules/AGENTS.md, and policy.toml are managed by Home Manager.
NCU_BIN="$HOME/.local/bin/niri-computer-use"
NCU_SKILL="$HOME/.gemini/config/plugins/niri-computer-use/skills/niri-computer-use"
cur=""
[ -x "$NCU_BIN" ] && cur="$( "$NCU_BIN" --version 2>/dev/null | awk '{print $2}' || true )"
tag="$(gh_latest_tag ayagmar/niri-computer-use 2>/dev/null || true)"
ver="${tag#v}"
if [ -z "$tag" ]; then
    FAILED+=("niri-computer-use (release check)")
elif [ "$cur" != "$ver" ] || [ ! -f "$NCU_SKILL/SKILL.md" ]; then
    arch="$(uname -m)"
    tgz="niri-computer-use-${ver}-${arch}-linux.tar.gz"
    base="https://github.com/ayagmar/niri-computer-use/releases/download/${tag}"
    if (
        cd "$TMP"
        curl -fsSLO "$base/$tgz"
        curl -fsSLO "$base/${tgz}.sha256"
        sha256sum -c "${tgz}.sha256"
        tar -xzf "$tgz"
        src="$TMP/niri-computer-use-${ver}-${arch}-linux"
        mkdir -p "$HOME/.local/bin" "$HOME/.local/share/niri-computer-use" "$(dirname "$NCU_SKILL")"
        install -m 0755 "$src/niri-computer-use" "$NCU_BIN"
        rm -rf "$HOME/.local/share/niri-computer-use/skills" "$HOME/.local/share/niri-computer-use/noctalia"
        cp -r "$src/skills" "$src/noctalia" "$src/LICENSE" "$src/THIRD-PARTY-LICENSES.txt" "$HOME/.local/share/niri-computer-use/"
        rm -rf "$NCU_SKILL"
        cp -r "$src/skills/niri-computer-use" "$NCU_SKILL"
    ); then
        UPDATED+=("niri-computer-use ${cur:-none} -> ${ver}")
    else
        FAILED+=("niri-computer-use")
    fi
fi

# 3. ponytail plugin (bootstrap or update from GitHub release tag).
PONY_DIR="$HOME/.gemini/config/plugins/ponytail"
cur=""
[ -f "$PONY_DIR/plugin.json" ] && cur="$("$AGY_NODE" -e 'const fs=require("fs");console.log(JSON.parse(fs.readFileSync(process.argv[1],"utf8")).version||"");' "$PONY_DIR/plugin.json" 2>/dev/null || true)"
tag="$(gh_latest_tag DietrichGebert/ponytail 2>/dev/null || true)"
ver="${tag#v}"
if [ -z "$tag" ]; then
    FAILED+=("ponytail (release check)")
elif [ "$cur" != "$ver" ] || [ ! -d "$PONY_DIR/skills" ]; then
    if git clone --depth 1 --branch "$tag" https://github.com/DietrichGebert/ponytail.git "$TMP/ponytail" >/dev/null 2>&1 \
        && [ -d "$TMP/ponytail/skills" ]; then
        mkdir -p "$PONY_DIR"
        rm -rf "$PONY_DIR/skills"
        cp -r "$TMP/ponytail/skills" "$PONY_DIR/skills"
        [ -f "$TMP/ponytail/LICENSE" ] && cp "$TMP/ponytail/LICENSE" "$PONY_DIR/LICENSE"
        if [ ! -f "$PONY_DIR/plugin.json" ]; then
            printf '{\n  "name": "ponytail",\n  "displayName": "Ponytail",\n  "version": "%s",\n  "description": "Lazy senior dev mode for AI agents. The best code is the code you never wrote."\n}\n' "$ver" > "$PONY_DIR/plugin.json"
        else
            "$AGY_NODE" -e '
                const fs = require("fs");
                const p = process.argv[1];
                const j = JSON.parse(fs.readFileSync(p, "utf8"));
                j.version = process.argv[2];
                fs.writeFileSync(p, JSON.stringify(j, null, 2) + "\n");
            ' "$PONY_DIR/plugin.json" "$ver"
        fi
        UPDATED+=("ponytail ${cur:-none} -> ${ver}")
    else
        FAILED+=("ponytail")
    fi
fi

# 4. humanizer skill (bootstrap or update from GitHub release tag).
HUM_DIR="$HOME/.agents/skills/humanizer"
cur=""
[ -f "$HUM_DIR/SKILL.md" ] && cur="$(awk '/^  version:/{gsub(/"/,"",$2); print $2; exit}' "$HUM_DIR/SKILL.md" 2>/dev/null || true)"
tag="$(gh_latest_tag blader/humanizer 2>/dev/null || true)"
ver="${tag#v}"
if [ -z "$tag" ]; then
    FAILED+=("humanizer (release check)")
elif [ "$cur" != "$ver" ]; then
    if git clone --depth 1 --branch "$tag" https://github.com/blader/humanizer.git "$TMP/humanizer" >/dev/null 2>&1 \
        && [ -f "$TMP/humanizer/SKILL.md" ]; then
        mkdir -p "$(dirname "$HUM_DIR")"
        rm -rf "$HUM_DIR"
        cp -r "$TMP/humanizer" "$HUM_DIR"
        rm -rf "$HUM_DIR/.git"
        UPDATED+=("humanizer ${cur:-none} -> ${ver}")
    else
        FAILED+=("humanizer")
    fi
fi

# 5. graphify venv (only if its python interpreter works).
GRAPHIFY_PY="$HOME/.local/share/graphify/venv/bin/python"
if [ -x "$GRAPHIFY_PY" ] && "$GRAPHIFY_PY" -c 'import sys' >/dev/null 2>&1; then
    if ! "$HOME/.local/share/graphify/venv/bin/pip" install --upgrade --quiet graphifyy >/dev/null 2>&1; then
        FAILED+=("graphify")
    fi
fi

# Summary & optional desktop notification.
if [ "${#UPDATED[@]}" -gt 0 ]; then
    msg="$(printf '%s\n' "${UPDATED[@]}")"
    printf 'Updated:\n%s\n' "$msg"
    command -v notify-send >/dev/null 2>&1 && notify-send "Antigravity updates applied" "$msg" || true
else
    echo "All tracked Antigravity plugins and skills are up to date."
fi

if [ "${#FAILED[@]}" -gt 0 ]; then
    fmsg="$(printf '%s, ' "${FAILED[@]}")"
    fmsg="${fmsg%, }"
    echo "Failed: $fmsg" >&2
    command -v notify-send >/dev/null 2>&1 && notify-send -u normal "Antigravity update errors" "$fmsg" || true
    exit 1
fi
