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

The [Qwen4-35B-A3B release](https://huggingface.co/Qwen/Qwen4-35B-A3B) runs in llama.cpp with [its launch-partner GGUF](https://huggingface.co/ggml-org/Qwen4-35B-A3B-GGUF), Vulkan offload, image input, and one 32K context shared by coding and chat. The Radeon handles part of the model, system memory holds CPU weights, and the n-gram lookup table is memory-mapped from the SSD.

After applying the Surge configuration, download the pinned weights and vision projector as `sou` (about 34 GB):

```bash
qwen4-download
```

The service starts when the verified files are in place.

- **Coding.** Open **OpenCode** from the app menu, or run `opencode` in a project. Select **Local Qwen / Qwen4-35B-A3B**. The provider summarizes older turns as the session approaches its context limit. Attach screenshots in the desktop or web app. Use **Qwen Build** for a smaller coding prompt with file and shell tools.
- **Personal chat.** Open `http://127.0.0.1:8777/` in a browser. In Settings, enter the API key from `~/.local/share/qwen4/api-key`. Conversation history is stored in the browser. Near 75% of the context window, `qwen4-chat-proxy` summarizes older turns for Qwen. The transcript stays available, and recent messages stay verbatim.

For phone or PC access, with HTTPS enabled in your tailnet, share the two existing loopback listeners privately from Surge:

```bash
sudo tailscale serve --bg 8777
opencode service start
sudo tailscale serve --bg --https=8443 49374
tailscale serve status
```

Open the chat URL in your browser through Tailscale. To use the same threads as your phone, enable authentication in RikkaHub’s **Settings → Web Server**, start it, and open its LAN address from a PC on the same network. RikkaHub’s web view uses the phone’s history. To pair OpenCode's phone app, run `opencode pair --url https://<surge-tailnet-name>:8443` locally and scan the one-time code. The `qwen4` service releases its model and context after ten idle minutes. Check it with `journalctl -u qwen4 -n 50`.

## Credits and AI transparency

Most of this configuration was created by me. Codex assisted with earlier module organization, shared settings, declarative assets, shell fixes, and documentation. Further AI-assisted cleanup shares Alacritty/Rofi settings and improves validation and these guides. Evaluation and before/after comparisons check declared build outputs; they do not replace a full build or hardware testing.

Wallpapers are from [dharmx/walls](https://github.com/dharmx/walls/).

## Legacy configurations

Before NixOS (2025 and earlier), I managed configurations with a bare Git repository. Those configurations are [here](https://codeberg.org/charged/Dotfiles/src/branch/legacy).

## Unlicense

This is free and unencumbered software released into the public domain. See [UNLICENSE](./UNLICENSE) and [unlicense.org](https://unlicense.org/).
