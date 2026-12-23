<p align="center">
  <img src="./assets/readme/banner.svg" width="100%" alt="NixOS Dotfiles — Surge and Volt">
</p>

<p align="center">
  <strong>Two declarative Niri machines. One flake. Distinct palettes for desk and road.</strong><br>
  Personal NixOS and Home Manager configuration for user <code>sou</code> across <code>surge</code> and <code>volt</code>.
</p>

<p align="center">
  <a href="./README.fr-CA.md">Version française</a> ·
  <a href="#showcase">Showcase</a> ·
  <a href="#hosts-and-palettes">Hosts &amp; palettes</a> ·
  <a href="#where-to-edit">Layout</a> ·
  <a href="#validate-build-and-apply">Build</a> ·
  <a href="#local-qwen-4-on-surge">Local Qwen 4</a> ·
  <a href="./UNLICENSE">Unlicense</a>
</p>

> [!IMPORTANT]
> Hardware definitions, disks, displays, and private setup are machine-specific (`x86_64-linux`, username `sou` in [flake.nix](./flake.nix)). Review them before applying this configuration on another computer.

<p align="center">
  <img src="./assets/readme/divider.svg" width="100%" alt="">
</p>

## Showcase

<p align="center">
  <a href="./assets/screenshots/surge_rice_22-12-2026.png"><img src="./assets/screenshots/surge_rice_22-12-2026.png" width="49%" alt="Surge running Niri, Dux Shell, and Alacritty with Nixvim (tokyonight and neo-tree) on flake.nix beside fastfetch and bottom"></a>
  <a href="./assets/screenshots/surge_rofi_22-12-2026.png"><img src="./assets/screenshots/surge_rofi_22-12-2026.png" width="49%" alt="Surge desktop running Niri and Dux Shell with the twilight lavender Rofi launcher over a violet harbour wallpaper"></a>
</p>
<p align="center"><sub><strong>Surge</strong> — Niri + Dux Shell with Alacritty running Nixvim (<code>tokyonight</code> + <code>neo-tree</code>), <code>fastfetch</code>, and <code>btm</code>, alongside the lavender Rofi launcher. Captured live on DP-1 (1920×1080).</sub></p>

<p align="center">
  <a href="./assets/screenshots/volt_19_08_2026.png"><img src="./assets/screenshots/volt_19_08_2026.png" width="72%" alt="Volt laptop running Niri and Waybar over a warm cream wallpaper with a crimson autumn maple tree"></a>
</p>
<p align="center"><sub><strong>Volt</strong> — Niri + Waybar on the ThinkPad with the crimson autumn maple (紅葉) wallpaper and dark charcoal bar.</sub></p>

<details>
<summary>Historical screenshot archive</summary>
<br>
<p align="center">
  <a href="./assets/screenshots/volt_01-03-2026.png"><img src="./assets/screenshots/volt_01-03-2026.png" width="72%" alt="Historical Volt desktop running SwayFX, Waybar, and Nixvim inside Neovide"></a>
</p>
<p align="center"><sub>Historical capture: Volt with SwayFX, Waybar, and Nixvim. Both hosts now use Niri.</sub></p>
</details>

<p align="center">
  <img src="./assets/readme/divider.svg" width="100%" alt="">
</p>

## Hosts and palettes

| | `surge` | `volt` |
| --- | --- | --- |
| **Role** | Desktop (`DP-1`, 1920×1080 @ 144 Hz, 1.0×) | ThinkPad laptop (`eDP-1`, 1920×1080 @ 60 Hz, 1.25×) |
| **Desktop** | Niri + Dux Shell | Niri + Waybar + Dunst |
| **Login** | SDDM | `greetd` / `tuigreet` |
| **Accent** | Twilight lavender (`#c4a7e7`) | Autumn maple (`#d84e4a`) |
| **Fonts** | JetBrains Mono Nerd Font · Ubuntu Sans Mono | Iosevka Nerd Font · JetBrainsMono Nerd Font |
| **Firefox profile** | `School` (`Mod+Shift+V`) | `school` (`Mod+Shift+V`) |
| **Highlights** | Secure Boot (`sbctl`), gaming (Steam, Gamemode, Gamescope), virtualization (Docker, libvirt/QEMU), OpenRGB, QMK/VIA/Vial, local Qwen 4 AI | `auto-cpufreq` (75–80% battery thresholds), `thermald`, `powertop`, brightness control, printing, SSH server |

