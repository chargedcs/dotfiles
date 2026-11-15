# NixOS Dotfiles
Version française [ici](./README.fr-CA.md).

This repository contains my personal dotfiles. As it is written declaratively in Nix, it should work on most systems with minimal modification!

![Volt Scrot](./assets/screenshots/volt_01-03-2026.png)
Above: My ThinkPad desktop setup with SwayFX, Waybar & Nixvim.

## Configuration layout

- `flake.nix`: inputs, username, host construction, and formatter.
- `hosts/`: login managers and hardware; `hosts/hardware/surge.nix` is Surge's generated hardware configuration.
- `modules/system/common.nix`: shared operating system settings.
- `modules/system/packages.nix`: shared applications, grouped by purpose.
- `modules/system/overlays.nix`: shared package workarounds.
- `modules/system/ai.nix`: Surge's Ollama, image server, Open WebUI, and related overrides.
- `modules/system/{surge,volt}.nix`: hardware-specific services and packages.
- `modules/home/common.nix`: user identity, XDG directories, environment, and input methods.
- `modules/default.nix`: the single shared Home Manager import list.
- `modules/programs/common/`: shared application settings; host directories hold differences.
- `assets/`: store-backed wallpapers and scripts, plus screenshots.

Niri's shared layout and keybindings live in `modules/programs/common/niri.nix`; host modules select displays, colors, startup applications, and the existing case-sensitive Firefox profile names. Other compositor configurations remain available.

## Validate and apply

Keep Git history. New Nix modules and assets must be tracked for Git-backed flakes to include them. Review and add intended changes before evaluating:

```bash
cd ~/.nixdots
git status --short
git add hosts modules scripts assets flake.nix README.md README.fr-CA.md
bash scripts/check.sh
# Build without activating, then switch only after reviewing the result:
nixos-rebuild build --flake .#surge
sudo nixos-rebuild switch --flake .#surge
```

`system.stateVersion` and `home.stateVersion` intentionally stay at `25.05`.
Dependencies remain pinned in `flake.lock`; update them deliberately with `nix flake update`.
`nix fmt` provides the formatter from the pinned Nixpkgs input.

### Declarative runtime configuration

Desktop scripts are packaged with `writeShellApplication` and explicit runtime dependencies. Keybindings call installed commands, and wallpapers reference Nix store paths. Editing these assets takes effect on rebuild; the desktop no longer reads mutable copies from the checkout.

Open WebUI retains `ENABLE_PERSISTENT_CONFIG=False`, so its declared environment settings win over saved UI preferences. Secure Boot key enrollment, private credentials, and Volt's missing hardware definition remain machine-local setup. Package compatibility overrides and application selections are preserved pending a successful full build.

### Claude Desktop, CLI, and Neovim with ChatGPT models

The shared `modules/system/claude.nix` module installs Claude Desktop and CLIProxyAPI on both hosts. Desktop follows this flake's nixpkgs to keep its graphics libraries compatible with the host. Launch **Claude (ChatGPT)** from the app menu, or run `claude-desktop-gpt` for Desktop. Run `claude` for the terminal CLI. Both launchers wait for the same local gateway, and its user service also starts at login.

| Claude tier | Current GPT model |
| --- | --- |
| Fable | GPT-6 Astra (`gpt-6-astra`) |
| Opus | GPT-6.1 Sol (`gpt-6.1-sol`), default |
| Sonnet | GPT-6.1 Terra (`gpt-6.1-terra`) |
| Haiku | GPT-6 Luna (`gpt-6-luna`) |

The picker labels identify the actual GPT models. These are local compatibility aliases, not Anthropic model access. Model IDs were verified on 2026-11-15; update the `models` list in the module when newer versions become available. Model changes are deliberate and take effect on rebuild, rather than silently switching an existing conversation to another model.

After applying the configuration, run `claude-gpt-login` once per machine and complete the ChatGPT device sign-in using an eligible account. Existing credentials from this setup are reused. OAuth tokens and the generated local gateway key live under `~/.local/share/cliproxyapi/` with private permissions; they are never put in Git or the Nix store. Account eligibility and subscription usage limits still apply.

Desktop reads the non-secret policy at `/etc/claude-desktop/managed-settings.json` and obtains the local gateway key from a credential helper. No manual model imports are needed after rebuilding. Desktop's provider/model settings are managed by Nix; choose among the four GPT models in the normal model picker. Application updates are also managed by Nix. Auto permission mode remains disabled because its Anthropic classifier protocol is not supplied by these GPT routes; ordinary permission prompts remain available.

Claude Code CLI reads its Nix-generated settings from `~/.config/cliproxyapi/cli-settings.json` through the wrapper; it uses the same credential helper as Desktop. CLI model pins, display labels, Desktop settings, and the Neovim model picker are generated from the single `models` list in `modules/system/claude.nix`. There are no global shell API-key exports or a second account login. Use `claude --model fable`, `opus`, `sonnet`, or `haiku`, or switch with `/model` inside a session. Versionless routes use a conservative 200K context window in the CLI.

Nixvim enables [coder/claudecode.nvim](https://github.com/coder/claudecode.nvim), runs the exact gateway-backed CLI wrapper, and uses the existing Snacks terminal. Open a project in a fresh Neovim session and run `:ClaudeCode`. The shared model picker contains only the four configured GPT routes. Regular workspace-trust and tool-permission prompts still apply.

| Neovim shortcut | Action |
| --- | --- |
| Space a c | Toggle Claude terminal |
| Space a f | Focus terminal |
| Space a m | Pick GPT model |
| Space a r | Resume a session |
| Space a b | Add current buffer |
| Space a s (visual) | Send selection |
| Space a a / Space a d | Accept / reject proposed diff |

The proxy listens only on `127.0.0.1:8317`. For diagnostics:

```bash
nix shell --inputs-from . nixpkgs#jq nixpkgs#openssl --command bash scripts/check-claude-gpt.sh
systemctl --user status cliproxyapi
journalctl --user -u cliproxyapi -n 50
```

A standalone user-profile installation from the initial setup can be removed after the NixOS-managed version is working. Do not delete `~/.local/share/cliproxyapi`: it contains the account credentials and local key.

Wallpapers are from [dharmx/walls](https://github.com/dharmx/walls/).

## AI transparency

Most of this configuration was created by me. Codex assisted with a cleanup: reorganizing modules, consolidating shared settings, packaging scripts and wallpapers declaratively, fixing shell aliases, removing obsolete mounts, and updating documentation. Syntax and targeted comparisons passed; a full NixOS evaluation/build was blocked by sandbox access to the Nix daemon.

## Legacy Configurations
Before using NixOS (2025 & earlier), I managed configurations using the Git bare method. Those configurations are located [here](https://codeberg.org/charged/Dotfiles/src/branch/legacy).

# Unlicense
Full text can be found in the [UNLICENSE](./UNLICENSE) file.

This is free and unencumbered software released into the public domain.<br>
For more information, please refer to <https://unlicense.org/>
