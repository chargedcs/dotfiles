# NixOS Dotfiles

[Version française](./README.fr-CA.md)

My personal NixOS and Home Manager configuration for two `x86_64-linux` machines. The username is `sou`, set in [flake.nix](./flake.nix). Hardware, disks, displays, and private setup are machine-specific: review them before using this on another computer.

| Host | Desktop | Login | Main differences |
| --- | --- | --- | --- |
| `surge` | Niri with Dux Shell | SDDM | Secure Boot, gaming, virtualization, local AI services |
| `volt` | Niri with Waybar | greetd / tuigreet | ThinkPad power management, brightness, printing, SSH server |

![Historical Volt desktop](./assets/screenshots/volt_01-03-2026.png)
*Historical screenshot: Volt with SwayFX, Waybar, and Nixvim. Both hosts now use Niri.*

## Where to edit

| File or directory | Purpose |
| --- | --- |
| [flake.nix](./flake.nix) / [flake.lock](./flake.lock) | Inputs, username, host construction, formatter / pinned dependency versions |
| [hosts/](./hosts/) | Login managers and host-specific desktop portals |
| [hosts/hardware/](./hosts/hardware/) | Tracked hardware definitions for **both** hosts; disk IDs, filesystems, kernel modules |
| [modules/system/common.nix](./modules/system/common.nix) | Shared OS settings and Home Manager integration |
| [modules/system/packages.nix](./modules/system/packages.nix) | Shared applications, grouped by purpose |
| [modules/system/overlays.nix](./modules/system/overlays.nix) | Shared package compatibility workarounds |
| [modules/system/surge.nix](./modules/system/surge.nix) / [volt.nix](./modules/system/volt.nix) | Host-specific services, hardware settings, and packages |
| [modules/system/ai.nix](./modules/system/ai.nix) | Local Qwen inference on Surge |
| [modules/home/common.nix](./modules/home/common.nix) / [modules/home/](./modules/home/) | User identity, XDG directories, environment, input methods / host imports |
| [modules/default.nix](./modules/default.nix) | Shared Home Manager application import list |
| [modules/programs/common/](./modules/programs/common/) | Shared application settings, including Alacritty and Rofi |
| [modules/programs/surge/](./modules/programs/surge/) / [volt/](./modules/programs/volt/) | Host-specific fonts, colors, displays, and application settings |
| [Nixvim README](./modules/programs/common/nixvim/README.md) | Editor layout, keybindings, and integration guide |
| [assets/](./assets/) / [scripts/](./scripts/) | Wallpapers and packaged desktop scripts / validation scripts |

Alacritty and Rofi host modules import their common settings and define only the differences. Keep shared settings in `common/` and host-only values in the host files.

Niri's shared layout and keybindings are in [common/niri.nix](./modules/programs/common/niri.nix). Its host modules select displays, colors, startup applications, and Firefox profiles; preserve the case-sensitive names `School` on Surge and `school` on Volt.

Hyprland on Surge and SwayFX on Volt remain configured but disabled. Surge's Hyprpanel and Dunst files are retained but not imported. Volt uses Dunst; Neovide is currently disabled. Surge's Waybar configuration is retained, but its Niri startup uses Dux Shell rather than Waybar. A file's presence does not mean it is active: follow the imports and enable flags.

## Validate, build, and apply

From the checkout:

```bash
cd ~/.nixdots
```

```bash
git status --short
```

Git-backed flakes omit untracked files. Before evaluating or building, review and track only the new modules or assets you intend to deploy; do not add private credentials. Then run the checker for **each** host:

```bash
bash scripts/check.sh surge
```

```bash
bash scripts/check.sh volt
```

The checker parses every Nix file, syntax-checks the asset and validation shell scripts, and evaluates the selected host's system derivation without updating `flake.lock`. With no host argument it checks Surge. Parsing an inactive module does not validate its options or runtime behavior.

Both hardware definitions are tracked. If a host's file is absent, the flake falls back to `/etc/nixos/hardware-configuration.nix`; that requires impure evaluation. The checker allows this fallback for Volt only when running on Volt. Never validate one machine against the other machine's disk configuration.

Build without activating first; replace `surge` with `volt` for the laptop:

```bash
nixos-rebuild build --flake .#surge
```

Only after reviewing the result, activate it on the matching host:

```bash
sudo nixos-rebuild switch --flake .#surge
```

Evaluation does not build packages or test hardware. A full Surge build can fetch large GPU and AI model dependencies. Secure Boot key enrollment and private account credentials still require machine-local setup.

`system.stateVersion` and `home.stateVersion` intentionally stay at `25.05`; do not bump them as part of routine updates. Dependencies stay pinned in `flake.lock`. Update them deliberately:

```bash
nix flake update
```

The `paru` Fish alias refreshes the pinned releases for the Minecraft launchers before updating `flake.lock` and building the next boot generation. If a release check fails, the upgrade uses the previous pins for that app group. For a manual upgrade, run `bash scripts/update-releases.sh` before `nix flake update`.

The flake provides the pinned Nixpkgs formatter. To format a specific file:

```bash
nix fmt -- modules/programs/common/alacritty.nix
```

### Runtime configuration

Desktop scripts are packaged with `writeShellApplication` and explicit dependencies. Keybindings call installed commands, and wallpapers use Nix store paths. Asset changes take effect on rebuild, not by reading mutable copies from the checkout.

## Local Qwen 4 on Surge