<p align="center">
  <img src="./assets/readme/palettes.svg" width="100%" alt="Surge twilight lavender palette and Volt autumn maple palette swatches with hex values">
</p>

### Shared desktop stack

| Layer | Tools |
| --- | --- |
| **Compositor** | [Niri](./modules/programs/common/niri.nix) (scrolling tiler, 10 px gaps, 8 px rounded corners, `capitaine-cursors-white`) |
| **Terminals** | [Alacritty](./modules/programs/common/alacritty.nix) (shared Dracula-inspired ANSI base + host overrides) &amp; Ghostty |
| **Shell &amp; prompt** | Fish + [Starship](./modules/programs/common/starship.nix) + [Fastfetch](./modules/programs/common/fastfetch.nix) |
| **Editor** | [Nixvim](./modules/programs/common/nixvim/README.md) (Neovim configured declaratively in Nix) |
| **Launcher &amp; lock** | Rofi (`rofi-gscreenshot`, `rofi-sleep`, `rofi-wr`) + [Hyprlock](./modules/programs/common/hyprlock.nix) |
| **Typing utility** | [`humantype`](./assets/scripts/humantype.py) (clipboard via `wl-paste` + `wtype`; start: `Mod+Shift+T`, stop: `Mod+Ctrl+Escape`) |

<p align="center">
  <img src="./assets/readme/divider.svg" width="100%" alt="">
</p>

## Where to edit

```text
~/.nixdots/
├── flake.nix · flake.lock      Inputs, username, host builders, formatter, pinned deps
├── hosts/                      Login managers & host-specific desktop portals
│   └── hardware/               Tracked hardware definitions for BOTH hosts
├── modules/
│   ├── default.nix             Shared Home Manager application import list
│   ├── system/                 common.nix, packages.nix, overlays.nix, surge.nix, volt.nix, ai.nix
│   ├── home/                   User identity, XDG dirs, env, input methods, host imports
│   └── programs/
│       ├── common/             Shared configs (Niri, Alacritty, Nixvim, Fish, Starship…)
│       ├── surge/              Surge overrides (fonts, colours, displays, apps)
│       └── volt/               Volt overrides (fonts, colours, displays, apps)
├── assets/                     Wallpapers, packaged desktop scripts, README art, screenshots
└── scripts/                    Validation (check.sh) & release pin updaters
```

| Path | Purpose |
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
| [modules/programs/surge/](./modules/programs/surge/) / [volt/](./modules/programs/volt/) | Host-specific fonts, colours, displays, and application settings |
| [Nixvim README](./modules/programs/common/nixvim/README.md) | Editor layout, keybindings, and integration guide |
| [assets/](./assets/) / [scripts/](./scripts/) | Wallpapers, packaged desktop scripts, and README graphics / validation scripts |

> [!NOTE]
> - Alacritty and Rofi host modules import their common settings and define only the differences. Keep shared settings in `common/` and host-only values in the host files.
> - Niri’s shared layout and keybindings live in [common/niri.nix](./modules/programs/common/niri.nix). Its host modules select displays, colours, startup applications, and Firefox profiles; preserve the case-sensitive names `School` on Surge and `school` on Volt.
> - **Inactive files stay retained:** Hyprland on Surge and SwayFX on Volt remain configured but disabled. Surge’s Hyprpanel and Dunst files are retained but not imported. Volt uses Dunst; Neovide is currently disabled. Surge’s Waybar configuration is retained, but its Niri startup uses Dux Shell rather than Waybar. A file’s presence does not mean it is active: follow the imports and enable flags.

