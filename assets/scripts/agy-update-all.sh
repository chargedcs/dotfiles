set -uo pipefail

# Updates Antigravity plugins, skills, and helpers with known upstream sources.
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

# 1. agy-fast (built-in SHA-256 + tag-pinning updater; preserves compact rules & nodePath).
if [ -f "$HOME/.gemini/config/plugins/agy-fast/scripts/install.mjs" ]; then
    if out="$("$AGY_NODE" "$HOME/.gemini/config/plugins/agy-fast/scripts/install.mjs" update 2>&1)"; then
        if printf '%s\n' "$out" | grep -q '^Updated agy-fast '; then
            UPDATED+=("$(printf '%s\n' "$out" | grep '^Updated agy-fast ' | head -n 1)")
        fi
    else
        echo "agy-fast update failed: $out" >&2
        FAILED+=("agy-fast")
    fi
fi

# 2. niri-computer-use (SHA-256 verified release tarball + skill sync).
NCU_BIN="$HOME/.local/bin/niri-computer-use"
NCU_PLUGIN="$HOME/.gemini/config/plugins/niri-computer-use"
if [ -x "$NCU_BIN" ]; then
    cur="$( "$NCU_BIN" --version 2>/dev/null | awk '{print $2}' || true )"
    tag="$(gh_latest_tag ayagmar/niri-computer-use 2>/dev/null || true)"
    ver="${tag#v}"
    if [ -z "$tag" ]; then
        FAILED+=("niri-computer-use (release check)")
    elif [ "$cur" != "$ver" ]; then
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
            install -m 0755 "$src/niri-computer-use" "$NCU_BIN"
            mkdir -p "$HOME/.local/share/niri-computer-use"
            rm -rf "$HOME/.local/share/niri-computer-use/skills" "$HOME/.local/share/niri-computer-use/noctalia"
            cp -r "$src/skills" "$src/noctalia" "$src/LICENSE" "$src/THIRD-PARTY-LICENSES.txt" "$HOME/.local/share/niri-computer-use/"
            if [ -d "$NCU_PLUGIN" ]; then
                rm -rf "$NCU_PLUGIN/skills/niri-computer-use"
                mkdir -p "$NCU_PLUGIN/skills"
                cp -r "$src/skills/niri-computer-use" "$NCU_PLUGIN/skills/niri-computer-use"
                "$AGY_NODE" -e '
                    const fs = require("fs");
                    const p = process.argv[1];
                    const j = JSON.parse(fs.readFileSync(p, "utf8"));
                    j.version = process.argv[2];
                    fs.writeFileSync(p, JSON.stringify(j, null, 2) + "\n");
                ' "$NCU_PLUGIN/plugin.json" "$ver"
            fi
        ); then
            UPDATED+=("niri-computer-use ${cur:-?} -> ${ver}")
        else
            FAILED+=("niri-computer-use")
        fi
    fi
fi

# 3. ponytail plugin (GitHub release tag).
PONY_DIR="$HOME/.gemini/config/plugins/ponytail"
if [ -f "$PONY_DIR/plugin.json" ]; then
    cur="$("$AGY_NODE" -e 'const fs=require("fs");console.log(JSON.parse(fs.readFileSync(process.argv[1],"utf8")).version||"");' "$PONY_DIR/plugin.json" 2>/dev/null || true)"
    tag="$(gh_latest_tag DietrichGebert/ponytail 2>/dev/null || true)"
    ver="${tag#v}"
    if [ -z "$tag" ]; then
        FAILED+=("ponytail (release check)")
    elif [ "$cur" != "$ver" ]; then
        if git clone --depth 1 --branch "$tag" https://github.com/DietrichGebert/ponytail.git "$TMP/ponytail" >/dev/null 2>&1 \
            && [ -d "$TMP/ponytail/skills" ]; then
            rm -rf "$PONY_DIR/skills"
            cp -r "$TMP/ponytail/skills" "$PONY_DIR/skills"
            [ -f "$TMP/ponytail/LICENSE" ] && cp "$TMP/ponytail/LICENSE" "$PONY_DIR/LICENSE"
            "$AGY_NODE" -e '
                const fs = require("fs");
                const p = process.argv[1];
                const j = JSON.parse(fs.readFileSync(p, "utf8"));
                j.version = process.argv[2];
                fs.writeFileSync(p, JSON.stringify(j, null, 2) + "\n");
            ' "$PONY_DIR/plugin.json" "$ver"
            UPDATED+=("ponytail ${cur:-?} -> ${ver}")
        else
            FAILED+=("ponytail")
        fi
    fi
fi

# 4. humanizer skill (GitHub release tag).
HUM_DIR="$HOME/.agents/skills/humanizer"
if [ -f "$HUM_DIR/SKILL.md" ]; then
    cur="$(awk '/^  version:/{gsub(/"/,"",$2); print $2; exit}' "$HUM_DIR/SKILL.md" 2>/dev/null || true)"
    tag="$(gh_latest_tag blader/humanizer 2>/dev/null || true)"
    ver="${tag#v}"
    if [ -z "$tag" ]; then
        FAILED+=("humanizer (release check)")
    elif [ "$cur" != "$ver" ]; then
        if git clone --depth 1 --branch "$tag" https://github.com/blader/humanizer.git "$TMP/humanizer" >/dev/null 2>&1 \
            && [ -f "$TMP/humanizer/SKILL.md" ]; then
            rm -rf "$HUM_DIR"
            cp -r "$TMP/humanizer" "$HUM_DIR"
            rm -rf "$HUM_DIR/.git"
            UPDATED+=("humanizer ${cur:-?} -> ${ver}")
        else
            FAILED+=("humanizer")
        fi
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
