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
| [modules/system/ai.nix](./modules/system/ai.nix) | Surge’s Ollama, on-demand image server, and Open WebUI |
| [modules/system/claude.nix](./modules/system/claude.nix) | Shared Desktop/CLI/Neovim gateway and model list |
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

The `paru` Fish alias refreshes the pinned releases for Chat On Steroids and the Minecraft launchers before updating `flake.lock` and building the next boot generation. If a release check fails, the upgrade uses the previous pins for that app group. For a manual upgrade, run `bash scripts/update-releases.sh` before `nix flake update`.

Open **Chat On Steroids** from the app menu or run `chat-on-steroids`. The [NixOS module](./modules/system/chat-on-steroids.nix) installs the desktop app on Surge and Volt. The app's **Settings → Setup** handles browser pairing and account setup.

The flake provides the pinned Nixpkgs formatter. To format a specific file:

```bash
nix fmt -- modules/programs/common/alacritty.nix
```

### Runtime configuration

Desktop scripts are packaged with `writeShellApplication` and explicit dependencies. Keybindings call installed commands, and wallpapers use Nix store paths. Asset changes take effect on rebuild, not by reading mutable copies from the checkout.

On Surge, Open WebUI, Ollama, and the image server follow the Nixpkgs pin refreshed by `paru`. NixOS pulls the declared Ollama model tags when the Ollama service starts. The image server uses hash-pinned model files.

Open WebUI keeps `ENABLE_PERSISTENT_CONFIG=False`: declared environment settings win over saved UI preferences. The image server starts on demand through a local socket proxy and stops after the proxy becomes idle.

## Claude Desktop, CLI, and Neovim with ChatGPT models

The shared [gateway module](./modules/system/claude.nix) installs Claude Desktop and CLIProxyAPI on both hosts. Desktop shares the host's Nixpkgs input for graphics-library compatibility. Launch **Claude (ChatGPT)** from the app menu, or use the `claude-desktop-gpt` launcher. The terminal CLI is `claude`. Both launchers wait for the same local gateway, whose user service also starts at login.

| Claude tier | Configured GPT model |
| --- | --- |
| Fable | GPT-6 Astra (`gpt-6-astra`) |
| Opus | GPT-6.1 Sol (`gpt-6.1-sol`), default |
| Sonnet | GPT-6.1 Terra (`gpt-6.1-terra`) |
| Haiku | GPT-6 Luna (`gpt-6-luna`) |

These are local compatibility aliases, not Anthropic model access. The model IDs were verified on 2026-11-15. Edit the module's single `models` list to update the CLI routes, Desktop labels, and Neovim picker together. Update this list deliberately and rebuild to apply model changes.

After applying the configuration, sign in once per machine with an eligible ChatGPT account:

```bash
claude-gpt-login
```

Complete the device sign-in. Existing credentials from this setup are reused; account eligibility and subscription usage limits still apply. OAuth tokens and the generated gateway key live under `~/.local/share/cliproxyapi/` with private permissions, never in Git or the Nix store. **Do not delete that directory.**

Desktop reads the non-secret policy at `/etc/claude-desktop/managed-settings.json` and gets the key from a credential helper. No manual model imports are needed. Provider/model settings and application updates are managed by Nix. Auto permission mode is disabled because the GPT routes do not provide Anthropic's classifier protocol; ordinary permission prompts remain available.

The CLI wrapper loads `~/.config/cliproxyapi/cli-settings.json` and uses the same helper. No global shell API-key exports or second login are needed. For example:

```bash
claude --model fable
```

The other tier names are `opus`, `sonnet`, and `haiku`; use `/model` inside a session to switch. Versionless routes use a conservative 200K context window in the CLI.

Nixvim enables [coder/claudecode.nvim](https://github.com/coder/claudecode.nvim), runs the same gateway-backed CLI wrapper, and uses the Snacks terminal. Open a project in a fresh Neovim session and run `:ClaudeCode`. Normal workspace-trust and tool-permission prompts still apply.

| Neovim shortcut | Action |
| --- | --- |
| Space a c | Toggle Claude terminal |
| Space a f | Focus terminal |
| Space a m | Pick GPT model |
| Space a r | Resume a session |
| Space a b | Add current buffer |
| Space a s (visual) | Send selection |
| Space a a / Space a d | Accept / reject proposed diff |

The proxy listens only on `127.0.0.1:8317`. Run the isolated setup regression test without signing in or using real credentials:

```bash
nix shell --inputs-from . nixpkgs#jq nixpkgs#openssl --command bash scripts/check-claude-gpt.sh
```

For service diagnostics:

```bash
systemctl --user status cliproxyapi
```

```bash
journalctl --user -u cliproxyapi -n 50
```

A standalone user-profile installation from the initial setup can be removed after the NixOS-managed version works. Keep the credential directory.

## Credits and AI transparency

Most of this configuration was created by me. Codex assisted with earlier module organization, shared settings, declarative assets, shell fixes, and documentation. Further AI-assisted cleanup shares Alacritty/Rofi settings and improves validation and these guides. Evaluation and before/after comparisons check declared build outputs; they do not replace a full build or hardware testing.

Wallpapers are from [dharmx/walls](https://github.com/dharmx/walls/).

## Legacy configurations

Before NixOS (2025 and earlier), I managed configurations with a bare Git repository. Those configurations are [here](https://codeberg.org/charged/Dotfiles/src/branch/legacy).

## Unlicense

This is free and unencumbered software released into the public domain. See [UNLICENSE](./UNLICENSE) and [unlicense.org](https://unlicense.org/).