[Qwen4-35B-A3B](https://huggingface.co/Qwen/Qwen4-35B-A3B) runs in llama.cpp using the [launch-partner Q4_K_M GGUF and vision projector](https://huggingface.co/ggml-org/Qwen4-35B-A3B-GGUF). The Vulkan configuration leaves headroom on the 16 GB Radeon and uses system RAM for the remaining weights. One 32,768-token inference slot serves both coding and chat, so a long request can make another client wait. The service unloads the model after ten idle minutes. The next request has to load it again.

### Clients and history

| Client | Connect to | History and compaction |
| --- | --- | --- |
| OpenCode Desktop or CLI | Choose **Local Qwen / Qwen4-35B-A3B** and the **Qwen Build** agent. Open a project before starting work. | OpenCode manages its own sessions and summarizes older turns near the configured context limit. The desktop and web clients accept screenshots. |
| Llama Chat in a browser | `http://127.0.0.1:8777/` on Surge or `https://<surge-tailnet-name>/` on the tailnet. Enter the local API key in Settings. | Each browser origin and profile has its own transcript. Surge summarizes older turns in the prompt around 24,576 tokens. Recent turns and the visible transcript stay intact. |
| RikkaHub on Android | Add an OpenAI-compatible provider with base URL `https://<surge-tailnet-name>/v1`, model `qwen4-35b-a3b`, and the same API key. | RikkaHub stores chats and handles context compaction on the phone. Its Web Server opens that history on a PC. |

For the same RikkaHub chats on PC and Android, go to **Settings → Web Server** on the phone. Enable authentication, set an access password, turn off **Only localhost**, and start the server. Open the displayed LAN address from a PC on the same trusted network. Keep the phone reachable while using the web view. Llama Chat conversations live in a separate browser store.

### Setup and updates

[The Surge AI module](./modules/system/ai.nix) declares the two systemd services, model path, API key path, Llama Chat defaults, and OpenCode provider. The default Llama Chat profile uses a conversational system prompt and disables extended reasoning for everyday replies.

After applying the Surge generation, run `qwen4-download` as `sou`. It creates the API key and downloads about 34 GB of pinned, checksummed model files into `~/.local/share/qwen4/`. Re-run it to resume an interrupted download. Systemd starts `qwen4` when the model files and key exist. The API key stays in `~/.local/share/qwen4/api-key`.

On a new install, with HTTPS enabled in your tailnet, set up these persistent private routes on Surge:

```bash
sudo tailscale serve --bg 8777
opencode service start
sudo tailscale serve --bg --https=8443 49374
tailscale serve status
```

The default HTTPS route serves Llama Chat and RikkaHub's API. Port 8443 serves the OpenCode web app. To pair the OpenCode phone app, run `opencode pair --url https://<surge-tailnet-name>:8443` on Surge and scan the one-time code.

Normal flake updates and NixOS rebuilds update OpenCode, Node, and llama.cpp. The AI module temporarily supplies llama.cpp 1.1.1 if Nixpkgs is older. Once the repository's pin meets that minimum, the standard Vulkan package is selected automatically. Remove the fallback once the repository no longer needs to support older pins. A model change is deliberate. Update the file names and verified hashes in [the downloader](./assets/scripts/qwen4-download.sh), the corresponding model and context settings in the AI module, and the model ID in [Qwen Build](./assets/opencode/qwen-build.md) if it changes. Rebuild, run the downloader, and check the clients below.

### How Llama Chat compaction works

`qwen4` binds to `127.0.0.1:8778` for inference. OpenCode calls it directly. `qwen4-chat-proxy` binds to `127.0.0.1:8777` and forwards the web UI, API calls, and authentication to llama.cpp. [The proxy](./assets/scripts/qwen4-chat-proxy.mjs) uses Node's standard library and the upstream llama.cpp API, so the bundled web UI can update with llama.cpp.

The proxy compacts authenticated chat requests carrying Llama Chat's `X-Conversation-Id` header. It checks the templated prompt size, asks Qwen to summarize older turns, and forwards the summary with the recent messages. Older attachments become text placeholders. RikkaHub API calls, tool calls, and response continuations pass through unchanged. Summary checkpoints are bounded and held in memory. Restarting the service clears these checkpoints, and the next long request can rebuild them from the browser transcript.

### Verification and troubleshooting

```bash
bash scripts/check.sh surge
nix shell --inputs-from . nixpkgs#nodejs-slim -c node --test scripts/check-qwen4-chat-proxy.mjs
systemctl is-active qwen4 qwen4-chat-proxy
curl --fail http://127.0.0.1:8777/health
journalctl -u qwen4 -u qwen4-chat-proxy -n 50 --no-pager
opencode models
tailscale serve status
```

Run the first two checks from the repo. After an update, send a short prompt through Llama Chat and confirm OpenCode lists `local-qwen/qwen4-35b-a3b`. The proxy test simulates a long conversation and covers compaction, streaming, and API pass-through. If the model is missing, check the downloads and the journal. If only remote access fails, check the Tailscale routes. If the upstream web UI changes its conversation header or llama.cpp changes its API, check the browser request and update the proxy and its test together.

## Credits and AI transparency

Most of this configuration was created by me. Codex assisted with earlier module organization, shared settings, declarative assets, shell fixes, and documentation. Further AI-assisted cleanup shares Alacritty/Rofi settings and improves validation and these guides. Evaluation and before/after comparisons check declared build outputs; they do not replace a full build or hardware testing.

Wallpapers are from [dharmx/walls](https://github.com/dharmx/walls/).

## Legacy configurations

Before NixOS (2025 and earlier), I managed configurations with a bare Git repository. Those configurations are [here](https://codeberg.org/charged/Dotfiles/src/branch/legacy).

## Unlicense

This is free and unencumbered software released into the public domain. See [UNLICENSE](./UNLICENSE) and [unlicense.org](https://unlicense.org/).