<p align="center">
  <img src="./assets/readme/divider.svg" width="100%" alt="">
</p>

## Validate, build, and apply

From the checkout:

```bash
cd ~/.nixdots
git status --short
```

Git-backed flakes omit untracked files. Before evaluating or building, review and track only the new modules or assets you intend to deploy; do not add private credentials. Then run the checker for **each** host:

```bash
bash scripts/check.sh surge
bash scripts/check.sh volt
```

The checker parses every Nix file, syntax-checks the asset and validation shell scripts, and evaluates the selected host’s system derivation without updating `flake.lock`. With no host argument it checks Surge. Parsing an inactive module does not validate its options or runtime behaviour.

Both hardware definitions are tracked. If a host’s file is absent, the flake falls back to `/etc/nixos/hardware-configuration.nix`; that requires impure evaluation. The checker allows this fallback for Volt only when running on Volt. Never validate one machine against the other machine’s disk configuration.

Build without activating first (replace `surge` with `volt` for the laptop), then switch only after reviewing the result on the matching host:

```bash
nixos-rebuild build --flake .#surge
sudo nixos-rebuild switch --flake .#surge
```

Evaluation does not build packages or test hardware. A full Surge build can fetch large GPU and AI model dependencies. Secure Boot key enrolment and private account credentials still require machine-local setup.

### Updates and formatting

- `system.stateVersion` and `home.stateVersion` intentionally stay at `25.05`; do not bump them as part of routine updates.
- Dependencies stay pinned in `flake.lock`. Update deliberately with `nix flake update`.
- The `paru` Fish alias refreshes the pinned releases for the Minecraft launchers and Epic Games Launcher before updating `flake.lock` and building the next boot generation. If a release check fails, the upgrade uses the previous pins for that app group. For a manual upgrade, run `bash scripts/update-releases.sh` before `nix flake update`.
- The flake provides the pinned Nixpkgs formatter. Format a specific file with:

```bash
nix fmt -- modules/programs/common/alacritty.nix
```

### Runtime configuration

Desktop scripts are packaged with `writeShellApplication` and explicit dependencies. Keybindings call installed commands, and wallpapers use Nix store paths. Asset changes take effect on rebuild, not by reading mutable copies from the checkout.

<p align="center">
  <img src="./assets/readme/divider.svg" width="100%" alt="">
</p>

## Local Qwen 4 on Surge

