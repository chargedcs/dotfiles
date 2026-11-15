#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' EXIT
export XDG_CONFIG_HOME="$test_dir/config"
export XDG_DATA_HOME="$test_dir/data"
bootstrap="$root/assets/scripts/claude-gpt-setup.sh"
mkdir -p "$XDG_DATA_HOME/cliproxyapi/auth"
printf '%s\n' '{"test-marker":true}' > "$XDG_DATA_HOME/cliproxyapi/auth/existing.json"
printf '%s\n' '{"server":{"host":"127.0.0.1","port":8317},"access":{"api-keys":[]},"oauth":{"model-alias":{"codex":[{"name":"test-model","alias":"test-route"}]}}}' > "$test_dir/template.json"
bash -euo pipefail "$bootstrap" "$test_dir/template.json"
key="$XDG_DATA_HOME/cliproxyapi/client-key"
config="$XDG_CONFIG_HOME/cliproxyapi/config.yaml"
[[ $(stat -c %a "$key") == 600 ]]
[[ $(stat -c %a "$config") == 600 ]]
[[ $(stat -c %a "$XDG_DATA_HOME/cliproxyapi/auth") == 700 ]]
jq -e --rawfile key "$key" --arg auth "$XDG_DATA_HOME/cliproxyapi/auth" '
    .access["api-keys"] == [($key | rtrimstr("\n"))]
    and (.access["api-keys"][0] | test("^[a-f0-9]{64}$"))
    and .oauth["auth-dir"] == $auth
    and .oauth["model-alias"].codex[0].alias == "test-route"
' "$config" > /dev/null
cp "$key" "$test_dir/original-key"
bash -euo pipefail "$bootstrap" "$test_dir/template.json" &
first=$!
bash -euo pipefail "$bootstrap" "$test_dir/template.json" &
second=$!
wait "$first"
wait "$second"
cmp -s "$key" "$test_dir/original-key"
jq -e '.["test-marker"] == true' "$XDG_DATA_HOME/cliproxyapi/auth/existing.json" > /dev/null
cp "$config" "$test_dir/valid-config"
printf '%s\n' '{broken' > "$test_dir/broken.json"
if bash -euo pipefail "$bootstrap" "$test_dir/broken.json" 2>/dev/null; then
    echo 'Malformed template was unexpectedly accepted.' >&2
    exit 1
fi
cmp -s "$config" "$test_dir/valid-config"
echo 'PASS: private key/config, model preservation, idempotent/concurrent startup, credential preservation, atomic failure.'
