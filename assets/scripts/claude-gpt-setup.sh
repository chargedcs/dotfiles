# Runtime-only files: do not put a generated key or OAuth credential in the store.
proxy_template=$1
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/cliproxyapi"
state_dir="${XDG_DATA_HOME:-$HOME/.local/share}/cliproxyapi"
key_file="$state_dir/client-key"

umask 077
install -d -m 700 "$config_dir" "$state_dir" "$state_dir/auth"
if [[ ! -s "$key_file" ]]; then
    key_temp=$(mktemp "$state_dir/.client-key.XXXXXX")
    openssl rand -hex 32 > "$key_temp"
    # Publish without overwriting a key created by another startup.
    ln "$key_temp" "$key_file" 2>/dev/null || true
    rm -f "$key_temp"
fi
if [[ ! -s "$key_file" ]]; then
    echo "Could not initialize the local GPT gateway key: $key_file" >&2
    exit 1
fi
chmod 600 "$key_file"
config_temp=$(mktemp "$config_dir/.config.XXXXXX")
trap 'rm -f "$config_temp"' EXIT
jq --rawfile key "$key_file" --arg auth_dir "$state_dir/auth" '
    .access["api-keys"] = [($key | rtrimstr("\n"))]
    | .oauth["auth-dir"] = $auth_dir
' "$proxy_template" > "$config_temp"
chmod 600 "$config_temp"
mv -f "$config_temp" "$config_dir/config.yaml"
