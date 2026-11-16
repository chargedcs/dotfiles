#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
while IFS= read -r -d '' file; do
    nix-instantiate --parse "$file" >/dev/null
done < <(find . -name '*.nix' -not -path './.git/*' -print0)
for script in assets/rofi/*.sh assets/scripts/*.sh scripts/*.sh; do bash -n "$script"; done
# Use the tracked hardware, or Volt's guarded machine-local fallback.
host=${1:-surge}
extra_args=()
case "$host" in
    surge) ;;
    volt)
        if [[ ! -f hosts/hardware/volt.nix ]]; then
            [[ $(hostname) == volt ]] || { echo 'Validate Volt on Volt, with its own hardware file.' >&2; exit 1; }
            extra_args+=(--impure)
        fi
        ;;
    *) echo 'Usage: bash scripts/check.sh [surge|volt]' >&2; exit 1 ;;
esac
nix eval --no-update-lock-file "${extra_args[@]}" --raw ".#nixosConfigurations.${host}.config.system.build.toplevel.drvPath"
printf '\n'