[Qwen4-35B-A3B](https://huggingface.co/Qwen/Qwen4-35B-A3B) runs in `llama.cpp` with the [Q4_K_M GGUF and vision projector](https://huggingface.co/ggml-org/Qwen4-35B-A3B-GGUF) from the launch partner. The Radeon RX 7600 handles Vulkan offload, and system RAM holds the remaining weights. Coding and chat share one 32,768-token inference slot. The model unloads after ten idle minutes, so the next request may take longer.

<p align="center">
  <img src="./assets/readme/surge-ai-flow.svg" width="100%" alt="Architecture diagram of local Qwen 4 on Surge via Tailscale Serve, Open WebUI, OpenCode, llama.cpp, Radeon RX 7600, and LAN SearXNG">
</p>

### Clients and history

- **Personal chat.** Open the Surge Tailscale HTTPS URL in a browser. On Android, install [Conduit](https://play.google.com/store/apps/details?id=app.cogwheel.conduit), select **Open WebUI**, and enter the same HTTPS URL and account. Open WebUI stores conversations on Surge, so you can continue the same thread from either device and attach images.
- **Coding.** Open **OpenCode** from the app menu or run `opencode` in a project. Choose **Local Qwen / Qwen4-35B-A3B** and **Qwen Build**. OpenCode manages its own sessions, screenshot inputs, and compaction.

For the first Open WebUI login, use `sou@surge.local` and retrieve the generated password on Surge with `sudo cat /var/lib/open-webui/admin-password`. Change it in the app’s account settings. Chat history and attachments live in `/var/lib/open-webui/data`. Back up that state directory and its session-signing key if you want to restore the service.

### Setup and updates

[The Surge AI module](./modules/system/ai.nix) declares the services and model defaults. After applying the system, run `qwen4-download` as `sou` on a fresh install. It creates a local API key and downloads about 34 GB of pinned, checksummed model files to `~/.local/share/qwen4/`. Rerun it to resume. Systemd uses the key from that directory as a credential for Open WebUI. Browser and phone sign-ins use the Open WebUI account.

On a new install with HTTPS enabled in your tailnet, set up these persistent private routes on Surge:

```bash
sudo tailscale serve --bg 8777
opencode service start
sudo tailscale serve --bg --https=8443 49374
tailscale serve status
```

Port `8777` serves Open WebUI, while `8443` is the Tailscale HTTPS port for OpenCode. Pair the OpenCode phone app with `opencode pair --url https://<surge-tailnet-name>:8443`. The underlying `llama.cpp` API stays on loopback port `8778`.

Open WebUI, OpenCode, and `llama.cpp` follow normal flake updates. The AI module falls back to `llama.cpp` 1.1.1 until the Nixpkgs pin reaches that version. For a deliberate model upgrade, update the file names and verified hashes in [the downloader](./assets/scripts/qwen4-download.sh), the model and context settings in the AI module, and [Qwen Build](./assets/opencode/qwen-build.md) if the model ID changes.

### Coding web search

Qwen Build searches the LAN SearXNG instance through the Nixpkgs `mcp-searxng` package. Each call returns up to six short results to save context. Opening a result over HTTPS asks for approval. The endpoint is declared in the Surge AI module and must allow JSON search requests from Surge. Run `opencode mcp list` to check the connector, then ask Qwen Build to search for current documentation.

### Personal chat defaults

The chat system prompt asks for warm, candid, practical replies. Extended thinking and background title, tag, and follow-up generation are off. Vision and token reporting are on. Open WebUI compacts around 24,576 tokens, keeps the most recent 20% of messages verbatim, retains the full transcript, and gives the local summarizer up to 512 output tokens. These server defaults are declared in Nix.

### Verification and troubleshooting

```bash
bash scripts/check.sh surge
systemctl is-active qwen4 open-webui
curl --fail http://127.0.0.1:8777/health
journalctl -u qwen4 -u open-webui -n 50 --no-pager
opencode models
tailscale serve status
```

After an update, confirm both clients list `qwen4-35b-a3b` and send a short message in each. Check the model download and service journal if Qwen is missing. Before starting `llama.cpp`, Qwen waits for udev to initialize the Radeon render node at PCI address `0000:03:00.0`. The service filters Vulkan to that card by PCI address. If the GPU moves to another slot, update `gpuPciAddress` in the AI module. If local health passes but remote access fails, check Tailscale Serve.

<p align="center">
  <img src="./assets/readme/divider.svg" width="100%" alt="">
</p>

## Credits and AI transparency

Most of this configuration was created by me. Several AI coding harnesses have assisted over time: **Codex** helped with earlier module organization, shared settings, declarative assets, shell fixes, and documentation; **Antigravity (Gemini)** handles ongoing refactors, validation, desktop workflows, and documentation updates (including this README redesign); and **Claude** has also contributed earlier edits. Evaluation and before/after comparisons check declared build outputs; they do not replace a full build or hardware testing.

Wallpapers are from [dharmx/walls](https://github.com/dharmx/walls/).

## Legacy configurations

Before NixOS (2025 and earlier), I managed configurations with a bare Git repository. Those configurations are [here](https://codeberg.org/charged/Dotfiles/src/branch/legacy).

## Licence

This is free and unencumbered software released into the public domain under the **Unlicense**. See [UNLICENSE](./UNLICENSE) and [unlicense.org](https://unlicense.org/).
