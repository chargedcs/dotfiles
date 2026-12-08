model_dir="$HOME/.local/share/qwen4"
base=https://huggingface.co/ggml-org/Qwen4-35B-A3B-GGUF/resolve/a13293c9b6e09d4a3d767b3f5cad8e0b8491eb11

umask 077
mkdir -p "$model_dir"
cd "$model_dir"
exec 9>.download.lock
flock 9

if [[ ! -s api-key ]]; then
    openssl rand -hex 32 > api-key.part
    mv -- api-key.part api-key
fi

fetch() {
    local file=$1 checksum=$2
    [[ -f "$file" ]] && return 0
    local attempt status
    for attempt in 1 2 3; do
        if aria2c --continue=true --allow-overwrite=false --auto-file-renaming=false \
            --file-allocation=none --max-connection-per-server=16 --split=16 --min-split-size=128M \
            --max-tries=5 --retry-wait=3 --check-integrity=true --checksum="sha-256=$checksum" \
            --out="$file.part" "$base/$file"; then
            mv -- "$file.part" "$file"
            return
        else
            status=$?
        fi
        if (( status != 22 || attempt == 3 )); then
            return "$status"
        fi
        # A long transfer can outlive the CDN URL. Reopen the publisher URL to resume.
        printf 'Retrying %s with a fresh URL.\n' "$file" >&2
        sleep 3
    done
}

fetch Qwen4-35B-A3B-Q4_K_M-00001-of-00003.gguf 3541f3a49fa532033534566924d059f408365636fb0bb7e43743e3a1868e972c
fetch Qwen4-35B-A3B-Q4_K_M-00002-of-00003.gguf 5adee87dac6970b651dae0221d822f8ffbe99f3dbd49b9f654c750ae091a0634
fetch Qwen4-35B-A3B-Q4_K_M-00003-of-00003.gguf 70d8ede707bb6c36bdd91c3d728b76378e61a991177cdcc7b65bee70dde5f5e7
fetch mmproj-Qwen4-35B-A3B-Q8_0.gguf a9a7a9f782a7865bf7df063814d0c7914d4c726979c397f9bcad7bd8a79cc491
