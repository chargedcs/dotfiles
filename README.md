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

### Volt hardware

Volt currently retains the `/etc/nixos/hardware-configuration.nix` fallback and requires `--impure`. On **Volt**, copy its own generated hardware file to `hosts/hardware/volt.nix`, track it, and sync it to the other checkout. The flake automatically uses `hosts/hardware/${hostname}.nix` when present. Never use Surge's disk UUIDs for Volt. After this migration both hosts can evaluate purely. The shell rebuild aliases retain `--impure` while Volt needs the fallback.

### Declarative runtime configuration

Desktop scripts are packaged with `writeShellApplication` and explicit runtime dependencies. Keybindings call installed commands, and wallpapers reference Nix store paths. Editing these assets takes effect on rebuild; the desktop no longer reads mutable copies from the checkout.

Open WebUI retains `ENABLE_PERSISTENT_CONFIG=False`, so its declared environment settings win over saved UI preferences. Secure Boot key enrollment, private credentials, and Volt's missing hardware definition remain machine-local setup. Package compatibility overrides and application selections are preserved pending a successful full build.

Wallpapers are from [dharmx/walls](https://github.com/dharmx/walls/).

## AI transparency

Most of this configuration was created by me. Codex assisted with a cleanup: reorganizing modules, consolidating shared settings, packaging scripts and wallpapers declaratively, fixing shell aliases, removing obsolete mounts, and updating documentation. Syntax and targeted comparisons passed; a full NixOS evaluation/build was blocked by sandbox access to the Nix daemon.

## Legacy Configurations
Before using NixOS (2025 & earlier), I managed configurations using the Git bare method. Those configurations are located [here](https://codeberg.org/charged/Dotfiles/src/branch/legacy).

# Unlicense
Full text can be found in the [UNLICENSE](./UNLICENSE) file.

This is free and unencumbered software released into the public domain.<br>
For more information, please refer to <https://unlicense.org/>
